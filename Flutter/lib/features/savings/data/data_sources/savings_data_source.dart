import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:aegis/core/networking/api_config.dart';

import '../models/savings_models.dart';

class SavingsDataSource {
  SavingsDataSource({http.Client? client})
      : _client = client ?? http.Client(),
        _ownsClient = client == null;

  final http.Client _client;
  final bool _ownsClient;

  Future<SavingsPolicyComparison> getPolicyComparison() async {
    final response = await _client
        .get(Uri.parse('${ApiConfig.baseUrl}/api/savings'))
        .timeout(const Duration(seconds: 12));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Savings request failed (${response.statusCode})');
    }
    final raw = jsonDecode(response.body);
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('Invalid savings response');
    }
    return SavingsPolicyComparison.fromApiJson(raw);
  }

  Future<SavingsAnalytics> getAnalytics(SavingsPeriod period) async {
    final periodName = switch (period) {
      SavingsPeriod.week => 'week',
      SavingsPeriod.month => 'month',
      SavingsPeriod.halfYear => 'half_year',
    };
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/analytics')
        .replace(queryParameters: {'period': periodName});
    final response =
        await _client.get(uri).timeout(const Duration(seconds: 12));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Analytics request failed (${response.statusCode})');
    }
    final raw = jsonDecode(response.body);
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('Invalid analytics response');
    }
    return SavingsAnalytics.fromApiJson(raw);
  }

  void dispose() {
    if (_ownsClient) _client.close();
  }
}
