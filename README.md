# Aegis

Aegis is a fraud-detection demo with a Flutter analyst app and a FastAPI inference backend.

## Project structure

- `Flutter/` — mobile app, Firebase email/password authentication, dashboard, activity, triage, and analytics screens.
- `ML/` — model notebook, fraud datasets, trained model artifacts, FastAPI backend, and backend tests.

The current workflow uses the project's fraud test dataset. It is not connected to a live bank transaction feed.

## Run the Flutter app

```powershell
cd Flutter
flutter pub get
flutter run
```

The app uses the deployed Railway API by default. To point it to a local backend, run the Android emulator with:

```powershell
flutter run --dart-define=AEGIS_API_BASE_URL=http://10.0.2.2:8000
```

Configure the Firebase Android app and enable Email/Password authentication before testing sign-in.

## Run the backend locally

```powershell
cd ML
py -3.12 -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
python -m uvicorn backend.main:app --host 0.0.0.0 --port 8000
```

Run backend unit tests from `ML/`:

```powershell
python -m unittest discover -s tests -v
```

See [Flutter/README.md](Flutter/README.md) and [ML/README.md](ML/README.md) for details and current integration limits.