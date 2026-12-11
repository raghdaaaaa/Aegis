# Aegis — Fraud Detection & Analyst Review

Aegis is a machine-learning-based fraud detection project with a Flutter mobile application and a FastAPI backend. It demonstrates how suspicious card transactions can be scored by a trained model, reviewed by an analyst, and tracked through a decision workflow.

> **Project scope:** Aegis is an academic/demo system built around a benchmark transaction dataset. It is not connected to a live bank feed and should not be used to make real financial decisions.

## Project at a glance

| Component | Description |
| --- | --- |
| Flutter app | Analyst-facing mobile interface for transaction review and monitoring |
| FastAPI backend | Model inference, demo transaction data, analyst decisions, and dashboard analytics |
| ML pipeline | Feature engineering and trained fraud-detection models using historical transaction data |
| SQLite | Persistent storage for analyst review decisions |

## Main features

- **Authentication:** Firebase email/password sign-in in the Flutter app.
- **Triage dashboard:** View cases that need analyst attention and review flagged transactions.
- **Transaction assessment:** Run a model prediction for a selected demo transaction.
- **Analyst decisions:** Record a case as fraud, legitimate, OTP sent, or escalated, with the ability to undo a saved decision.
- **Activity and case history:** Review transaction activity and previously recorded decisions.
- **Savings analytics:** View confirmed-fraud transaction value and decision statistics. This is not a calculation of actual money saved.
- **Model Health:** Check API, dataset, model, and saved evaluation-metric availability.
- **Settings:** Access analyst and session settings.

## Repository structure

```text
Aegis/
├── Flutter/                 # Flutter mobile application
│   ├── lib/
│   │   ├── core/             # Shared networking, routing, theme, errors, widgets
│   │   └── features/         # Feature-first application code
│   └── test/                 # Flutter tests and test fixtures
├── ML/
│   ├── backend/              # FastAPI app and backend services
│   ├── dataset/              # Training and test transaction datasets
│   ├── models/               # Trained model artifacts and evaluation metadata
│   ├── notebooks/            # Model exploration and training workflow
│   └── requirements.txt
├── Dockerfile
├── railway.json
├── DEPLOYMENT.md
└── README.md
```

## Technology stack

- **Mobile:** Flutter, Dart
- **Authentication:** Firebase Authentication
- **Backend:** Python, FastAPI, Uvicorn
- **Machine learning:** pandas, NumPy, scikit-learn, XGBoost, joblib
- **Persistence:** SQLite
- **Deployment:** Docker and Railway

## Getting started

### 1. Clone the repository

```bash
git clone https://github.com/raghdaaaaa/Aegis.git
cd Aegis
```

### 2. Run the Flutter application

You need the Flutter SDK installed and a configured Android/iOS device or emulator.

Configure Firebase for your target platform and provide the platform-specific Firebase configuration before running the app. Then:

```powershell
cd Flutter
flutter pub get
flutter run
```

Run the Flutter static analysis and tests from the same directory:

```powershell
flutter analyze
flutter test
```

See [Flutter/README.md](Flutter/README.md) for the app structure and additional client details.

### 3. Set up and run the backend

The ML environment uses Python 3.12. From the repository root:

```powershell
cd ML
py -3.12 -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

Make sure the required dataset files and trained model artifacts are available in the locations described in [ML/README.md](ML/README.md). They are not all included in the Git repository.

Start the API from the `ML/` directory:

```powershell
.venv\Scripts\python.exe -m uvicorn backend.main:app --host 127.0.0.1 --port 8000
```

When the server is running, check:

- Health check: `GET http://127.0.0.1:8000/health`
- API status: `GET http://127.0.0.1:8000/api/status`
- Interactive API documentation: `http://127.0.0.1:8000/docs`

See [ML/README.md](ML/README.md) for model setup, prediction input format, API endpoints, and the ML workflow.

## Backend workflow

The API supports the following main operations:

| Endpoint | Purpose |
| --- | --- |
| `GET /health` | Basic API health check |
| `GET /api/status` | API, model, dataset, and evaluation readiness |
| `GET /demo/transactions` | Browse demo transactions |
| `POST /demo/predict` | Run a prediction for a demo transaction |
| `POST /predict` | Run inference using a transaction and its card history |
| `GET /api/dashboard` | Dashboard queue and daily decision metrics |
| `GET /api/triage/queue` | Retrieve flagged cases for analyst review |
| `POST /api/decisions` | Save an analyst decision |
| `GET /api/decisions` | List saved analyst decisions |
| `GET /api/decisions/{transaction_id}` | Retrieve a saved decision |
| `DELETE /api/decisions/{transaction_id}` | Undo a saved decision |
| `GET /api/analytics` | Retrieve decision analytics |

The API uses the benchmark dataset for demo transactions. Analyst decisions are stored in SQLite; the database is created by the backend at runtime. For deployment, the database and ML assets must be placed on persistent storage as described in [DEPLOYMENT.md](DEPLOYMENT.md).

## Important demo limitations

- The transaction feed is based on benchmark data, not live bank transactions.
- The triage queue uses benchmark fraud labels to select candidate rows for the demo; the model still produces the prediction shown for each case.
- The OTP screen is a local UI preview. No SMS is sent and no cardholder is contacted.
- Recording a fraud decision does not freeze a card or notify a customer.
- Savings analytics show the value of transactions confirmed as fraud; they do not represent verified financial savings or avoided losses.
- Cost estimates and card-history analytics are shown as unavailable when the backend does not provide the required data. The app does not fabricate these values.

## Deployment

The repository includes a Dockerfile and Railway configuration for deploying the FastAPI service. The deployment requires a Railway Volume containing the benchmark datasets and trained model artifacts.

Follow [DEPLOYMENT.md](DEPLOYMENT.md) for the required volume structure, environment settings, deployment steps, and post-deployment checks.

## Documentation

- [Flutter application guide](Flutter/README.md)
- [Machine learning and API guide](ML/README.md)
- [Backend deployment guide](DEPLOYMENT.md)
