import json
from datetime import date, datetime, timedelta, timezone
from typing import Any

from fastapi import FastAPI, HTTPException, Query, Request
from pydantic import BaseModel, ConfigDict, Field, StrictInt, StrictStr

from backend.services.demo_transactions import (
    DemoTransactionStore,
    TEST_PATH,
    TRAIN_PATH,
)
from backend.services.analyst_decisions import AnalystDecisionStore
from backend.services.fraud_inference import (
    MODELS_DIR,
    FraudInferenceService,
)


class Transaction(BaseModel):
    model_config = ConfigDict(extra="forbid", allow_inf_nan=False)

    trans_date_trans_time: datetime
    cc_num: StrictInt | StrictStr
    category: str
    amt: float
    lat: float
    long: float
    merch_lat: float
    merch_long: float
    city_pop: float
    dob: date


class PredictionRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    transaction: Transaction
    card_history: list[Transaction]


class DemoPredictionRequest(BaseModel):
    transaction_id: StrictStr
    amount: float | None = Field(default=None, gt=0, allow_inf_nan=False)
    merchant: StrictStr | None = Field(default=None, min_length=1, max_length=200)
    category: StrictStr | None = Field(default=None, min_length=1, max_length=64)
    date_time: datetime | None = None


class AnalystDecisionRequest(BaseModel):
    transaction_id: StrictStr
    decision: StrictStr
    analyst_id: StrictStr | None = None


MODEL_FILES = [
    "best_model.pkl",
    "best_threshold.pkl",
    "isolation_forest.pkl",
    "decision_layer.pkl",
]
EVALUATION_PATH = MODELS_DIR / "evaluation_metrics.json"


def load_evaluation_metrics() -> dict[str, Any] | None:
    try:
        with EVALUATION_PATH.open("r", encoding="utf-8") as handle:
            payload = json.load(handle)
    except (OSError, ValueError):
        return None
    return payload if isinstance(payload, dict) else None


app = FastAPI(title="Aegis Fraud Detection API")


def get_inference_service(request: Request) -> FraudInferenceService:
    service = getattr(request.app.state, "inference_service", None)
    if service is None:
        try:
            service = FraudInferenceService()
        except FileNotFoundError as exc:
            raise HTTPException(
                status_code=503,
                detail="Model or dataset files are not available",
            ) from exc
        request.app.state.inference_service = service
    return service


def get_demo_store(request: Request) -> DemoTransactionStore:
    store = getattr(request.app.state, "demo_transactions", None)
    if store is None:
        try:
            store = DemoTransactionStore()
        except FileNotFoundError as exc:
            raise HTTPException(
                status_code=503,
                detail="Dataset files are not available",
            ) from exc
        request.app.state.demo_transactions = store
    return store


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/api/status")
def api_status() -> dict[str, Any]:
    dataset_files = [TEST_PATH, TRAIN_PATH]
    model_files = [MODELS_DIR / name for name in MODEL_FILES]

    missing_datasets = [path.name for path in dataset_files if not path.is_file()]
    missing_models = [path.name for path in model_files if not path.is_file()]

    dataset_ready = not missing_datasets
    model_ready = not missing_models
    prediction_ready = dataset_ready and model_ready
    evaluation = load_evaluation_metrics()

    return {
        "api_status": "online",
        "model_status": "ready" if model_ready else "not_available",
        "dataset_status": "ready" if dataset_ready else "not_available",
        "prediction_ready": prediction_ready,
        "evaluation_status": "ready" if evaluation is not None else "not_available",
        "evaluation": evaluation,
        "missing_files": missing_datasets + missing_models,
    }


