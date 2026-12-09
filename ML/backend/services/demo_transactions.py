import os
from pathlib import Path
from typing import Any

import pandas as pd

from backend.services.fraud_inference import RAW_REQUIRED_FIELDS, FraudInferenceService



ML_DIR = Path(os.environ.get("AEGIS_ML_DIR", Path(__file__).resolve().parents[2]))
TEST_PATH = ML_DIR / "dataset" / "fraudTest.csv.gz"
TRAIN_PATH = ML_DIR / "dataset" / "fraudTrain.csv.gz"

TEST_COLUMNS = RAW_REQUIRED_FIELDS + ["trans_num", "merchant"]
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
            }
            for _, row in rows.iterrows()
        ]

    def predict(self, transaction_id: str, service: FraudInferenceService) -> dict[str, Any]:
        if transaction_id not in self.test_transactions.index:
            raise KeyError(transaction_id)

        selected = self.test_transactions.loc[transaction_id]
        if isinstance(selected, pd.DataFrame):
            selected = selected.iloc[0]

        transaction = selected[RAW_REQUIRED_FIELDS].to_dict()
        transaction["cc_num"] = str(transaction["cc_num"])
        current_time = transaction["trans_date_trans_time"]

        card_history = self.train_transactions[
            (self.train_transactions["cc_num"] == transaction["cc_num"])
            & (self.train_transactions["trans_date_trans_time"] < current_time)
        ].sort_values("trans_date_trans_time")

        prediction = service.predict_transaction(
            transaction=transaction,
            card_history=card_history.to_dict(orient="records"),
        )

        return {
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
