import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:aegis/core/networking/api_config.dart';
import 'package:http/http.dart' as http;

import '../models/savings_models.dart';

class SavingsViewModel extends ChangeNotifier {
  SavingsViewModel({SavingsPeriod initialPeriod = SavingsPeriod.halfYear}) :
        _selectedPeriod = initialPeriod,
        _snapshots = {};

  late SavingsPeriod _selectedPeriod;
  final Map<SavingsPeriod, SavingsPeriodSnapshot> _snapshots;
  bool isLoading = false;
  String? errorMessage;
  bool isTestPeriod = false;

  SavingsPeriod get selectedPeriod => _selectedPeriod;
  SavingsPeriodSnapshot? get currentSnapshot => _snapshots[_selectedPeriod];
  bool get isTestPeriodMode => isTestPeriod;

  Future<void> load({SavingsPeriod? period, bool fromApi = true}) async {
    final requestedPeriod = period ?? _selectedPeriod;
    isLoading = true;
    errorMessage = null;
    isTestPeriod = requestedPeriod == SavingsPeriod.halfYear;
    notifyListeners();
    try {
      if (isTestPeriod || !fromApi) {
        // Load fixed policy comparison data from JSON via API or use empty state
        final json = await _loadPolicyComparison();
        final snapshot = SavingsPeriodSnapshot.fromMap(
          requestedPeriod,
          json as Map<String, dynamic>,
        );
        _snapshots[requestedPeriod] = snapshot;
      } else {
        // Load from analytics API for Week/Month
        final client = http.Client();
        final periodName = switch (requestedPeriod) {
          SavingsPeriod.week => 'week',
          SavingsPeriod.month => 'month',
          _ => 'half_year',
        };
        final response = await client
            .get(
              Uri.parse('${ApiConfig.baseUrl}/api/savings').replace(
                queryParameters: {'period': periodName},
              ),
            )
            .timeout(const Duration(seconds: 12));
        if (response.statusCode < 200 || response.statusCode >= 300) {
          // API unavailable - show empty state instead of error
          isLoading = false;
          notifyListeners();
          return;
        }
        final body = response.body;
        final json = jsonDecode(body) as Map<String, dynamic>;
        final snapshot = SavingsPeriodSnapshot.fromAnalyticsApi(
          requestedPeriod,
          json as Map<String, dynamic>,
        );
        _snapshots[requestedPeriod] = snapshot;
      }
      isLoading = false;
      notifyListeners();
    } catch (error) {
      // API unavailable or error - show empty state
      isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> _loadPolicyComparison() async {
    final client = http.Client();
    final response = await client
        .get(
          Uri.parse('${ApiConfig.baseUrl}/api/savings'),
        )
        .timeout(const Duration(seconds: 12));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      // Fallback: return empty structure if backend not available
      return {
        'period': 'half_year',
        'periodLabel': 'Test period',
        'savedPer100kLabel': '—',
        'totalSavingsLabel': '—',
        'comparisonLine': 'Confirmed fraud value (Test period): —',
        'aegisCostLabel': 'Review outcomes',
        'comparisons': [],
        'costBreakdown': [],
      };
    }
    final body = response.body;
    final json = jsonDecode(body) as Map<String, dynamic>;
    return json;
  }

  void selectPeriod(SavingsPeriod period) {
    if (_selectedPeriod == period) return;
    _selectedPeriod = period;
    if (!_snapshots.containsKey(period)) {
      load(period: period);
    } else {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    // No persistent data source to dispose; API is stateless.
    super.dispose();
  }
}