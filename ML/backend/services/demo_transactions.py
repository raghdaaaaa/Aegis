from typing import Any

import pandas as pd

from backend.services.fraud_inference import (
    RAW_REQUIRED_FIELDS,
    FraudInferenceService,
    dataset_path,
)


TEST_PATH = dataset_path("fraudTest")
TRAIN_PATH = dataset_path("fraudTrain")

TEST_COLUMNS = RAW_REQUIRED_FIELDS + ["trans_num", "merchant", "is_fraud"]
TRAIN_COLUMNS = RAW_REQUIRED_FIELDS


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
