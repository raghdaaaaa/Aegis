# Aegis Flutter App

Flutter mobile application for the Aegis project.

## Setup

From this folder, create the Flutter platform scaffold:

```bash
flutter create . --project-name aegis
flutter pub get
flutter run
```

Run these commands from inside `Flutter/`, not from the repository root.

## Architecture

We will use a simple feature-first structure:

```text
lib/
├── core/
│   ├── constants/
│   ├── errors/
│   ├── network/
│   ├── routing/
│   ├── theme/
│   ├── utils/
│   └── widgets/
└── features/
    └── <feature_name>/
        ├── data/
        │   ├── datasources/
        │   ├── models/
        │   └── repositories/
        └── presentation/
            ├── cubit/
            ├── screens/
            └── widgets/
```

## Rules

- Keep feature-specific code inside its feature folder.
- Put only shared code used by multiple features in `core/`.
- Keep API calls in data sources and repositories, not inside widgets.
- Keep screens focused on UI.
- Use Cubit for feature state where needed; avoid unnecessary layers or packages.
- Add feature folders when their requirements are confirmed instead of creating speculative features.

The ML code and backend remain in the sibling `../ML/` folder.
