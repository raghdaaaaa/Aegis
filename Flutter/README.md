# Aegis — Flutter

Flutter application workspace for Aegis.

## Create the platform project files

This repository contains the Dart application entry point and feature-first source structure. Generate the native platform folders with the Flutter SDK from this directory:

```bash
flutter create . --project-name aegis
flutter pub get
flutter run
```

## Source structure

```text
lib/
├── main.dart
├── core/
│   ├── constants/
│   ├── errors/
│   ├── network/
│   ├── routing/
│   ├── theme/
│   ├── utils/
│   └── widgets/
└── features/
```

Feature-specific code will be added under `lib/features/<feature_name>/` when the application requirements are defined. Keep shared code in `core/`.

No backend integration or application features have been implemented yet.
