import 'package:flutter/foundation.dart';

import '../models/savings_models.dart';

/// Manages the selected reporting window for the Savings screen.
class SavingsViewModel extends ChangeNotifier {
  SavingsViewModel({
    SavingsPeriod initialPeriod = SavingsPeriod.halfYear,
    Map<SavingsPeriod, SavingsPeriodSnapshot>? snapshots,
  })  : _selectedPeriod = initialPeriod,
        _snapshots = snapshots ?? const {};

  final Map<SavingsPeriod, SavingsPeriodSnapshot> _snapshots;
  SavingsPeriod _selectedPeriod;

  SavingsPeriod get selectedPeriod => _selectedPeriod;

  SavingsPeriodSnapshot? get currentSnapshot => _snapshots[_selectedPeriod];

  void selectPeriod(SavingsPeriod period) {
    if (_selectedPeriod == period) return;
    _selectedPeriod = period;
    notifyListeners();
  }
}
