import os
from pathlib import Path
from typing import Any, Iterable, Mapping

import joblib
import numpy as np
import pandas as pd



ML_DIR = Path(os.environ.get("AEGIS_ML_DIR", Path(__file__).resolve().parents[2]))
MODELS_DIR = ML_DIR / "models"
DATASET_DIR = ML_DIR / "dataset"


def dataset_path(name: str) -> Path:
    """Resolve a dataset saved either compressed or as the source CSV."""
    compressed = DATASET_DIR / f"{name}.csv.gz"
    plain = DATASET_DIR / f"{name}.csv"
    if compressed.is_file():
        return compressed
    if plain.is_file():
        return plain
    return compressed

TRANSACTION_FEATURES = [
    "amt", "log_amt", "hour", "day_of_week", "is_night", "age",
    "log_city_pop", "distance_km",
]
PROFILE_FEATURES = [
    "card_prev_txns", "log_secs_since_last", "txn_count_1h", "txn_count_24h",
    "amt_sum_24h", "amt_to_card_mean", "amt_to_card_max", "amt_zscore_card",
    "hour_familiarity", "category_share", "distance_to_usual",
]
NUMERIC_FEATURES = TRANSACTION_FEATURES + PROFILE_FEATURES
CATEGORICAL_FEATURES = ["category"]
MODEL_FEATURES = NUMERIC_FEATURES + CATEGORICAL_FEATURES
ANOMALY_FEATURES = [
    "log_amt", "amt_to_card_mean", "amt_zscore_card", "hour_familiarity",
    "category_share", "distance_to_usual", "log_secs_since_last", "txn_count_24h",
]

RAW_REQUIRED_FIELDS = [
    "trans_date_trans_time", "cc_num", "category", "amt", "lat", "long",
    "merch_lat", "merch_long", "city_pop", "dob",
]


def haversine_km(lat1: Any, lon1: Any, lat2: Any, lon2: Any) -> np.ndarray:
    lat1, lon1, lat2, lon2 = map(np.radians, (lat1, lon1, lat2, lon2))
    a = np.sin((lat2 - lat1) / 2) ** 2 + np.cos(lat1) * np.cos(lat2) * np.sin((lon2 - lon1) / 2) ** 2
    return 6371 * 2 * np.arcsin(np.sqrt(a))


def past_share(card_codes: np.ndarray, values: np.ndarray, n_values: int) -> tuple[np.ndarray, np.ndarray]:
    onehot = np.zeros((len(values), n_values), dtype=np.float32)
    onehot[np.arange(len(values)), values] = 1
    cum = pd.DataFrame(onehot).groupby(card_codes).cumsum().to_numpy() - onehot
    return cum, cum.sum(axis=1)


def build_features(raw: pd.DataFrame, category_categories: list[str] | None = None) -> pd.DataFrame:
    d = raw.copy()
    d["_order"] = np.arange(len(d))
    d["ts"] = pd.to_datetime(d["trans_date_trans_time"])
    d["card_id"] = d["cc_num"].astype(str)

    d["log_amt"] = np.log1p(d["amt"])
    d["hour"] = d["ts"].dt.hour
    d["day_of_week"] = d["ts"].dt.dayofweek
    d["is_night"] = d["hour"].isin([22, 23, 0, 1, 2, 3, 4]).astype(int)
    d["age"] = (d["ts"] - pd.to_datetime(d["dob"])).dt.days / 365.25
    d["log_city_pop"] = np.log1p(d["city_pop"])
    d["distance_km"] = haversine_km(d["lat"], d["long"], d["merch_lat"], d["merch_long"])

    d = d.sort_values(["card_id", "ts"], kind="stable")
    card = d["card_id"].to_numpy()
    g = d.groupby("card_id", sort=False)

    d["card_prev_txns"] = g.cumcount()
    d["log_secs_since_last"] = np.log1p(
        g["ts"].diff().dt.total_seconds().fillna(30 * 86400)
    )

    rolled = d.set_index("ts").groupby("card_id", sort=False)["amt"]
    d["txn_count_1h"] = rolled.rolling("1h").count().to_numpy() - 1
    d["txn_count_24h"] = rolled.rolling("24h").count().to_numpy() - 1
    d["amt_sum_24h"] = rolled.rolling("24h").sum().to_numpy() - d["amt"].to_numpy()

    cnt = d["card_prev_txns"].to_numpy()
    csum = g["amt"].cumsum().to_numpy() - d["amt"].to_numpy()
    csq = (d["amt"] ** 2).groupby(card).cumsum().to_numpy() - d["amt"].to_numpy() ** 2
    prev_mean = np.where(cnt > 0, csum / np.maximum(cnt, 1), 50.0)
    prev_std = np.where(cnt > 1, np.sqrt(np.maximum(csq / np.maximum(cnt, 1) - prev_mean ** 2, 0)), 50.0)
    prev_max = g["amt"].transform(lambda s: s.shift().cummax()).fillna(50.0).to_numpy()
    d["amt_to_card_mean"] = d["amt"] / np.maximum(prev_mean, 1)
    d["amt_to_card_max"] = d["amt"] / np.maximum(prev_max, 1)
    d["amt_zscore_card"] = np.clip((d["amt"] - prev_mean) / np.maximum(prev_std, 5), -10, 50)

    hours = d["hour"].to_numpy()
    cum_h, tot = past_share(card, hours, 24)
    near = sum(cum_h[np.arange(len(d)), (hours + k) % 24] for k in (-1, 0, 1))
    d["hour_familiarity"] = np.where(tot > 0, near / np.maximum(tot, 1), 0.125)

    d["category"] = d["category"].fillna("Unknown").astype(str).str.strip()
    d.loc[d["category"] == "", "category"] = "Unknown"
    cats = category_categories or sorted(d["category"].unique())
    cat_set = set(cats)
    d.loc[~d["category"].isin(cat_set), "category"] = "Unknown"
    if "Unknown" not in cats:
        cats = sorted(cats + ["Unknown"])
    codes = pd.Categorical(d["category"], categories=cats).codes
    cum_c, tot = past_share(card, codes, len(cats))
    d["category_share"] = np.where(tot > 0, cum_c[np.arange(len(d)), codes] / np.maximum(tot, 1), 1 / len(cats))

    dist = d["distance_km"].to_numpy()
    dsum = pd.Series(dist).groupby(card).cumsum().to_numpy() - dist
    d["distance_to_usual"] = dist / np.maximum(np.where(cnt > 0, dsum / np.maximum(cnt, 1), 75.0), 10)

    d = d.sort_values("_order")
    return d


