# Aegis API deployment

The repository now includes a Dockerfile and Railway configuration for deploying the FastAPI service as a public HTTPS API.

## Runtime

- Python 3.12
- Docker build from the repository root
- Start command reads Railway's `PORT`
- Health check: `GET /health`

## Required runtime files

The API cannot start without all four trained artifacts in `ML/models/`:

- `best_model.pkl`
- `best_threshold.pkl`
- `isolation_forest.pkl`
- `decision_layer.pkl`

These files are not tracked by Git (the model directory ignores pickle files). Supply them to the deployment image or mount them from persistent storage before deploying. Never put credentials in the repository.

The demo API also reads both CSV files from `ML/dataset/`. They are tracked with Git LFS, so confirm the deployment build receives the actual LFS objects rather than small pointer files.

## Deploy on Railway

1. Create a Railway project and deploy this GitHub repository.
2. Select the `integration/demo-flow` branch while the integration PR is being tested.
3. Railway detects the root `Dockerfile` and uses `railway.json`.
4. Make the four model artifacts and the two real dataset files available at the paths above.
5. Generate a public domain in Railway.
6. Confirm `https://YOUR-DOMAIN/health` returns `{"status":"ok"}`.
7. Update Flutter's API base URL to the generated HTTPS domain only after the hosted endpoints pass the demo transaction-list and prediction checks.

## Important

The service loads both datasets into memory at startup. Choose a deployment size with enough RAM for the CSV data, pandas dataframes, model artifacts, and inference workload. A successful image build alone does not prove the service can start; verify the health check and both demo endpoints after deployment.
