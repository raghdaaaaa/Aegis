from collections.abc import AsyncIterator
from contextlib import asynccontextmanager
from datetime import date, datetime
from typing import Any

from fastapi import FastAPI, HTTPException, Query, Request
from pydantic import BaseModel, ConfigDict, StrictInt, StrictStr

from backend.services.demo_transactions import DemoTransactionStore
from backend.services.fraud_inference import FraudInferenceService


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


@asynccontextmanager
async def lifespan(app: FastAPI) -> AsyncIterator[None]:
    app.state.inference_service = FraudInferenceService()
    app.state.demo_transactions = DemoTransactionStore()
    yield


app = FastAPI(title="Aegis Fraud Detection API", lifespan=lifespan)


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/demo/transactions")
def list_demo_transactions(
    request: Request,
    limit: int = Query(default=30, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
) -> dict[str, Any]:
    store: DemoTransactionStore = request.app.state.demo_transactions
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
    store: DemoTransactionStore = request.app.state.demo_transactions
    service: FraudInferenceService = request.app.state.inference_service
    try:
        return store.predict(payload.transaction_id, service)
    except KeyError as exc:
        raise HTTPException(status_code=404, detail="Transaction ID was not found") from exc
    except ValueError as exc:
        raise HTTPException(status_code=422, detail=str(exc)) from exc


@app.post("/predict")
def predict(payload: PredictionRequest, request: Request) -> dict[str, Any]:
    service: FraudInferenceService = request.app.state.inference_service
    try:
        return service.predict_transaction(
            transaction=payload.transaction.model_dump(),
            card_history=[row.model_dump() for row in payload.card_history],
        )
    except ValueError as exc:
        raise HTTPException(status_code=422, detail=str(exc)) from exc
