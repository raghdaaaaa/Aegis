from collections.abc import AsyncIterator
from contextlib import asynccontextmanager
from datetime import date, datetime
from pathlib import Path
from typing import Any

from fastapi import FastAPI, HTTPException, Query, Request
from pydantic import BaseModel, ConfigDict, StrictInt, StrictStr

from backend.services.demo_transactions import (
    DemoTransactionStore,
    TEST_PATH,
    TRAIN_PATH,
)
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


MODEL_FILES = [
    "best_model.pkl",
    "best_threshold.pkl",
    "isolation_forest.pkl",
    "decision_layer.pkl",
]


@asynccontextmanager
async def lifespan(app: FastAPI) -> AsyncIterator[None]:
    # ML assets are loaded only when an endpoint needs them.
    yield


app = FastAPI(title="Aegis Fraud Detection API", lifespan=lifespan)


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
