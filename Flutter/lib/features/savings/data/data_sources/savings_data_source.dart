import 'package:http/http.dart' as http;

import 'package:aegis/core/errors/app_exceptions.dart';
import 'package:aegis/core/network/api_config.dart';
import 'package:aegis/core/network/api_response.dart';
import 'package:aegis/features/auth/data/services/auth_http_client_factory.dart';

import '../models/savings_models.dart';
import '../../../triage/data/models/triage_models.dart';

class SavingsDataSource {
  SavingsDataSource({http.Client? client})
      : _client = client ?? createAuthorizedClient();

  final http.Client _client;

  Future<SavingsPeriodSnapshot> getSnapshot(SavingsPeriod period) async {
    final periodName = switch (period) {
      SavingsPeriod.week => 'week',
      SavingsPeriod.month => 'month',
      SavingsPeriod.halfYear => 'half_year',
    };
    final response = await sendHttpRequest(
      () => _client.get(
        Uri.parse('${ApiConfig.baseUrl}/api/analytics').replace(
          queryParameters: {'period': periodName},
        ),
      ),
      timeout: const Duration(seconds: 12),
    );
    ensureSuccessfulResponse(response);
    final json = decodeJsonObject(response);
    try {
      return _parseSnapshot(period, json);
    } catch (_) {
      throw const ResponseFormatException(
        'The Aegis API returned an unexpected analytics response.',
      );
    }
  }

  SavingsPeriodSnapshot _parseSnapshot(
    SavingsPeriod period,
    Map<String, dynamic> json,
  ) {
    final reviewed = json['reviewed_count'] as int;
    final fraud = json['fraud_confirmed_count'] as int;
    final legit = json['legit_count'] as int;
    final otp = json['otp_sent_count'] as int;
    final escalated = json['escalated_count'] as int;
    final fraudValue = (json['confirmed_fraud_value'] as num).toDouble();
    final maximum = [fraud, legit, otp, escalated, 1].reduce(
      (a, b) => a > b ? a : b,
    );

    String countLabel(int value) => value.toString();
    String moneyLabel(double value) => '\$ ${value.toStringAsFixed(2)}';

    return SavingsPeriodSnapshot(
      period: period,
      periodLabel: switch (period) {
        SavingsPeriod.week => 'Last 7 days',
        SavingsPeriod.month => 'Last 30 days',
        SavingsPeriod.halfYear => 'Last 6 months',
      },
      savedPer100kLabel: moneyLabel(fraudValue),
      totalSavingsLabel: moneyLabel(fraudValue),
      comparisonLine:
          '$reviewed analyst decisions · $fraud confirmed fraud cases',
      aegisCostLabel: 'review outcomes',
      comparisons: [
        SavingsModelComparison(
          name: 'Confirmed fraud',
          costLabel: countLabel(fraud),
          barFraction: fraud / maximum,
          subtitle: 'Transactions marked as fraud by the analyst',
          isAdopted: true,
        ),
        SavingsModelComparison(
          name: 'Legitimate',
          costLabel: countLabel(legit),
          barFraction: legit / maximum,
          subtitle: 'Transactions confirmed as legitimate',
        ),
        SavingsModelComparison(
          name: 'OTP preview',
          costLabel: countLabel(otp),
          barFraction: otp / maximum,
          subtitle: 'Local OTP preview flow was opened',
        ),
        SavingsModelComparison(
          name: 'Escalated',
          costLabel: countLabel(escalated),
          barFraction: escalated / maximum,
          subtitle: 'Cases escalated for further review',
        ),
      ],
      costBreakdown: reviewed == 0 ? [] : [
        SavingsCostBreakdownItem(
          amountLabel: countLabel(fraud),
          label: 'Fraud',
          weight: fraud == 0 ? 1 : fraud,
          level: TriageSignalLevel.critical,
        ),
        SavingsCostBreakdownItem(
          amountLabel: countLabel(legit),
          label: 'Legitimate',
          weight: legit == 0 ? 1 : legit,
          level: TriageSignalLevel.positive,
        ),
        SavingsCostBreakdownItem(
          amountLabel: countLabel(otp),
          label: 'OTP preview',
          weight: otp == 0 ? 1 : otp,
          level: TriageSignalLevel.warning,
        ),
        SavingsCostBreakdownItem(
          amountLabel: countLabel(escalated),
          label: 'Escalated',
          weight: escalated == 0 ? 1 : escalated,
          level: TriageSignalLevel.neutral,
        ),
      ],
    );
  }

  void dispose() => _client.close();
}
