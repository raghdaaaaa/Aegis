import 'package:aegis/core/errors/app_exceptions.dart';
import 'package:aegis/features/payment_check/data/data_sources/demo_transaction_data_source.dart';
import 'package:aegis/features/payment_check/data/models/demo_transaction_models.dart';
import 'package:aegis/features/triage/data/models/triage_models.dart';

class TriageQueueDataSource {
  TriageQueueDataSource({DemoTransactionDataSource? transactions})
      : _transactions = transactions ?? DemoTransactionDataSource(),
        _ownsTransactions = transactions == null;

  final DemoTransactionDataSource _transactions;
  final bool _ownsTransactions;

  Future<List<TriageCase>> getFlaggedCases({int limit = 30}) async {
    final page = await getFlaggedCasePage(limit: limit);
    return page.cases;
  }

  Future<TriageQueuePage> getFlaggedCasePage({
    int limit = 30,
    int scanOffset = 0,
  }) async {
    final page = await _transactions.getFlaggedTransactionPage(
      limit: limit,
      scanOffset: scanOffset,
    );
    return TriageQueuePage(
      cases: page.items.map(_toTriageCase).toList(),
      scanOffset: page.scanOffset,
      hasMore: page.hasMore,
    );
  }



  Future<TodayDashboardSnapshot> getDashboard() async {
    try {
      final payload = await _transactions.getDashboard();
      final stats = payload['stats'] as Map<String, dynamic>;
      final rawEntries = payload['needs_attention'] as List<dynamic>;
      final entries = rawEntries.map((raw) {
        final prediction = DemoPrediction.fromJson(raw as Map<String, dynamic>);
        final triageCase = _toTriageCase(prediction);
        final words = triageCase.merchant
            .trim()
            .split(RegExp(r'\s+'))
            .where((word) => word.isNotEmpty)
            .toList();
        final initials = words.isEmpty
            ? 'TX'
            : words.take(2).map((word) => word[0].toUpperCase()).join();
        return TodayAttentionEntry(
          triageCase: triageCase,
          initials: initials,
          displayMerchant: triageCase.merchant,
          displayDescription:
              '${triageCase.amountLabel} · ${triageCase.category}',
          displayStatus: 'Review',
          level: TriageSignalLevel.critical,
        );
      }).toList();

      return TodayDashboardSnapshot(
        queueCount: payload['queue_count'] as int,
        confirmedFraudValue:
            (stats['confirmed_fraud_value'] as num).toDouble(),
        reviewedCount: stats['reviewed_count'] as int,
        otpSentCount: stats['otp_sent_count'] as int,
        attentionEntries: entries,
      );
    } on AppException {
      rethrow;
    } catch (_) {
      throw const ResponseFormatException(
        'The Aegis API returned an unexpected dashboard response.',
      );
    }
  }


  Future<void> deleteDecision(String transactionId) {
    return _transactions.deleteDecision(transactionId);
  }

  Future<void> recordDecision(
    String transactionId,
    TriageDecision decision,
  ) async {
    final value = switch (decision) {
      TriageDecision.fraud => 'fraud',
      TriageDecision.legit => 'legit',
      TriageDecision.otpSent => 'otp_sent',
      TriageDecision.escalated => 'escalated',
    };
    await _transactions.recordDecision(
      transactionId: transactionId,
      decision: value,
    );
  }

  TriageCase _toTriageCase(DemoPrediction result) {
    final transaction = result.transaction;
    final score = result.rawProbability.clamp(0.0, 1.0).toDouble();
    final anomaly = result.calibratedAnomalyProbability.clamp(0.0, 1.0).toDouble();
    final supervised = result.calibratedSupervisedProbability.clamp(0.0, 1.0).toDouble();
    final date = transaction.dateTime;
    final dateLabel =
        '${date.day.toString().padLeft(2, '0')} ${_month(date.month)} ${date.year}, '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    final shortDateLabel =
        '${date.day.toString().padLeft(2, '0')} ${_month(date.month)}, '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    final cardLast4 = transaction.card.length >= 4
        ? transaction.card.substring(transaction.card.length - 4)
        : transaction.card;

    return TriageCase(
      id: transaction.id,
      statusLabel: 'Review',
      riskScore: score * 100,
      amountLabel: '\$ ${transaction.amount.toStringAsFixed(2)}',
      merchant: transaction.merchant,
      category: transaction.category,
      dateTimeLabel: dateLabel,
      shortDateTimeLabel: shortDateLabel,
      cardLast4: cardLast4,
      flagReasons: [
        FlagReason(
          label: 'Flagged by ${result.selectedSystem} model',
          level: TriageSignalLevel.critical,
        ),
        FlagReason(
          label: 'Anomaly score ${anomaly.toStringAsFixed(2)}',
          level: TriageSignalLevel.warning,
        ),
      ],
      whyMetrics: [
        WhyMetric(
          title: 'Supervised model probability',
          valueLabel: '${(score * 100).toStringAsFixed(1)}%',
          usualLabel: 'Raw supervised output · 0–100%',
          normalStart: 0,
          normalEnd: 1,
          markerPosition: score,
          level: TriageSignalLevel.critical,
        ),
      ],
      anomalyScore: anomaly,
      fraudPatternScore: supervised,
      cardHistory: CardHistorySummary(
        cardLast4: cardLast4,
        averageLabel: 'Not returned by the API',
        latestBadgeLabel: 'Current transaction',
        bars: const [],
        axisLabels: const [],
        paymentsIn24h: '—',
        timeSinceLast: '—',
        usualDistance: '—',
        recentPayments: const [],
      ),
      otpConfig: OtpSessionConfig(
        flaggedTitle: 'Flagged · ${(score * 100).round()} in 100 risk',
        flaggedSubtitle:
            'Supervised model probability ${(score * 100).toStringAsFixed(1)}%',
        otpPreviewSubtitle: 'No SMS is sent; OTP provider is not connected',
        initialRemaining: const Duration(minutes: 5),
        totalDuration: const Duration(minutes: 5),
      ),
    );
  }

  String _month(int month) => const [
        'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
        'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
      ][month - 1];

  void dispose() {
    if (_ownsTransactions) _transactions.dispose();
  }
}
