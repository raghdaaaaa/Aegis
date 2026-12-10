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
  SavingsPolicyComparison? _policyComparison;
  final Map<SavingsPeriod, SavingsAnalytics> _analytics = {};
  final Map<SavingsPeriod, String> _errors = {};
  final Set<SavingsPeriod> _loadingPeriods = {};

  SavingsPeriod get selectedPeriod => _selectedPeriod;
  SavingsPolicyComparison? get policyComparison => _policyComparison;
  SavingsAnalytics? get currentAnalytics => _analytics[_selectedPeriod];
  bool get isLoading => _loadingPeriods.contains(_selectedPeriod);
  String? get errorMessage => _errors[_selectedPeriod];
  bool get isPolicyTab => _selectedPeriod == SavingsPeriod.halfYear;

  Future<void> load() => _load(_selectedPeriod);

  Future<void> retry() => _load(_selectedPeriod);

  Future<void> selectPeriod(SavingsPeriod period) async {
    if (_selectedPeriod == period) return;
    _selectedPeriod = period;
    notifyListeners();
    if (period == SavingsPeriod.halfYear) {
      if (_policyComparison == null) await _load(period);
    } else if (!_analytics.containsKey(period)) {
      await _load(period);
    }
  }

  Future<void> _load(SavingsPeriod period) async {
    _loadingPeriods.add(period);
    _errors.remove(period);
    notifyListeners();
    try {
      if (period == SavingsPeriod.halfYear) {
        _policyComparison = await _dataSource.getPolicyComparison();
      } else {
        _analytics[period] = await _dataSource.getAnalytics(period);
      }
    } catch (error) {
      _errors[period] = error.toString().replaceFirst('Exception: ', '');
    } finally {
      _loadingPeriods.remove(period);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    if (_ownsDataSource) _dataSource.dispose();
    super.dispose();
  }
}
