# Aegis API deployment

The repository includes a Dockerfile and Railway configuration for deploying the FastAPI service as a public HTTPS API. The large CSV datasets and trained model files are stored on a Railway Volume, not baked into each image.

## Runtime

- Python 3.12
- Docker build from the repository root
- Start command reads Railway's `PORT`
- Health check: `GET /health`
- Asset directory: `/app/assets` (set by `AEGIS_ML_DIR`)

## Authentication environment

All routes except `GET /health` and `GET /api/status` require a Firebase ID token in `Authorization: Bearer <token>`. The API verifies tokens with the Firebase Admin SDK.

Set exactly one credential source on the API service:

- `FIREBASE_CREDENTIALS_JSON`: the service-account JSON itself, stored as a Railway secret variable.
- `FIREBASE_CREDENTIALS`: path to a mounted service-account JSON file.
- `GOOGLE_APPLICATION_CREDENTIALS`: path to Google application credentials.
- Application Default Credentials, when running on a Google Cloud host.

Optional: `FIREBASE_APP_NAME` (defaults to `aegis-api`). Never commit a service-account file or its contents. If credentials are absent or invalid, protected routes return `503`; they never fall back to unauthenticated access.

The Firebase project used by the backend must be the same project that issues the Flutter client's ID tokens.

## Required files on the volume

Upload this exact structure to the mounted volume:

```
/app/assets/
  dataset/
    fraudTrain.csv
    fraudTest.csv
  models/
    best_model.pkl
    best_threshold.pkl
    isolation_forest.pkl
    decision_layer.pkl
    evaluation_metrics.json
    feature_metadata.json
```

The four pickle files are required for inference. `evaluation_metrics.json` contains the saved notebook evaluation values used by Model Health; without it Model Health reports metrics as unavailable. The two CSV files are required by the demo transaction selector, card-history lookup, and category metadata. The model binaries are intentionally ignored by Git; never commit secrets or credentials.

## Deploy on Railway

1. Create a Railway project and connect this repository.
2. Select the `integration/demo-flow` branch while the integration PR is being tested.
3. Railway detects the root `Dockerfile` and uses `railway.json`.
4. Add a Railway Volume to the API service and set its mount path to `/app/assets`.
5. Upload the `dataset` and `models` directories from the local `ML` folder into that volume. The Railway CLI supports volume file uploads; for example, from the repository root:
   `railway volume files upload .\ML\dataset\fraudTrain.csv /dataset/fraudTrain.csv`
   `railway volume files upload .\ML\dataset\fraudTest.csv /dataset/fraudTest.csv`
   `railway volume files upload .\ML\models\best_model.pkl /models/best_model.pkl`
   Repeat for the other three model files, `evaluation_metrics.json`, and `feature_metadata.json`. Run the commands while linked to the correct Railway project and service.
6. Generate a public domain in Railway.
7. Add the Firebase Admin credential secret described above.
8. Confirm `https://YOUR-DOMAIN/health` returns `{"status":"ok"}`.
9. Confirm `GET /api/status` is public and that `GET /demo/transactions` returns `401` without a token.
10. Sign in through the Flutter app and confirm the same request succeeds with its Firebase ID token.
11. Only after those checks, set Flutter's API base URL to the generated HTTPS domain.

## Resource sizing

The service reads both CSV files into pandas dataframes at startup, so it needs enough RAM for the dataframes, model artifacts, and inference workload. The Railway Hobby volume default is 5 GB; resize it if the actual assets need more space. A successful image build alone does not prove the service can start: verify the health check and demo endpoints after deployment.
