import 'package:flutter/foundation.dart';

import '../data_sources/savings_data_source.dart';
import '../models/savings_models.dart';

class SavingsViewModel extends ChangeNotifier {
  SavingsViewModel({
    SavingsPeriod initialPeriod = SavingsPeriod.halfYear,
    Map<SavingsPeriod, SavingsPeriodSnapshot>? snapshots,
    SavingsDataSource? dataSource,
  })  : _selectedPeriod = initialPeriod,
        _snapshots = snapshots ?? {},
        _dataSource = dataSource;

  final Map<SavingsPeriod, SavingsPeriodSnapshot> _snapshots;
  final SavingsDataSource? _dataSource;
  SavingsPeriod _selectedPeriod;
  bool isLoading = false;
  String? errorMessage;

  SavingsPeriod get selectedPeriod => _selectedPeriod;
  SavingsPeriodSnapshot? get currentSnapshot => _snapshots[_selectedPeriod];

  Future<void> load({SavingsPeriod? period}) async {
    if (_dataSource == null) return;
    final requestedPeriod = period ?? _selectedPeriod;
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      _snapshots[requestedPeriod] =
          await _dataSource.getSnapshot(requestedPeriod);
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void selectPeriod(SavingsPeriod period) {
    if (_selectedPeriod == period) return;
    _selectedPeriod = period;
    if (!_snapshots.containsKey(period) && _dataSource != null) {
      load();
    } else {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _dataSource?.dispose();
    super.dispose();
  }
}
