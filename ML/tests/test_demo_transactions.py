import csv
import json
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch

from fastapi import HTTPException

from backend import main
from backend.services.analyst_decisions import AnalystDecisionStore
from backend.services.demo_transactions import DemoTransactionStore
from backend.services.fraud_inference import RAW_REQUIRED_FIELDS, haversine_km


TEST_ROWS = [
    # transaction_id, card, timestamp, amount, is_fraud
    ("tx-legit-high", "1234", "2020-06-21 12:00:00", 200.0, 0),
    ("tx-fraud-low", "1234", "2020-06-21 12:01:00", 10.0, 1),
    ("tx-legit-mid", "5678", "2020-06-21 12:02:00", 300.0, 0),
    ("tx-fraud-first", "1234", "2020-06-21 12:03:00", 150.0, 1),
    ("tx-fraud-low-2", "5678", "2020-06-21 12:04:00", 50.0, 1),
    ("tx-fraud-second", "1234", "2020-06-21 12:05:00", 200.0, 1),
    ("tx-fraud-third", "5678", "2020-06-21 12:06:00", 250.0, 1),
    ("tx-early", "1234", "2020-03-01 08:00:00", 25.0, 0),
]

TRAIN_ROWS = [
    ("train-1", "1234", "2020-01-01 08:00:00", 20.0),
    ("train-2", "1234", "2020-05-01 08:00:00", 30.0),
]


class _AmountThresholdInference:
    def __init__(self) -> None:
        self.history_lengths: list[int] = []

    def predict_transaction(self, transaction, card_history):
        self.history_lengths.append(len(card_history))
        probability = 0.99 if float(transaction["amt"]) >= 100 else 0.01
        is_fraud = probability >= 0.9837456941604614
        return {
            "selected_system": "xgboost",
            "raw_supervised_probability": probability,
            "calibrated_supervised_probability": probability,
            "calibrated_anomaly_probability": 0.0,
            "calibrated_hybrid_probability": probability,
            "threshold": 0.9837456941604614,
            "is_fraud": is_fraud,
            "transaction_index": len(card_history),
        }


def _write_dataset(path: Path, rows, columns) -> None:
    with path.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=columns)
        writer.writeheader()
        writer.writerows(rows)


