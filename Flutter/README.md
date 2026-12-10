# Aegis Flutter app

The Flutter app is the analyst-facing client for the Aegis fraud-detection API.

## Features

- Firebase email/password sign-in and account creation.
- Today dashboard backed by the API.
- Activity list backed by the demo transaction dataset.
- Triage queue with model predictions, saved analyst decisions, and undo.
- Manual transaction selection and prediction.
- Analytics based on saved analyst decisions.
- Backend and model availability screen.

OTP is a local preview only. No SMS provider, card controls, push notifications, or live bank feed are connected. Decision-cost and notification preferences in Settings are local UI controls and are not persisted.

## Setup

```powershell
flutter pub get
flutter run
```

Configure the Firebase Android app and enable Email/Password authentication in Firebase Console.

The API base URL is configured in `lib/core/network/api_config.dart`. It defaults to the deployed Railway service. Override it for a local Android emulator with:

```powershell
flutter run --dart-define=AEGIS_API_BASE_URL=http://10.0.2.2:8000
```

## Validation

Run from this directory:

```powershell
flutter analyze
flutter test
```

## Source structure

```text
lib/
├── core/
│   ├── network/
│   ├── theme/
│   ├── utils/
│   └── widgets/
└── features/
    ├── activity/
    ├── auth/
    ├── model_health/
    ├── payment_check/
    ├── savings/
    ├── settings/
    ├── startup/
    └── triage/
```

Each feature keeps its data and presentation code together. Shared networking configuration, theme, utilities, and widgets live under `core/`.