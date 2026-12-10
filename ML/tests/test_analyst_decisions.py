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
                "calibrated_hybrid_probability": 0.76,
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

    def test_get_and_list_return_saved_decision_fields(self) -> None:
        self.store.record(
            transaction_id="txn-1",
            decision="otp_sent",
            prediction=self._prediction(),
            analyst_id="analyst-1",
        )
        self.store.record(
            transaction_id="txn-2",
            decision="legit",
            prediction=self._prediction(amount=40.0),
        )

        stored = self.store.get("txn-1")
        self.assertIsNotNone(stored)
        self.assertEqual(stored["decision"], "otp_sent")
        self.assertEqual(stored["merchant"], "Test merchant")
        self.assertEqual(stored["analyst_id"], "analyst-1")
        self.assertTrue(stored["is_model_fraud"])
        # risk_score stores the calibrated hybrid probability, the same value
        # the Activity rows display (not the raw supervised probability).
        self.assertEqual(stored["risk_score"], 0.76)

        listed = self.store.list(limit=10)
        self.assertEqual(
            {item["transaction_id"] for item in listed},
            {"txn-1", "txn-2"},
        )
        self.assertIsNone(self.store.get("missing"))

    def test_list_supports_pagination(self) -> None:
        for index in range(3):
            self.store.record(
                transaction_id=f"txn-{index}",
                decision="legit",
                prediction=self._prediction(),
            )

        first_page = self.store.list(limit=2, offset=0)
        second_page = self.store.list(limit=2, offset=2)
        self.assertEqual(len(first_page), 2)
        self.assertEqual(len(second_page), 1)
        self.assertFalse(
            {item["transaction_id"] for item in first_page}
            & {item["transaction_id"] for item in second_page}
        )

    def test_invalid_decision_is_rejected(self) -> None:
        with self.assertRaises(ValueError):
            self.store.record(
                transaction_id="txn-1",
                decision="unknown",
                prediction=self._prediction(),
            )


if __name__ == "__main__":
    unittest.main()
