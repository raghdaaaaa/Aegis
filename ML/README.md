# Aegis - Machine Learning

This folder contains the fraud-detection model and its API integration.

## Current status

The original model-training source code and datasets have not been added to this branch yet. Add the existing notebook or Python training script before implementing or running model training. Do not replace the original feature engineering, target definition, threshold selection, or model evaluation with placeholder logic.

## Folder layout

- `dataset/`: source CSV files used for training and evaluation (keep private or use Git LFS if they are too large).
- `notebooks/`: original exploratory/training notebook.
- `models/`: generated model artifacts. These are created by training; do not commit them until their size and sharing requirements are checked.
- `backend/`: FastAPI application that loads the trained artifacts and exposes prediction endpoints.

## Local setup

Use Python 3.11 in a virtual environment from this folder:

```powershell
py -3.11 -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
```

If PowerShell blocks activation, run the commands from Command Prompt instead:

```bat
.venv\Scripts\activate.bat
```

## Important integration requirement

The trained model uses historical transaction features (for example, transaction counts and card-level amount statistics). The API must calculate those features using the same logic and data history used during training. A prediction request containing only the current transaction is not sufficient unless all required historical features are supplied or computed consistently.

## Next steps

1. Add the original notebook/training code and its matching dataset.
2. Review and convert the actual training pipeline to a reproducible Python script.
3. Train locally and verify the generated artifacts.
4. Implement the API using the exact training feature order and preprocessing.
5. Test predictions before connecting the Flutter app.
