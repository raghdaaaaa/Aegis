from __future__ import annotations

import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from fastapi.testclient import TestClient

from backend.auth import FirebaseConfigurationError
from backend.main import app
from backend.services.analyst_decisions import AnalystDecisionStore


class _FakeVerifier:
    def __init__(self, claims=None, error=None):
        self.claims = claims or {"uid": "analyst-1", "sub": "analyst-1"}
        self.error = error
        self.tokens: list[str] = []

    def verify_id_token(self, token: str):
        self.tokens.append(token)
        if self.error is not None:
            raise self.error
        return self.claims


class ApiAuthTests(unittest.TestCase):
    def setUp(self) -> None:
        self._temporary_directory = tempfile.TemporaryDirectory()
        self.addCleanup(self._temporary_directory.cleanup)

        app.state.analyst_decisions = AnalystDecisionStore(
            Path(self._temporary_directory.name) / "decisions.sqlite3"
        )
        self.addCleanup(self._reset_state)

        self.verifier = _FakeVerifier()
        app.state.firebase_token_verifier = self.verifier
        self.client = TestClient(app)

    def _reset_state(self) -> None:
        for attribute in (
            "firebase_token_verifier",
            "firebase_token_verifier_error",
            "analyst_decisions",
        ):
            if hasattr(app.state, attribute):
                delattr(app.state, attribute)

    def test_health_and_status_remain_public(self) -> None:
        health = self.client.get("/health")
        status = self.client.get("/api/status")

        self.assertEqual(health.status_code, 200)
        self.assertEqual(health.json(), {"status": "ok"})
        self.assertEqual(status.status_code, 200)
        self.assertEqual(status.json()["api_status"], "online")

    def test_business_routes_reject_missing_token(self) -> None:
        for path in (
            "/demo/transactions",
            "/api/decisions",
            "/api/analytics",
            "/api/dashboard",
            "/api/triage/queue",
        ):
            with self.subTest(path=path):
                response = self.client.get(path)

                self.assertEqual(response.status_code, 401)
                self.assertEqual(
                    response.headers.get("www-authenticate"),
                    "Bearer",
                )

    def test_analyst_identity_cannot_be_supplied_by_client(self) -> None:
        response = self.client.post(
            "/api/decisions",
            headers={"Authorization": "Bearer valid-token"},
            json={
                "transaction_id": "123",
                "decision": "fraud",
                "analyst_id": "forged-user",
            },
        )

        self.assertEqual(response.status_code, 422)

    def test_post_route_rejects_missing_token(self) -> None:
        response = self.client.post(
            "/demo/predict",
            json={"transaction_id": "123"},
        )

        self.assertEqual(response.status_code, 401)
        self.assertEqual(self.verifier.tokens, [])

    def test_non_bearer_scheme_is_rejected(self) -> None:
        response = self.client.get(
            "/api/decisions",
            headers={"Authorization": "Basic abc"},
        )

        self.assertEqual(response.status_code, 401)
        self.assertEqual(self.verifier.tokens, [])

    def test_invalid_or_expired_token_is_rejected_without_leaking_details(
        self,
    ) -> None:
        self.verifier.error = RuntimeError("boom-secret verifier detail")

        response = self.client.get(
            "/api/decisions",
            headers={"Authorization": "Bearer invalid-token"},
        )

        self.assertEqual(response.status_code, 401)
        self.assertNotIn("boom-secret", response.text)
        self.assertEqual(self.verifier.tokens, ["invalid-token"])

    def test_valid_token_is_forwarded_and_allows_access(self) -> None:
        response = self.client.get(
            "/api/decisions",
            headers={"Authorization": "Bearer valid-token"},
        )

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["items"], [])
        self.assertEqual(self.verifier.tokens, ["valid-token"])

    def test_missing_configured_verifier_returns_service_unavailable(self) -> None:
        del app.state.firebase_token_verifier

        with patch(
            "backend.auth.FirebaseAdminTokenVerifier",
            side_effect=FirebaseConfigurationError("secret internal detail"),
        ):
            response = self.client.get(
                "/api/decisions",
                headers={"Authorization": "Bearer valid-token"},
            )

        self.assertEqual(response.status_code, 503)
        self.assertNotIn("secret internal detail", response.text)

    def test_missing_uid_claim_is_rejected(self) -> None:
        self.verifier.claims = {"email": "analyst@example.com"}

        response = self.client.get(
            "/api/decisions",
            headers={"Authorization": "Bearer valid-token"},
        )

        self.assertEqual(response.status_code, 401)


if __name__ == "__main__":
    unittest.main()
