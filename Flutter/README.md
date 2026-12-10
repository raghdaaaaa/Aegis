# Aegis — Flutter

The Flutter client for the Aegis fraud-detection project.

## Run

From this directory:

```powershell
flutter pub get
flutter run
```

Run the checks before committing:

```powershell
flutter analyze
flutter test
```

## Application structure

The app uses a feature-first structure:

- `core/`: shared networking, errors, routing, theme, utilities, and widgets.
- `features/auth/`: Firebase email/password authentication.
- `features/triage/`: dashboard, flagged-transaction review, decision history, and local OTP preview.
- `features/activity/`: transaction activity from the benchmark dataset.
- `features/payment_check/`: model prediction for a selected benchmark transaction.
- `features/savings/`: persisted analyst outcomes and confirmed fraud transaction value.
- `features/model_health/`: API and model readiness.
- `features/settings/`: analyst preferences and session settings.

## Data and integration boundaries

- Transaction examples come from the project's public fraud benchmark dataset. They are not a live bank feed.
- Triage decisions are saved by the backend.
- The OTP flow is a local UI preview. It does not send SMS or contact a cardholder.
- A fraud decision is recorded for analyst review. The app does not freeze cards or send customer notifications.
- Cost estimates and card-history analytics are shown as unavailable when the API does not return those fields. The UI does not invent values.
- Decision-cost automation and notification delivery are not connected, so Settings does not expose placeholder controls.
- The Savings screen reports confirmed fraud transaction value; it does not claim that this amount is actual money saved.

Test fixtures live under `test/fixtures/` and are used only by automated tests. They are not application data.
