import tempfile
import unittest
from datetime import datetime, timedelta, timezone
from pathlib import Path

from backend.services.analyst_decisions import AnalystDecisionStore


class AnalystDecisionStoreTests(unittest.TestCase):
    def setUp(self) -> None:
        self.temporary_directory = tempfile.TemporaryDirectory()
        self.store = AnalystDecisionStore(
            Path(self.temporary_directory.name) / "decisions.sqlite3"
        )

    def tearDown(self) -> None:
        self.temporary_directory.cleanup()

    def _prediction(self, amount: float = 125.50) -> dict:
        return {
            "transaction": {
                "amount": amount,
                "merchant": "Test merchant",
                "category": "grocery_pos",
            },
            "prediction": {
                "is_fraud": True,
                "raw_supervised_probability": 0.99,
            },
        }

    def test_record_is_persistent_and_included_in_analytics(self) -> None:
        self.store.record(
            transaction_id="txn-1",
            decision="fraud",
            prediction=self._prediction(),
        )

        reopened = AnalystDecisionStore(self.store.db_path)
        self.assertEqual(reopened.reviewed_ids(), {"txn-1"})

        result = reopened.analytics(datetime.now(timezone.utc) - timedelta(days=1))
        self.assertEqual(result["reviewed_count"], 1)
        self.assertEqual(result["fraud_confirmed_count"], 1)
        self.assertEqual(result["confirmed_fraud_value"], 125.50)

    def test_record_updates_existing_transaction_instead_of_duplicating(self) -> None:
        self.store.record(
            transaction_id="txn-1",
            decision="fraud",
            prediction=self._prediction(),
        )
        self.store.record(
            transaction_id="txn-1",
            decision="legit",
            prediction=self._prediction(),
        )

        result = self.store.analytics(datetime.now(timezone.utc) - timedelta(days=1))
        self.assertEqual(result["reviewed_count"], 1)
        self.assertEqual(result["fraud_confirmed_count"], 0)
        self.assertEqual(result["legit_count"], 1)
        self.assertEqual(result["confirmed_fraud_value"], 0)

    def test_delete_removes_reviewed_transaction(self) -> None:
        self.store.record(
            transaction_id="txn-1",
            decision="fraud",
            prediction=self._prediction(),
        )
        self.store.delete("txn-1")
        self.assertEqual(self.store.reviewed_ids(), set())

    def test_invalid_decision_is_rejected(self) -> None:
        with self.assertRaises(ValueError):
            self.store.record(
                transaction_id="txn-1",
                decision="unknown",
                prediction=self._prediction(),
            )


if __name__ == "__main__":
    unittest.main()