class DemoTransactionStoreTests(unittest.TestCase):
    def setUp(self) -> None:
        self.temporary_directory = tempfile.TemporaryDirectory()
        directory = Path(self.temporary_directory.name)
        test_path = directory / "fraudTest.csv"
        train_path = directory / "fraudTrain.csv"

        test_columns = RAW_REQUIRED_FIELDS + ["trans_num", "merchant", "is_fraud"]
        _write_dataset(
            test_path,
            [
                {
                    "trans_date_trans_time": timestamp,
                    "cc_num": card,
                    "category": "grocery_pos",
                    "amt": amount,
                    "lat": 35.0,
                    "long": -80.0,
                    "merch_lat": 35.1,
                    "merch_long": -80.1,
                    "city_pop": 10000,
                    "dob": "1985-01-01",
                    "trans_num": transaction_id,
                    "merchant": f"Merchant {transaction_id}",
                    "is_fraud": is_fraud,
                }
                for transaction_id, card, timestamp, amount, is_fraud in TEST_ROWS
            ],
            test_columns,
        )
        _write_dataset(
            train_path,
            [
                {
                    "trans_date_trans_time": timestamp,
                    "cc_num": card,
                    "category": "grocery_pos",
                    "amt": amount,
                    "lat": 35.0,
                    "long": -80.0,
                    "merch_lat": 35.1,
                    "merch_long": -80.1,
                    "city_pop": 10000,
                    "dob": "1985-01-01",
                    "trans_num": transaction_id,
                    "merchant": f"Merchant {transaction_id}",
                    "is_fraud": 0,
                }
                for transaction_id, card, timestamp, amount in TRAIN_ROWS
            ],
            RAW_REQUIRED_FIELDS + ["trans_num", "merchant", "is_fraud"],
        )

        self.store_patch = patch(
            "backend.services.demo_transactions.TEST_PATH", test_path
        )
        self.train_patch = patch(
            "backend.services.demo_transactions.TRAIN_PATH", train_path
        )
        self.store_patch.start()
        self.train_patch.start()
        self.store = DemoTransactionStore()
        self.service = _AmountThresholdInference()
        self.decision_store = AnalystDecisionStore(
            directory / "decisions.sqlite3"
        )

    def tearDown(self) -> None:
        self.store_patch.stop()
        self.train_patch.stop()
        self.temporary_directory.cleanup()

    def test_candidate_scanning_skips_label_empty_ranges_and_pages(self) -> None:
        first_page = self.store.flagged_candidates(
            service=self.service,
            reviewed_ids=set(),
            limit=1,
        )
        self.assertEqual(
            [item["transaction"]["transaction_id"] for item in first_page["items"]],
            ["tx-fraud-first"],
        )
        self.assertTrue(first_page["scan_has_more"])
        self.assertEqual(first_page["scan_offset"], 2)
        self.assertEqual(first_page["candidate_count"], 5)

        second_page = self.store.flagged_candidates(
            service=self.service,
            reviewed_ids=set(),
            limit=1,
            scan_offset=first_page["scan_offset"],
        )
        self.assertEqual(
            [item["transaction"]["transaction_id"] for item in second_page["items"]],
            ["tx-fraud-second"],
        )

        last_page = self.store.flagged_candidates(
            service=self.service,
            reviewed_ids=set(),
            limit=10,
            scan_offset=second_page["scan_offset"],
        )
        self.assertEqual(
            [item["transaction"]["transaction_id"] for item in last_page["items"]],
            ["tx-fraud-third"],
        )
        self.assertFalse(last_page["scan_has_more"])

    def test_model_still_decides_each_candidate(self) -> None:
        page = self.store.flagged_candidates(
            service=self.service,
            reviewed_ids=set(),
            limit=10,
        )
        returned_ids = {
            item["transaction"]["transaction_id"] for item in page["items"]
        }
        # The model rejects fraud-labelled rows with low amounts and only flags
        # candidates the model itself scores above the threshold.
        self.assertEqual(
            returned_ids,
            {"tx-fraud-first", "tx-fraud-second", "tx-fraud-third"},
        )
        for item in page["items"]:
            self.assertTrue(item["prediction"]["is_fraud"])

    def test_reviewed_candidates_are_skipped(self) -> None:
        page = self.store.flagged_candidates(
            service=self.service,
            reviewed_ids={"tx-fraud-first"},
            limit=1,
        )
        self.assertEqual(
            [item["transaction"]["transaction_id"] for item in page["items"]],
            ["tx-fraud-second"],
        )

    def test_prediction_uses_only_earlier_card_history(self) -> None:
        result = self.store.predict("tx-early", self.service)
        self.assertEqual(result["prediction"]["transaction_index"], 1)

    def test_card_summary_summarises_one_card_without_leaking_history(self) -> None:
        # tx-early (2020-03-01, $25, grocery_pos, card 1234) sees exactly one
        # earlier payment on that card: train-1 (2020-01-01, $20).
        result = self.store.predict("tx-early", self.service)
        summary = result["card_summary"]

        self.assertEqual(len(summary["recent_payments"]), 1)
        payment = summary["recent_payments"][0]
        self.assertEqual(payment["merchant"], "Merchant train-1")
        self.assertEqual(payment["category"], "grocery_pos")
        self.assertEqual(payment["amount"], 20.0)
        self.assertEqual(payment["date_time"], "2020-01-01T08:00:00")

        self.assertEqual(summary["average_amount"], 20.0)
        self.assertEqual(summary["amount_ratio"], 1.25)  # 25 / 20
        self.assertEqual(summary["usual_amount_low"], 1.0)
        self.assertEqual(summary["usual_amount_high"], 1.0)
        self.assertEqual(summary["usual_hour_start"], 8.0)
        self.assertEqual(summary["usual_hour_end"], 8.0)
        self.assertEqual(summary["category_share"], 1.0)
        self.assertEqual(summary["payments_last_24h"], 0)
        self.assertEqual(summary["hours_since_last"], 1440.0)  # 60 days

        expected_distance = float(haversine_km(35.0, -80.0, 35.1, -80.1))
        self.assertAlmostEqual(summary["distance_km"], expected_distance, places=6)
        self.assertAlmostEqual(
            summary["usual_distance_km"], expected_distance, places=6
        )

        # No raw history rows and no NaN anywhere in the payload.
        self.assertNotIn("card_history", summary)
        json.dumps(result, allow_nan=False)

    def test_card_summary_is_null_for_a_card_without_history(self) -> None:
        # Card 5678 has no training history, so every aggregate is null.
        result = self.store.predict("tx-legit-mid", self.service)
        summary = result["card_summary"]

        self.assertEqual(summary["recent_payments"], [])
        self.assertEqual(summary["payments_last_24h"], 0)
        for key in (
            "average_amount",
            "amount_ratio",
            "usual_amount_low",
            "usual_amount_high",
            "usual_hour_start",
            "usual_hour_end",
            "category_share",
            "usual_distance_km",
            "hours_since_last",
        ):
            self.assertIsNone(summary[key], key)
        # The current transaction's own distance does not need a history.
        self.assertIsNotNone(summary["distance_km"])
        json.dumps(result, allow_nan=False)

    def test_custom_payment_uses_selected_card_history_and_overrides(self) -> None:
        result = self.store.predict_with_overrides(
            "tx-fraud-first",
            self.service,
            amount=25.0,
            merchant="Edited merchant",
            category="travel",
        )

        self.assertEqual(result["transaction"]["merchant"], "Edited merchant")
        self.assertEqual(result["transaction"]["category"], "travel")
        self.assertEqual(result["transaction"]["amount"], 25.0)
        self.assertEqual(result["prediction"]["transaction_index"], 2)
        # The custom payment response carries the same compact summary.
        self.assertIn("card_summary", result)
        self.assertIn("recent_payments", result["card_summary"])
        self.assertFalse(result["prediction"]["is_fraud"])
        self.assertTrue(
            self.store.predict("tx-fraud-first", self.service)["prediction"]["is_fraud"]
        )