@app.get("/demo/transactions")
def list_demo_transactions(
    request: Request,
    limit: int = Query(default=30, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
) -> dict[str, Any]:
    store = get_demo_store(request)
    return {
        "items": store.list_transactions(limit=limit, offset=offset),
        "limit": limit,
        "offset": offset,
    }


@app.post("/demo/predict")
def predict_demo_transaction(
    payload: DemoPredictionRequest,
    request: Request,
) -> dict[str, Any]:
    store = get_demo_store(request)
    service = get_inference_service(request)
    try:
        if any(
            value is not None
            for value in (payload.amount, payload.merchant, payload.category, payload.date_time)
        ):
            return store.predict_with_overrides(
                payload.transaction_id,
                service,
                amount=payload.amount,
                merchant=payload.merchant,
                category=payload.category,
                date_time=payload.date_time,
            )
        return store.predict(payload.transaction_id, service)
    except KeyError as exc:
        raise HTTPException(status_code=404, detail="Transaction ID was not found") from exc
    except ValueError as exc:
        raise HTTPException(status_code=422, detail=str(exc)) from exc


@app.post("/predict")
def predict(payload: PredictionRequest, request: Request) -> dict[str, Any]:
    service = get_inference_service(request)
    try:
        return service.predict_transaction(
            transaction=payload.transaction.model_dump(),
            card_history=[row.model_dump() for row in payload.card_history],
        )
    except ValueError as exc:
        raise HTTPException(status_code=422, detail=str(exc)) from exc


def get_decision_store(request: Request) -> AnalystDecisionStore:
    store = getattr(request.app.state, "analyst_decisions", None)
    if store is None:
        store = AnalystDecisionStore()
        request.app.state.analyst_decisions = store
    return store


@app.post("/api/decisions")
def record_analyst_decision(
    payload: AnalystDecisionRequest,
    request: Request,
) -> dict[str, Any]:
    transactions = get_demo_store(request)
    service = get_inference_service(request)
    decisions = get_decision_store(request)
    try:
        prediction = transactions.prediction_for_decision(
            payload.transaction_id,
            service,
        )
        return decisions.record(
            transaction_id=payload.transaction_id,
            decision=payload.decision,
            prediction=prediction,
            analyst_id=payload.analyst_id,
        )
    except KeyError as exc:
        raise HTTPException(status_code=404, detail="Transaction ID was not found") from exc
    except ValueError as exc:
        raise HTTPException(status_code=422, detail=str(exc)) from exc


@app.get("/api/decisions")
def list_analyst_decisions(
    request: Request,
    limit: int = Query(default=100, ge=1, le=500),
    offset: int = Query(default=0, ge=0),
) -> dict[str, Any]:
    decisions = get_decision_store(request).list(limit=limit, offset=offset)
    return {
        "items": decisions,
        "count": len(decisions),
        "limit": limit,
        "offset": offset,
    }


@app.get("/api/decisions/{transaction_id}")
def get_analyst_decision(
    transaction_id: str,
    request: Request,
) -> dict[str, Any]:
    decision = get_decision_store(request).get(transaction_id)
    if decision is None:
        raise HTTPException(status_code=404, detail="Analyst decision was not found")
    return decision


@app.delete("/api/decisions/{transaction_id}")
def delete_analyst_decision(
    transaction_id: str,
    request: Request,
) -> dict[str, str]:
    get_decision_store(request).delete(transaction_id)
    return {"transaction_id": transaction_id, "status": "deleted"}


@app.get("/api/analytics")
def get_analytics(
    request: Request,
    period: str = Query(default="half_year", pattern="^(week|month|half_year)$"),
) -> dict[str, Any]:
    now = datetime.now(timezone.utc)
    durations = {
        "week": timedelta(days=7),
        "month": timedelta(days=30),
        "half_year": timedelta(days=183),
    }
    result = get_decision_store(request).analytics(now - durations[period])
    return {"period": period, **result}


def _build_triage_queue(
    request: Request,
    *,
    limit: int,
    scan_offset: int,
) -> dict[str, Any]:
    """Build a queue response using resolved values, independent of FastAPI."""
    transactions = get_demo_store(request)
    service = get_inference_service(request)
    reviewed_ids = get_decision_store(request).reviewed_ids()
    result = transactions.flagged_candidates(
        service=service,
        reviewed_ids=reviewed_ids,
        limit=limit,
        scan_offset=scan_offset,
    )
    return {
        **result,
        "count": len(result["items"]),
        "candidate_source": "benchmark_fraud_labels",
        "demo_note": (
            "Benchmark fraud labels select candidate rows so the demo queue can "
            "skip empty ranges; the model still decides is_fraud for each case."
        ),
    }


@app.get("/api/dashboard")
def get_dashboard(request: Request) -> dict[str, Any]:
    # Do not call the FastAPI route function here: its Query defaults are
    # dependency descriptors when invoked directly from Python.
    queue = _build_triage_queue(request, limit=30, scan_offset=0)
    now = datetime.now(timezone.utc)
    today_start = now.replace(hour=0, minute=0, second=0, microsecond=0)
    stats = get_decision_store(request).analytics(today_start)
    return {
        "queue_count": queue["count"],
        "needs_attention": queue["items"][:5],
        "stats": stats,
    }


@app.get("/api/triage/queue")
def get_triage_queue(
    request: Request,
    limit: int = Query(default=30, ge=1, le=100),
    scan_offset: int = Query(default=0, ge=0),
) -> dict[str, Any]:
    return _build_triage_queue(
        request, limit=limit, scan_offset=scan_offset
    )


@app.get("/api/savings")
def get_savings_comparison(request: Request) -> dict[str, Any]:
    import os, json
    data_path = os.path.join(os.path.dirname(__file__), 'data', 'policy_comparison.json')
    if os.path.isfile(data_path):
        with open(data_path, 'r') as f:
            data = json.load(f)
        return data
    return {"strategies": []}
