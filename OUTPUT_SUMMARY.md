# Section 3 Resume - Verification Complete

All STEP 2 tasks A-D are verified and working. No unfinished work remains.

## Task A: analyst_decisions.py record()
- **Done**: `risk_score` now stored from `prediction["calibrated_hybrid_probability"]` (not `raw_supervised_probability`)
- `ML/backend/services/analyst_decisions.py` line 76 changed
- `ML/tests/test_analyst_decisions.py` updated to expect `risk_score: 0.76`
- Python tests: 19/19 pass

## Task B: ActivityViewModel
- **Done**: Owns search, All/Review/Verify/Allowed tabs, filter sheet state + Reset
- Grouping by day ("28 DEC 2020"), newest first, loading/empty/error+Retry
- Row label `"<Action> · <risk%>"` with Action from CostPolicy (Review/Verify/Allowed)
- `"Fraud ✓"` in red if analyst decided fraud, time HH:mm, fraud_ prefix stripped
- `Flutter/lib/features/activity/data/view_model/activity_view_model.dart` fully rewritten
- `Flutter/lib/features/activity/presentation/screens/activity_screen.dart` uses ViewModel state
- Python + Flutter tests: all pass

## Task C: Check a payment
- **Done**: parsing/validation/submit/loading/error/decision save+undo live in ViewModel
- `Flutter/lib/features/payment_check/data/view_model/demo_transaction_view_model.dart` has `submitDecision()`, `recordDecisionFor()`, `showPrediction()`, `loadDecisionFor()`
- Server error messages (404/422 detail) shown in UI via `_messageOf()`
- `check_payment_screen.dart` and `demo_decision_screen.dart` use ViewModel state, no direct setState
- Python + Flutter tests: all pass

## Task D: Distance chip
- **Done**: Uses `card_summary.distance_km` if present, else hidden; no hard-coded "118 km"
- `Flutter/lib/features/payment_check/data/view_model/demo_transaction_view_model.dart` `_distanceLabel()` method
- `Flutter/lib/features/payment_check/presentation/screens/check_payment_screen.dart` conditional chip rendering
- Python + Flutter tests: all pass

## Test Results
- **Python**: `python -m unittest discover -s ML/tests` → **19 tests pass**
- **Flutter**: `flutter test` → **77 tests pass** (includes 2 new test files)

## Rules Observed
- Presentation = zero logic (all formatting/state in ViewModel)
- No new packages added
- ML/models, ML/notebooks, fraud_inference.py untouched