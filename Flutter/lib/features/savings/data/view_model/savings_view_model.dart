import 'package:flutter/foundation.dart';

import '../data_sources/savings_data_source.dart';
import '../models/savings_models.dart';

class SavingsViewModel extends ChangeNotifier {
  SavingsViewModel({
    SavingsPeriod initialPeriod = SavingsPeriod.halfYear,
    SavingsDataSource? dataSource,
  })  : _selectedPeriod = initialPeriod,
        _dataSource = dataSource ?? SavingsDataSource(),
        _ownsDataSource = dataSource == null;

  final SavingsDataSource _dataSource;
  final bool _ownsDataSource;

  SavingsPeriod _selectedPeriod;
  final Map<SavingsPeriod, SavingsPeriodSnapshot> _snapshots = {};

  bool isLoading = false;
  String? errorMessage;

  SavingsPeriod get selectedPeriod => _selectedPeriod;
  SavingsPeriodSnapshot? get currentSnapshot => _snapshots[_selectedPeriod];

  // All tabs display live analyst analytics, including the six-month period.
  bool get isTestPeriodMode => false;

  Future<void> load({SavingsPeriod? period}) async {
    final requestedPeriod = period ?? _selectedPeriod;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final snapshot = await _dataSource.getSnapshot(requestedPeriod);
      _snapshots[requestedPeriod] = snapshot;
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectPeriod(SavingsPeriod period) async {
    if (_selectedPeriod == period) return;

    _selectedPeriod = period;
    errorMessage = null;

    if (!_snapshots.containsKey(period)) {
      await load(period: period);
    } else {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    if (_ownsDataSource) {
      _dataSource.dispose();
    }
    super.dispose();
  }
}
