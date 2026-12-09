# Aegis model artifacts

The API loads these files from this directory at startup:

- `best_model.pkl`
- `best_threshold.pkl`
- `isolation_forest.pkl`
- `decision_layer.pkl`

The binary artifacts are intentionally not committed to Git. They must be supplied to the deployment image or a persistent model store before the service can start. Do not commit secrets or private credentials here.
