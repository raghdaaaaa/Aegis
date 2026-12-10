"""Firebase Authentication for the FastAPI backend.

Every non-public route depends on :func:`require_firebase_user`, which verifies
the ``Authorization: Bearer <Firebase ID token>`` header with the Firebase Admin
SDK. Public health/readiness endpoints stay unauthenticated.

Credentials are never hard-coded. Configure one of:

- ``FIREBASE_CREDENTIALS_JSON``: service-account JSON in an environment secret.
- ``FIREBASE_CREDENTIALS``: path to a Firebase service-account JSON file.
- ``GOOGLE_APPLICATION_CREDENTIALS``: standard Google application credentials.
- Application Default Credentials supplied by the hosting platform.

On Railway (or any non-Google host) set ``FIREBASE_CREDENTIALS`` to a mounted
service-account file. Do not commit that file.
"""

from __future__ import annotations

import json
import os
from typing import Any, Protocol

from fastapi import Depends, HTTPException, Request, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

_TOKEN_SCHEME = HTTPBearer(
    auto_error=False,
    description="Firebase ID token obtained after sign-in.",
)


class FirebaseConfigurationError(RuntimeError):
    """Raised when Firebase Admin cannot be initialized."""


class TokenVerifier(Protocol):
    def verify_id_token(self, token: str) -> dict[str, Any]:
        """Return token claims or raise when the token is invalid."""


class FirebaseAdminTokenVerifier:
    """Thin wrapper around ``firebase_admin.auth.verify_id_token``."""

    def __init__(self) -> None:
        try:
            import firebase_admin
            from firebase_admin import auth as firebase_auth
            from firebase_admin import credentials
        except ImportError as exc:  # pragma: no cover - depends on install
            raise FirebaseConfigurationError(
                "The firebase-admin package is not installed."
            ) from exc

        self._firebase_auth = firebase_auth
        app_name = os.getenv("FIREBASE_APP_NAME", "aegis-api")

        try:
            self._app = firebase_admin.get_app(app_name)
        except ValueError:
            credential_path = os.getenv("FIREBASE_CREDENTIALS") or os.getenv(
                "GOOGLE_APPLICATION_CREDENTIALS"
            )
            credential_json = os.getenv("FIREBASE_CREDENTIALS_JSON")
            try:
                if credential_json:
                    credential_payload = json.loads(credential_json)
                    if not isinstance(credential_payload, dict):
                        raise ValueError(
                            "FIREBASE_CREDENTIALS_JSON must be a JSON object."
                        )
                    credential = credentials.Certificate(credential_payload)
                elif credential_path:
                    credential = credentials.Certificate(credential_path)
                else:
                    credential = credentials.ApplicationDefault()
                self._app = firebase_admin.initialize_app(
                    credential,
                    name=app_name,
                )
            except Exception as exc:  # pragma: no cover - environment specific
                raise FirebaseConfigurationError(
                    "Firebase Admin credentials are not configured."
                ) from exc

    def verify_id_token(self, token: str) -> dict[str, Any]:
        return self._firebase_auth.verify_id_token(token, app=self._app)


def _unauthorized(detail: str = "A valid Firebase ID token is required.") -> HTTPException:
    return HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail=detail,
        headers={"WWW-Authenticate": "Bearer"},
    )


def get_token_verifier(request: Request) -> TokenVerifier:
    """Return the app's verifier, creating it once per process.

    Tests replace ``app.state.firebase_token_verifier`` with a fake, so no real
    Firebase credentials are needed in the test suite.
    """
    verifier = getattr(request.app.state, "firebase_token_verifier", None)
    if verifier is not None:
        return verifier

    configuration_error = getattr(
        request.app.state,
        "firebase_token_verifier_error",
        None,
    )
    if configuration_error is not None:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Authentication is not configured on this server.",
        )

    try:
        verifier = FirebaseAdminTokenVerifier()
    except FirebaseConfigurationError as exc:
        request.app.state.firebase_token_verifier_error = str(exc)
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Authentication is not configured on this server.",
        ) from exc

    request.app.state.firebase_token_verifier = verifier
    return verifier


def require_firebase_user(
    request: Request,
    credentials: HTTPAuthorizationCredentials | None = Depends(_TOKEN_SCHEME),
) -> dict[str, Any]:
    """FastAPI dependency that rejects missing, invalid, or expired tokens."""
    if credentials is None or not credentials.credentials.strip():
        raise _unauthorized()

    if credentials.scheme.lower() != "bearer":
        raise _unauthorized()

    verifier = get_token_verifier(request)
    try:
        claims = verifier.verify_id_token(credentials.credentials)
    except Exception:  # noqa: BLE001 - all verification failures are a 401
        raise _unauthorized("The Firebase ID token is invalid or expired.") from None

    if not isinstance(claims, dict) or not (claims.get("uid") or claims.get("sub")):
        raise _unauthorized("The Firebase ID token is invalid or expired.")

    request.state.firebase_user = claims
    return claims
