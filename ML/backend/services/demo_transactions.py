import math
from typing import Any

import pandas as pd

from backend.services.fraud_inference import (
    RAW_REQUIRED_FIELDS,
    FraudInferenceService,
    dataset_path,
    haversine_km,
)


TEST_PATH = dataset_path("fraudTest")
TRAIN_PATH = dataset_path("fraudTrain")

TEST_COLUMNS = RAW_REQUIRED_FIELDS + ["trans_num", "merchant", "is_fraud"]
# The train frame also carries the merchant so card summaries can name the
# recent payments; the model only reads RAW_REQUIRED_FIELDS from each row.
TRAIN_COLUMNS = RAW_REQUIRED_FIELDS + ["merchant"]


def _finite(value: Any) -> Any:
    """Return a JSON-safe value: NaN/inf and missing data become ``None``."""
    if value is None:
        return None
    if hasattr(value, "item"):
        try:
            value = value.item()
        except (ValueError, AttributeError):
            pass
    if isinstance(value, float) and not math.isfinite(value):
        return None
    return value


def _percentile(values: list[float], fraction: float) -> float | None:
    """Percentile of ``values`` (linear interpolation), or None when empty."""
    if not values:
        return None
    return _finite(float(pd.Series(values, dtype="float64").quantile(fraction)))


def build_card_summary(
    card_history: list[dict[str, Any]],
    current: dict[str, Any],
) -> dict[str, Any]:
    """Compact per-card statistics for the UI.

    ``card_history`` holds only the transactions of the same card *before*
    the current one, oldest first. The raw history is never returned; only
    the aggregates below are.
    """
    current_time = pd.Timestamp(current["trans_date_trans_time"])
    current_amount = float(current["amt"])
    current_category = str(current["category"])

    recent_payments = [
        {
            "merchant": str(row.get("merchant") or ""),
            "category": str(row["category"]),
            "amount": _finite(float(row["amt"])),
            "date_time": pd.Timestamp(row["trans_date_trans_time"]).isoformat(),
        }
        for row in reversed(card_history[-16:])
    ]

    amounts = [float(row["amt"]) for row in card_history]
    average_amount = sum(amounts) / len(amounts) if amounts else None

    amount_ratio: float | None = None
    usual_amount_low: float | None = None
    usual_amount_high: float | None = None
    if average_amount is not None and average_amount > 0:
        amount_ratio = current_amount / average_amount
        row_ratios = [amount / average_amount for amount in amounts]
        usual_amount_low = _percentile(row_ratios, 0.10)
        usual_amount_high = _percentile(row_ratios, 0.90)

    hours = [
        float(pd.Timestamp(row["trans_date_trans_time"]).hour)
        for row in card_history
    ]

    category_share: float | None = None
    if card_history:
        matches = sum(
            1 for row in card_history if str(row["category"]) == current_category
        )
        category_share = matches / len(card_history)

    distance_km: float | None = None
    usual_distance_km: float | None = None
    location_fields = ("lat", "long", "merch_lat", "merch_long")
    if all(field in current for field in location_fields):
        distance_km = _finite(
            float(
                haversine_km(
                    current["lat"],
                    current["long"],
                    current["merch_lat"],
                    current["merch_long"],
                )
            )
        )
        history_distances = [
            float(
                haversine_km(
                    row["lat"],
                    row["long"],
                    row["merch_lat"],
                    row["merch_long"],
                )
            )
            for row in card_history
            if all(field in row for field in location_fields)
        ]
        # The "usual" distance for the card: its median.
        usual_distance_km = _percentile(history_distances, 0.50)

    window_start = current_time - pd.Timedelta(hours=24)
    payments_last_24h = sum(
        1
        for row in card_history
        if window_start
        <= pd.Timestamp(row["trans_date_trans_time"])
        < current_time
    )

    hours_since_last: float | None = None
    if card_history:
        last_time = pd.Timestamp(card_history[-1]["trans_date_trans_time"])
        hours_since_last = (current_time - last_time).total_seconds() / 3600.0

    return {
        "recent_payments": recent_payments,
        "average_amount": _finite(average_amount),
        "amount_ratio": _finite(amount_ratio),
        "usual_amount_low": usual_amount_low,
        "usual_amount_high": usual_amount_high,
        "usual_hour_start": _percentile(hours, 0.10),
        "usual_hour_end": _percentile(hours, 0.90),
        "category_share": category_share,
        "usual_distance_km": usual_distance_km,
        "distance_km": distance_km,
        "payments_last_24h": payments_last_24h,
        "hours_since_last": _finite(hours_since_last),
    }


