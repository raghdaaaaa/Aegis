from __future__ import annotations

import os
import sqlite3
from contextlib import contextmanager
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Iterator


DEFAULT_DB_PATH = Path(os.environ.get("AEGIS_ML_DIR", Path(__file__).resolve().parents[2])) / "data" / "analyst_decisions.sqlite3"


class AnalystDecisionStore:
    def __init__(self, db_path: Path | None = None) -> None:
        self.db_path = Path(db_path or DEFAULT_DB_PATH)
        self.db_path.parent.mkdir(parents=True, exist_ok=True)
        with self._connection() as connection:
            connection.execute(
                """
                CREATE TABLE IF NOT EXISTS analyst_decisions (
                    transaction_id TEXT PRIMARY KEY,
                    decision TEXT NOT NULL CHECK (
                        decision IN ('fraud', 'legit', 'otp_sent', 'escalated')
                    ),
                    is_model_fraud INTEGER NOT NULL,
                    amount REAL NOT NULL,
                    merchant TEXT NOT NULL,
                    category TEXT NOT NULL,
                    risk_score REAL NOT NULL,
                    analyst_id TEXT,
                    created_at TEXT NOT NULL
                )
                """
            )
            connection.execute(
                "CREATE INDEX IF NOT EXISTS idx_analyst_decisions_created_at "
                "ON analyst_decisions(created_at)"
            )

    def _connect(self) -> sqlite3.Connection:
        connection = sqlite3.connect(self.db_path, timeout=15)
        connection.row_factory = sqlite3.Row
        return connection

    @contextmanager
    def _connection(self) -> Iterator[sqlite3.Connection]:
        connection = self._connect()
        try:
            with connection:
                yield connection
        finally:
            connection.close()

    def record(
        self,
        *,
        transaction_id: str,
        decision: str,
        prediction: dict[str, Any],
        analyst_id: str | None = None,
    ) -> dict[str, Any]:
        if decision not in {"fraud", "legit", "otp_sent", "escalated"}:
            raise ValueError("Unsupported analyst decision")

        transaction = prediction["transaction"]
        model_prediction = prediction["prediction"]
        created_at = datetime.now(timezone.utc).isoformat()
        values = (
            transaction_id,
            decision,
            int(bool(model_prediction["is_fraud"])),
            float(transaction["amount"]),
            str(transaction["merchant"]),
            str(transaction["category"]),
            # Same score the Activity / Today / Triage screens display.
            float(model_prediction["calibrated_hybrid_probability"]),
            analyst_id,
            created_at,
        )
        with self._connection() as connection:
            connection.execute(
                """
                INSERT INTO analyst_decisions (
                    transaction_id, decision, is_model_fraud, amount,
                    merchant, category, risk_score, analyst_id, created_at
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
                ON CONFLICT(transaction_id) DO UPDATE SET
                    decision = excluded.decision,
                    is_model_fraud = excluded.is_model_fraud,
                    amount = excluded.amount,
                    merchant = excluded.merchant,
                    category = excluded.category,
                    risk_score = excluded.risk_score,
                    analyst_id = excluded.analyst_id,
                    created_at = excluded.created_at
                """,
                values,
            )
        return {
            "transaction_id": transaction_id,
            "decision": decision,
            "is_model_fraud": bool(values[2]),
            "amount": values[3],
            "merchant": values[4],
            "category": values[5],
            "risk_score": values[6],
            "analyst_id": values[7],
            "created_at": created_at,
        }

    def get(self, transaction_id: str) -> dict[str, Any] | None:
        with self._connection() as connection:
            row = connection.execute(
                "SELECT * FROM analyst_decisions WHERE transaction_id = ?",
                (transaction_id,),
            ).fetchone()
        return None if row is None else self._row_to_dict(row)

    def list(self, limit: int = 100, offset: int = 0) -> list[dict[str, Any]]:
        with self._connection() as connection:
            rows = connection.execute(
                """
                SELECT * FROM analyst_decisions
                ORDER BY created_at DESC, transaction_id ASC
                LIMIT ? OFFSET ?
                """,
                (limit, offset),
            ).fetchall()
        return [self._row_to_dict(row) for row in rows]

    @staticmethod
    def _row_to_dict(row: sqlite3.Row) -> dict[str, Any]:
        return {
            "transaction_id": str(row["transaction_id"]),
            "decision": str(row["decision"]),
            "is_model_fraud": bool(row["is_model_fraud"]),
            "amount": float(row["amount"]),
            "merchant": str(row["merchant"]),
            "category": str(row["category"]),
            "risk_score": float(row["risk_score"]),
            "analyst_id": row["analyst_id"],
            "created_at": str(row["created_at"]),
        }

    def delete(self, transaction_id: str) -> None:
        with self._connection() as connection:
            connection.execute(
                "DELETE FROM analyst_decisions WHERE transaction_id = ?",
                (transaction_id,),
            )

    def reviewed_ids(self) -> set[str]:
        with self._connection() as connection:
            rows = connection.execute(
                "SELECT transaction_id FROM analyst_decisions"
            ).fetchall()
        return {str(row["transaction_id"]) for row in rows}

    def analytics(self, start: datetime) -> dict[str, Any]:
        start_iso = start.astimezone(timezone.utc).isoformat()
        with self._connection() as connection:
            rows = connection.execute(
                """
                SELECT decision, COUNT(*) AS count,
                       COALESCE(SUM(CASE WHEN decision = 'fraud' THEN amount ELSE 0 END), 0) AS fraud_value
                FROM analyst_decisions
                WHERE created_at >= ?
                GROUP BY decision
                """,
                (start_iso,),
            ).fetchall()
            total = connection.execute(
                "SELECT COUNT(*) AS count FROM analyst_decisions WHERE created_at >= ?",
                (start_iso,),
            ).fetchone()["count"]
            fraud_value = connection.execute(
                """
                SELECT COALESCE(SUM(amount), 0) AS amount
                FROM analyst_decisions
                WHERE created_at >= ? AND decision = 'fraud'
                """,
                (start_iso,),
            ).fetchone()["amount"]

        counts = {str(row["decision"]): int(row["count"]) for row in rows}
        return {
            "reviewed_count": int(total),
            "fraud_confirmed_count": counts.get("fraud", 0),
            "legit_count": counts.get("legit", 0),
            "otp_sent_count": counts.get("otp_sent", 0),
            "escalated_count": counts.get("escalated", 0),
            "confirmed_fraud_value": float(fraud_value),
        }
