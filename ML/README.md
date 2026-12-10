# Aegis - Machine Learning

This folder contains the fraud-detection notebook, benchmark datasets, generated model artifacts, and the FastAPI backend.

## Folder layout

- `dataset/`: `fraudTrain.csv` and `fraudTest.csv` source data.
- `notebooks/`: original exploratory/training notebook.
- `models/`: generated `.pkl` model artifacts.
- `backend/`: FastAPI inference API, dataset endpoints, dashboard analytics, and persistent analyst decisions.

## Environment setup

The verified environment uses Python 3.12.10. From `Aegis/ML`, create and activate the isolated environment:

```powershell
py -3.12 -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
python -m ipykernel install --user --name aegis-ml --display-name "Aegis ML"
```

If PowerShell blocks activation, activate it from Command Prompt:

```bat
.venv\Scripts\activate.bat
```

## Run the workflow

Execute the notebook from the project folder:

```powershell
.venv\Scripts\jupyter.exe nbconvert --to notebook --execute "notebooks/ML Project.ipynb" --inplace --ExecutePreprocessor.timeout=3600
```

The notebook resolves both datasets relative to `ML/`, regardless of whether it is launched from `ML/` or `ML/notebooks/`. It saves artifacts under `ML/models/`.

## Integration requirements

The trained pipeline includes the original feature engineering, preprocessing, supervised model, anomaly model, and decision threshold. The API must reproduce the notebook's feature order and historical feature calculations for a transaction. A request containing only raw current transaction fields is insufficient unless the same historical features are supplied or computed consistently.

## Inference interface

Use [backend/services/fraud_inference.py](backend/services/fraud_inference.py) for inference. It is intentionally not a FastAPI endpoint. It loads the real `.pkl` artifacts and applies the same feature-engineering functions and model preprocessing as the notebook.

## Run the API

From `Aegis/ML`, start the API with the project's virtual environment:

```powershell
.venv\Scripts\python.exe -m uvicorn backend.main:app --host 127.0.0.1 --port 8000
```

The API loads `FraudInferenceService` and its model artifacts once at startup. `GET /health` returns `{"status":"ok"}` when the API is running. `GET /api/status` is also public for readiness. All other routes, including `/predict`, `/demo/*`, `/api/decisions`, `/api/analytics`, `/api/dashboard`, and `/api/triage/queue`, require a Firebase ID token:

```http
Authorization: Bearer <Firebase ID token>
```

The token is verified with the Firebase Admin SDK. Configure one of `FIREBASE_CREDENTIALS_JSON`, `FIREBASE_CREDENTIALS`, `GOOGLE_APPLICATION_CREDENTIALS`, or platform Application Default Credentials. Missing or invalid tokens return `401`; a server without credentials returns `503` rather than allowing unauthenticated access. Never commit service-account credentials. See [DEPLOYMENT.md](../DEPLOYMENT.md) for the full environment list.

`POST /predict` accepts the JSON request shown below and returns the service's prediction result. Both the current transaction and each history row are validated against the raw transaction fields; `card_history` is required but may be empty. When historical features are required, callers must supply the complete set of earlier transactions belonging to the same card. The API cannot determine whether a card is genuinely new or verify that the supplied history is complete. Invalid request data or service validation errors return HTTP 422; unexpected inference failures return HTTP 500.

### JSON input

The interface requires the current transaction fields and an explicit `card_history` array containing every earlier transaction for the same card:

```json
{
  "transaction": {
    "trans_date_trans_time": "2020-06-21T12:14:25",
    "cc_num": 5555555555554444,
    "category": "grocery_pos",
    "amt": 45.20,
    "lat": 40.7128,
    "long": -74.0060,
    "merch_lat": 40.7428,
    "merch_long": -73.9760,
    "city_pop": 8400000,
    "dob": "1985-04-12"
  },
  "card_history": [
    {
      "trans_date_trans_time": "2020-06-20T10:30:00",
      "cc_num": 5555555555554444,
      "category": "grocery_pos",
      "amt": 30.10,
      "lat": 40.7128,
      "long": -74.0060,
      "merch_lat": 40.7228,
      "merch_long": -73.9960,
      "city_pop": 8400000,
      "dob": "1985-04-12"
    }
  ]
}
```

`card_history` must not be omitted; an empty array is accepted by the inference service, but does not indicate that the card is genuinely new. When historical features are required, provide every earlier transaction for the same card; every history row must have the same `cc_num` as the current transaction. The API cannot verify that the history is complete. The service rejects missing raw fields or cross-card history rather than silently substituting values.