class DemoTransactionStore:
    def __init__(self) -> None:
        self.test_transactions = pd.read_csv(
            TEST_PATH,
            usecols=TEST_COLUMNS,
            dtype={"cc_num": "string"},
        )
        self.train_transactions = pd.read_csv(
            TRAIN_PATH,
            usecols=TRAIN_COLUMNS,
            dtype={"cc_num": "string"},
        )
        self.test_transactions["trans_date_trans_time"] = pd.to_datetime(
            self.test_transactions["trans_date_trans_time"]
        )
        self.train_transactions["trans_date_trans_time"] = pd.to_datetime(
            self.train_transactions["trans_date_trans_time"]
        )
        self.test_transactions = self.test_transactions.set_index(
            "trans_num", drop=False
        )

        # Card histories are grouped once so a prediction does not filter the
        # full training frame on every request.
        self._train_by_card: dict[str, pd.DataFrame] = {
            str(card): frame.sort_values("trans_date_trans_time")
            for card, frame in self.train_transactions.groupby("cc_num", sort=False)
        }

        # The demo queue uses the benchmark's fraud labels only to jump over the
        # long run of non-fraud rows at the start of the test set. The model
        # still decides is_fraud for every candidate below.
        self._fraud_candidate_ids: list[str] = [
            str(transaction_id)
            for transaction_id in self.test_transactions.loc[
                self.test_transactions["is_fraud"] == 1, "trans_num"
            ].tolist()
        ]
        self._prediction_cache: dict[str, dict[str, Any]] = {}
        self._custom_prediction_cache: dict[str, dict[str, Any]] = {}

    def list_transactions(self, limit: int = 30, offset: int = 0) -> list[dict[str, Any]]:
        rows = self.test_transactions.iloc[offset : offset + limit]
        return [
            {
                "transaction_id": str(row["trans_num"]),
                "merchant": str(row["merchant"]),
                "category": str(row["category"]),
                "amount": float(row["amt"]),
                "date_time": row["trans_date_trans_time"].isoformat(),
                "card": f"•••• {str(row['cc_num'])[-4:]}",
                "merchant_location": (
                    f"{float(row['merch_lat']):.2f}, "
                    f"{float(row['merch_long']):.2f}"
                ),
            }
            for _, row in rows.iterrows()
        ]

    def predict(self, transaction_id: str, service: FraudInferenceService) -> dict[str, Any]:
        cached = self._prediction_cache.get(transaction_id)
        if cached is not None:
            return cached

        if transaction_id not in self.test_transactions.index:
            raise KeyError(transaction_id)

        selected = self.test_transactions.loc[transaction_id]
        if isinstance(selected, pd.DataFrame):
            selected = selected.iloc[0]

        transaction = selected[RAW_REQUIRED_FIELDS].to_dict()
        transaction["cc_num"] = str(transaction["cc_num"])
        current_time = transaction["trans_date_trans_time"]

        card_transactions = self._train_by_card.get(transaction["cc_num"])
        if card_transactions is None:
            card_history: list[dict[str, Any]] = []
        else:
            card_history = card_transactions[
                card_transactions["trans_date_trans_time"] < current_time
            ].to_dict(orient="records")

        prediction = service.predict_transaction(
            transaction=transaction,
            card_history=card_history,
        )

        result = {
            "transaction": {
                "transaction_id": str(selected["trans_num"]),
                "merchant": str(selected["merchant"]),
                "category": str(selected["category"]),
                "amount": float(selected["amt"]),
                "date_time": current_time.isoformat(),
                "card": f"•••• {transaction['cc_num'][-4:]}",
            },
            "prediction": prediction,
        }
        # Compact card statistics for the Why / Card history tabs; the raw
        # history stays server-side. Cached together with the prediction.
        result["card_summary"] = build_card_summary(card_history, transaction)
        self._prediction_cache[transaction_id] = result
        return result

    def predict_with_overrides(
        self,
        transaction_id: str,
        service: FraudInferenceService,
        *,
        amount: float | None = None,
        merchant: str | None = None,
        category: str | None = None,
        date_time: Any | None = None,
    ) -> dict[str, Any]:
        if transaction_id not in self.test_transactions.index:
            raise KeyError(transaction_id)

        selected = self.test_transactions.loc[transaction_id]
        if isinstance(selected, pd.DataFrame):
            selected = selected.iloc[0]

        transaction = selected[RAW_REQUIRED_FIELDS].to_dict()
        transaction["cc_num"] = str(transaction["cc_num"])
        if amount is not None:
            transaction["amt"] = amount
        if category:
            transaction["category"] = category
        if date_time is not None:
            transaction["trans_date_trans_time"] = pd.Timestamp(date_time)

        current_time = pd.Timestamp(transaction["trans_date_trans_time"])
        card_transactions = self._train_by_card.get(transaction["cc_num"])
        if card_transactions is None:
            card_history: list[dict[str, Any]] = []
        else:
            card_history = card_transactions[
                card_transactions["trans_date_trans_time"] < current_time
            ].to_dict(orient="records")

        prediction = service.predict_transaction(
            transaction=transaction,
            card_history=card_history,
        )
        result = {
            "transaction": {
                "transaction_id": str(selected["trans_num"]),
                "merchant": merchant or str(selected["merchant"]),
                "category": str(transaction["category"]),
                "amount": float(transaction["amt"]),
                "date_time": current_time.isoformat(),
                "card": f"•••• {transaction['cc_num'][-4:]}",
                "merchant_location": (
                    f"{float(transaction['merch_lat']):.2f}, "
                    f"{float(transaction['merch_long']):.2f}"
                ),
            },
            "prediction": prediction,
        }
        # Same compact card summary as predict(); the history itself never
        # leaves the server. Cached with the custom prediction.
        result["card_summary"] = build_card_summary(card_history, transaction)
        # Keep the exact prediction associated with this transaction so the
        # analyst decision endpoint records the values shown in the app.
        self._custom_prediction_cache[transaction_id] = result
        return result

    def prediction_for_decision(
        self,
        transaction_id: str,
        service: FraudInferenceService,
    ) -> dict[str, Any]:
        custom = self._custom_prediction_cache.pop(transaction_id, None)
        return custom if custom is not None else self.predict(transaction_id, service)

    def flagged_candidates(
        self,
        service: FraudInferenceService,
        reviewed_ids: set[str],
        limit: int,
        scan_offset: int = 0,
    ) -> dict[str, Any]:
        """Scan benchmark fraud candidates until the requested page is full.

        ``scan_offset`` is the position in the candidate index, so callers can
        request the next page without re-predicting earlier candidates.
        """
        items: list[dict[str, Any]] = []
        offset = max(0, scan_offset)

        while len(items) < limit and offset < len(self._fraud_candidate_ids):
            transaction_id = self._fraud_candidate_ids[offset]
            offset += 1
            if transaction_id in reviewed_ids:
                continue
            try:
                result = self.predict(transaction_id, service)
            except (KeyError, ValueError):
                continue
            if result["prediction"]["is_fraud"]:
                items.append(result)

        return {
            "items": items,
            "scan_offset": offset,
            "scan_has_more": offset < len(self._fraud_candidate_ids),
            "candidate_count": len(self._fraud_candidate_ids),
        }
