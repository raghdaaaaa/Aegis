from collections.abc import AsyncIterator
from contextlib import asynccontextmanager
from datetime import date, datetime
from typing import Any

from fastapi import FastAPI, HTTPException, Request
from pydantic import BaseModel, ConfigDict, StrictInt, StrictStr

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


@asynccontextmanager
async def lifespan(app: FastAPI) -> AsyncIterator[None]:
    app.state.inference_service = FraudInferenceService()
    yield


app = FastAPI(title="Aegis Fraud Detection API", lifespan=lifespan)


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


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
