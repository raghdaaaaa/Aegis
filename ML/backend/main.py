from datetime import date, datetime, timedelta, timezone
from typing import Any

from fastapi import FastAPI, HTTPException, Query, Request
from pydantic import BaseModel, ConfigDict, StrictInt, StrictStr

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

    return {
        "api_status": "online",
        "model_status": "ready" if model_ready else "not_available",
        "dataset_status": "ready" if dataset_ready else "not_available",
        "prediction_ready": prediction_ready,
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
        prediction = transactions.predict(payload.transaction_id, service)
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


@app.get("/api/dashboard")
def get_dashboard(request: Request) -> dict[str, Any]:
    transactions = get_demo_store(request)
    service = get_inference_service(request)
    decisions = get_decision_store(request)
    reviewed_ids = decisions.reviewed_ids()
    needs_attention = []

    for item in transactions.list_transactions(limit=30):
        transaction_id = item["transaction_id"]
        if transaction_id in reviewed_ids:
            continue
        try:
            result = transactions.predict(transaction_id, service)
        except (KeyError, ValueError):
            continue
        if result["prediction"]["is_fraud"]:
            needs_attention.append(result)

    now = datetime.now(timezone.utc)
    today_start = now.replace(hour=0, minute=0, second=0, microsecond=0)
    stats = decisions.analytics(today_start)
    return {
        "queue_count": len(needs_attention),
        "needs_attention": needs_attention[:5],
        "stats": stats,
    }



@app.get("/api/triage/queue")
def get_triage_queue(
    request: Request,
    limit: int = Query(default=30, ge=1, le=100),
) -> dict[str, Any]:
    transactions = get_demo_store(request)
    service = get_inference_service(request)
    reviewed_ids = get_decision_store(request).reviewed_ids()
    items = []
    offset = 0
    batch_size = min(max(limit * 2, 30), 100)

    while len(items) < limit:
        batch = transactions.list_transactions(limit=batch_size, offset=offset)
        if not batch:
            break
        offset += len(batch)
        for item in batch:
            transaction_id = item["transaction_id"]
            if transaction_id in reviewed_ids:
                continue
            try:
                result = transactions.predict(transaction_id, service)
            except (KeyError, ValueError):
                continue
            if result["prediction"]["is_fraud"]:
                items.append(result)
                if len(items) >= limit:
                    break
        if len(batch) < batch_size:
            break

    return {"items": items, "count": len(items)}