class FraudInferenceService:
    def __init__(self, models_dir: Path | None = None) -> None:
        self.models_dir = Path(models_dir or MODELS_DIR)
        self.best_model = joblib.load(self.models_dir / "best_model.pkl")
        self.best_threshold = float(joblib.load(self.models_dir / "best_threshold.pkl"))
        self.isolation_forest = joblib.load(self.models_dir / "isolation_forest.pkl")
        self.decision_layer = joblib.load(self.models_dir / "decision_layer.pkl")
        train_categories = pd.read_csv(dataset_path("fraudTrain"), usecols=["category"])["category"]
        test_categories = pd.read_csv(dataset_path("fraudTest"), usecols=["category"])["category"]
        self.category_categories = sorted(set(train_categories.dropna().astype(str).str.strip()) | set(test_categories.dropna().astype(str).str.strip()))

    def predict_engineered(self, features: Mapping[str, Any] | pd.DataFrame) -> dict[str, Any]:
        frame = features if isinstance(features, pd.DataFrame) else pd.DataFrame([features])
        missing = [name for name in MODEL_FEATURES if name not in frame.columns]
        if missing:
            raise ValueError(f"Missing engineered model features: {missing}")

        X = frame.loc[:, MODEL_FEATURES]
        raw_probability = float(self.best_model.predict_proba(X)[:, 1][0])

        def logit(probability: float) -> float:
            probability = float(np.clip(probability, 1e-6, 1 - 1e-6))
            return float(np.log(probability / (1 - probability)))

        calibrated_supervised = float(
            self.decision_layer["cal_sup"].predict_proba(np.array([[logit(raw_probability)]]))[:, 1][0]
        )

        anomaly_score = -float(
            self.isolation_forest[-1].score_samples(self.isolation_forest[:-1].transform(X))[0]
        )
        calibrated_anomaly = float(
            self.decision_layer["cal_anom"].predict_proba(np.array([[anomaly_score]]))[:, 1][0]
        )
        calibrated_hybrid = float(
            self.decision_layer["cal_hybrid"].predict_proba(
                np.array([[logit(raw_probability), anomaly_score]])
            )[:, 1][0]
        )

        return {
            "selected_system": "hybrid" if bool(self.decision_layer["USE_HYBRID"]) else "xgboost",
            "raw_supervised_probability": raw_probability,
            "calibrated_supervised_probability": calibrated_supervised,
            "calibrated_anomaly_probability": calibrated_anomaly,
            "calibrated_hybrid_probability": calibrated_hybrid,
            "threshold": self.best_threshold,
            "is_fraud": bool(raw_probability >= self.best_threshold),
        }

    def predict_transaction(
        self,
        transaction: Mapping[str, Any],
        card_history: Iterable[Mapping[str, Any]],
    ) -> dict[str, Any]:
        missing = [name for name in RAW_REQUIRED_FIELDS if name not in transaction]
        if missing:
            raise ValueError(f"Missing raw transaction fields: {missing}")

        if card_history is None:
            raise ValueError("card_history is required; pass [] only for a new card")

        history = [dict(row) for row in card_history]
        current_timestamp = pd.to_datetime(transaction["trans_date_trans_time"])
        for index, row in enumerate(history):
            history_missing = [name for name in RAW_REQUIRED_FIELDS if name not in row]
            if history_missing:
                raise ValueError(f"Missing card_history[{index}] fields: {history_missing}")
            history_timestamp = pd.to_datetime(row["trans_date_trans_time"])
            if history_timestamp >= current_timestamp:
                raise ValueError(f"card_history[{index}] must be earlier than the current transaction")

        current_card = str(transaction["cc_num"])
        if any(str(row["cc_num"]) != current_card for row in history):
            raise ValueError("Every card_history row must belong to transaction cc_num")

        combined = history + [dict(transaction)]
        frame = pd.DataFrame(combined)
        frame["is_fraud"] = 0
        engineered = build_features(frame, category_categories=self.category_categories)
        current = engineered.iloc[-1]
        result = self.predict_engineered(current)
        result["transaction_index"] = len(history)
        return result