The exact engineered model features are: `amt`, `log_amt`, `hour`, `day_of_week`, `is_night`, `age`, `log_city_pop`, `distance_km`, `card_prev_txns`, `log_secs_since_last`, `txn_count_1h`, `txn_count_24h`, `amt_sum_24h`, `amt_to_card_mean`, `amt_to_card_max`, `amt_zscore_card`, `hour_familiarity`, `category_share`, `distance_to_usual`, and `category`. Feature metadata is recorded in [models/feature_metadata.json](models/feature_metadata.json).

The following features are derived directly from the current transaction: `amt`, `log_amt`, `hour`, `day_of_week`, `is_night`, `age`, `log_city_pop`, `distance_km`, and `category`. These profile features require history: `card_prev_txns`, `log_secs_since_last`, `txn_count_1h`, `txn_count_24h`, `amt_sum_24h`, `amt_to_card_mean`, `amt_to_card_max`, `amt_zscore_card`, `hour_familiarity`, `category_share`, and `distance_to_usual`.

### Prediction output

```json
{
  "selected_system": "xgboost",
  "raw_supervised_probability": 0.0011287583038210869,
  "calibrated_supervised_probability": 6.668365898043156e-06,
  "calibrated_anomaly_probability": 0.006689202254425746,
  "calibrated_hybrid_probability": 8.818695617921884e-06,
  "threshold": 0.9837456941604614,
  "is_fraud": false,
  "transaction_index": 1561
}
```

The notebook's saved threshold is applied to the raw supervised XGBoost probability. The calibrated and anomaly probabilities are included for inspection; the notebook selected the supervised XGBoost system as `USE_HYBRID=false`.

### Real prediction verification

A real test row was loaded from `fraudTest.csv`. The service used 1,561 earlier training transactions for the same card and predicted:

- Actual test label: `0`
- Raw XGBoost probability: `0.0011287583038210869`
- Threshold: `0.9837456941604614`
- Predicted `is_fraud`: `false`

Run the existing notebook workflow with:

```powershell
.venv\Scripts\jupyter.exe nbconvert --to notebook --execute "notebooks/ML Project.ipynb" --inplace --ExecutePreprocessor.timeout=3600
```


## Analyst decisions and dashboard API

The FastAPI service also exposes the analyst workflow:

- `GET /api/triage/queue?limit=30&scan_offset=0`: returns unreviewed transactions flagged by the model from the demo test dataset. The response includes `scan_offset`, `scan_has_more`, and `candidate_count` so the Flutter queue can request the next page without re-scanning earlier rows. Benchmark fraud labels are used only to select candidates; the model still decides `is_fraud` for every returned case.
- `POST /api/decisions`: stores an analyst decision for a demo transaction. The JSON body contains `transaction_id` and `decision` (`fraud`, `legit`, `otp_sent`, or `escalated`).
- `GET /api/decisions?limit=100&offset=0`: lists saved analyst decisions, newest first.
- `GET /api/decisions/{transaction_id}`: returns one saved analyst decision or `404`.
- `DELETE /api/decisions/{transaction_id}`: removes a saved decision when the analyst uses Undo.
- `GET /api/dashboard`: returns the unreviewed queue and today's saved decision metrics.
- `GET /api/analytics?period=week|month|half_year`: returns persisted decision counts and the value of transactions confirmed as fraud.

`GET /api/status` also exposes the saved notebook evaluation summary from `models/evaluation_metrics.json` when that file is present. Model Health uses only those saved metrics; it reports an unavailable state when the file is missing.

Decisions are stored in SQLite at `$AEGIS_ML_DIR/data/analyst_decisions.sqlite3`. In Railway, `AEGIS_ML_DIR=/app/assets`, which is already mounted to the persistent `aegis-dataset` volume. SQLite is part of Python's standard library, so no additional database service or package is required.

These endpoints operate on the project's demo transaction dataset. They do not represent a live bank feed. The OTP screen remains a local preview because no SMS provider or cardholder phone-number source is configured. The analytics report confirmed fraud transaction value; it does not estimate financial savings or operating costs.

Authentication failures are intentionally generic: the API returns `401` for missing, malformed, expired, or otherwise invalid Firebase ID tokens and does not echo verifier exception details. Automated tests replace the verifier with a fake, so they never need real Firebase credentials or live accounts.