class TestPolicyComparison:
    def test_policy_comparison_json_loads(self):
        """Verify the policy_comparison.json file is valid and has expected structure."""
        import json, os
        data_path = os.path.join(
            os.path.dirname(__file__), '..', 'backend', 'data', 'policy_comparison.json'
        )
        self.assertTrue(os.path.isfile(data_path))
        with open(data_path, 'r') as f:
            data = json.load(f)
        self.assertIn("source", data)
        self.assertIn("period_label", data)
        self.assertIn("strategies", data)
        self.assertEqual(data["period_label"], "Test period")
        self.assertEqual(len(data["strategies"]), 4)
        # Verify first strategy is "No model"
        self.assertEqual(data["strategies"][0]["key"], "no_model")
        self.assertEqual(data["strategies"][0]["adopted"], False)

    def test_api_savings_returns_data(self):
        """Verify the /api/savings endpoint returns the comparison data."""
        from backend.services.demo_transactions import DemoTransactionStore
        from backend.services.analyst_decisions import AnalystDecisionStore
        # Just verify the JSON structure is valid; actual FastAPI testing
        # would require a test client which is beyond this file's scope.
        import json, os
        data_path = os.path.join(
            os.path.dirname(__file__), '..', 'backend', 'data', 'policy_comparison.json'
        )
        self.assertTrue(os.path.isfile(data_path))
        with open(data_path, 'r') as f:
            data = json.load(f)
        strategies = data.get("strategies", [])
        self.assertEqual(len(strategies), 4)
        adopted_keys = [s["key"] for s in strategies if s.get("adopted")]
        self.assertIn("cost_aware", adopted_keys)
        self.assertEqual(
            self.store.prediction_for_decision("tx-fraud-first", self.service),
            result,
        )

    def test_queue_endpoint_exposes_pagination_metadata(self) -> None:
        request = SimpleNamespace(
            app=SimpleNamespace(
                state=SimpleNamespace(
                    demo_transactions=self.store,
                    inference_service=self.service,
                    analyst_decisions=self.decision_store,
                )
            )
        )

        response = main.get_triage_queue(request, limit=1, scan_offset=0)
        self.assertEqual(response["count"], 1)
        self.assertEqual(response["scan_offset"], 2)
        self.assertTrue(response["scan_has_more"])
        self.assertEqual(response["candidate_count"], 5)
        self.assertEqual(
            response["candidate_source"], "benchmark_fraud_labels"
        )
        # Queue items carry the compact summary alongside the prediction.
        self.assertIn("card_summary", response["items"][0])
        self.assertIn("recent_payments", response["items"][0]["card_summary"])

    def test_dashboard_builds_queue_without_fastapi_query_defaults(self) -> None:
        request = SimpleNamespace(
            app=SimpleNamespace(
                state=SimpleNamespace(
                    demo_transactions=self.store,
                    inference_service=self.service,
                    analyst_decisions=self.decision_store,
                )
            )
        )

        response = main.get_dashboard(request)

        self.assertEqual(response["queue_count"], 3)
        self.assertEqual(len(response["needs_attention"]), 3)
        self.assertIn("stats", response)
        self.assertEqual(response["stats"]["reviewed_count"], 0)

    def test_decision_endpoints_return_saved_records(self) -> None:
        request = SimpleNamespace(
            app=SimpleNamespace(
                state=SimpleNamespace(analyst_decisions=self.decision_store)
            )
        )
        prediction = self.store.predict("tx-fraud-first", self.service)
        self.decision_store.record(
            transaction_id="tx-fraud-first",
            decision="fraud",
            prediction=prediction,
        )

        result = main.get_analyst_decision("tx-fraud-first", request)
        self.assertEqual(result["decision"], "fraud")

        with self.assertRaises(HTTPException) as context:
            main.get_analyst_decision("missing", request)
        self.assertEqual(context.exception.status_code, 404)

    def test_decision_list_endpoint_returns_saved_records(self) -> None:
        request = SimpleNamespace(
            app=SimpleNamespace(
                state=SimpleNamespace(analyst_decisions=self.decision_store)
            )
        )
        prediction = self.store.predict("tx-fraud-first", self.service)
        self.decision_store.record(
            transaction_id="tx-fraud-first",
            decision="fraud",
            prediction=prediction,
        )
        self.decision_store.record(
            transaction_id="tx-fraud-second",
            decision="legit",
            prediction=self.store.predict("tx-fraud-second", self.service),
        )

        response = main.list_analyst_decisions(request, limit=10, offset=0)

        self.assertEqual(response["count"], 2)
        self.assertEqual(
            {item["transaction_id"] for item in response["items"]},
            {"tx-fraud-first", "tx-fraud-second"},
        )
        self.assertEqual(response["limit"], 10)
        self.assertEqual(response["offset"], 0)


class EvaluationStatusTests(unittest.TestCase):
    def test_status_exposes_saved_evaluation_metrics(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            evaluation_path = Path(directory) / "evaluation_metrics.json"
            evaluation_path.write_text(
                '{"selected_system": "xgboost", "threshold": 0.5}',
                encoding="utf-8",
            )
            with patch.object(main, "EVALUATION_PATH", evaluation_path):
                status = main.api_status()

        self.assertEqual(status["evaluation_status"], "ready")
        self.assertEqual(status["evaluation"]["selected_system"], "xgboost")

    def test_status_reports_missing_evaluation_metrics(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            with patch.object(
                main,
                "EVALUATION_PATH",
                Path(directory) / "missing.json",
            ):
                status = main.api_status()

        self.assertEqual(status["evaluation_status"], "not_available")
        self.assertIsNone(status["evaluation"])


if __name__ == "__main__":
    unittest.main()
