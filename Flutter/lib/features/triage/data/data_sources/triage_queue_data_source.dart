import 'package:aegis/core/network/api_client.dart';
import 'package:aegis/core/utils/number_format.dart';
import 'package:aegis/features/payment_check/data/data_sources/demo_transaction_data_source.dart';
import 'package:aegis/features/payment_check/data/models/demo_transaction_models.dart';
import 'package:aegis/features/triage/data/models/triage_models.dart';

class TriageQueueDataSource {
  TriageQueueDataSource({DemoTransactionDataSource? transactions})
      : _transactions = transactions ?? DemoTransactionDataSource(),
        _ownsTransactions = transactions == null;

  final DemoTransactionDataSource _transactions;
  final bool _ownsTransactions;
  final ApiClient _apiClient = ApiClient();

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
      queueCount: page.queueCount,
    );
  }



  Future<TodayDashboardSnapshot> getDashboard() async {
    final payload = await _transactions.getDashboard();
    final stats = payload['stats'] is Map<String, dynamic>
        ? payload['stats'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final rawEntries = payload['needs_attention'] is List<dynamic>
        ? payload['needs_attention'] as List<dynamic>
        : const <dynamic>[];

    final entries = rawEntries.map((raw) {
      final prediction = DemoPrediction.fromJson(raw as Map<String, dynamic>);
      final triageCase = _toTriageCase(prediction);
      final merchant = _stripFraudPrefix(prediction.transaction.merchant);
      final words = merchant
          .trim()
          .split(RegExp(r'\s+'))
          .where((word) => word.isNotEmpty)
          .toList();
      final initials = words.isEmpty
          ? 'TX'
          : words.take(2).map((word) => word[0].toUpperCase()).join();
      final atRisk = CostPolicy.evaluate(
        probability: prediction.calibratedHybridProbability,
        amount: prediction.transaction.amount,
      ).expectedLoss;
      return (
        atRisk: atRisk,
        entry: TodayAttentionEntry(
          triageCase: triageCase,
          initials: initials,
          displayMerchant: merchant,
          displayDescription:
              '${triageCase.category} · ${triageCase.amountLabel} · ${prediction.transaction.card}',
          atRiskLabel: formatMoney(atRisk),
          level: TriageSignalLevel.critical,
        ),
      );
    }).toList()
      ..sort((a, b) => b.atRisk.compareTo(a.atRisk));

    return TodayDashboardSnapshot(
      queueCount: payload['queue_count'] is int
          ? payload['queue_count'] as int
          : null,
      recall: await _fetchTestRecall(),
      reviewedCount:
          stats['reviewed_count'] is int ? stats['reviewed_count'] as int : null,
      otpSentCount:
          stats['otp_sent_count'] is int ? stats['otp_sent_count'] as int : null,
      attentionEntries: entries.map((item) => item.entry).toList(),
    );
  }

  /// GET /api/status -> evaluation.test.recall, or null when unavailable.
  Future<double?> _fetchTestRecall() async {
    try {
      final status = await _apiClient.getJson('/api/status');
      final evaluation = status['evaluation'];
      if (evaluation is! Map<String, dynamic>) return null;
      final test = evaluation['test'];
      if (test is! Map<String, dynamic>) return null;
      final recall = test['recall'];
      return recall is num ? recall.toDouble() : null;
    } catch (_) {
      return null;
    }
  }

  String _stripFraudPrefix(String merchant) => merchant.startsWith('fraud_')
      ? merchant.substring('fraud_'.length)
      : merchant;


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
    final hybrid =
        result.calibratedHybridProbability.clamp(0.0, 1.0).toDouble();
    final anomaly =
        result.calibratedAnomalyProbability.clamp(0.0, 1.0).toDouble();
    final supervised =
        result.calibratedSupervisedProbability.clamp(0.0, 1.0).toDouble();
    final costs = CostPolicy.evaluate(
      probability: hybrid,
      amount: transaction.amount,
    );
    final riskPercent = (hybrid * 100).round();
    final date = transaction.dateTime;
    final dateLabel =
        '${date.day.toString().padLeft(2, '0')} ${_month(date.month)} ${date.year}, '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    final shortDateLabel =
        '${date.day.toString().padLeft(2, '0')} ${_month(date.month)}, '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    final timeLabel =
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    final cardLast4 = transaction.card.length >= 4
        ? transaction.card.substring(transaction.card.length - 4)
        : transaction.card;

    return TriageCase(
      id: transaction.id,
      statusLabel: costs.recommendedLabel,
      riskScore: riskPercent.toDouble(),
      amountLabel: formatMoney(transaction.amount),
      merchant: _stripFraudPrefix(transaction.merchant),
      category: transaction.category,
      dateTimeLabel: dateLabel,
      shortDateTimeLabel: shortDateLabel,
      cardLast4: cardLast4,
      costs: costs,
      flagReasons: _flagReasons(
        summary: result.cardSummary,
        date: date,
        riskPercent: riskPercent,
      ),
      // The Why metrics and card history come from the backend's compact
      // card_summary; anything it omits stays a dash.
      whyMetrics: _whyMetrics(
        summary: result.cardSummary,
        date: date,
        timeLabel: timeLabel,
      ),
      anomalyScore: anomaly,
      fraudPatternScore: supervised,
      cardHistory: _cardHistory(
        summary: result.cardSummary,
        cardLast4: cardLast4,
      ),
      otpConfig: OtpSessionConfig(
        flaggedTitle: 'Flagged · $riskPercent in 100 risk',
        flaggedSubtitle:
            'Hybrid risk $riskPercent% · recommended ${costs.recommendedLabel}',
        otpPreviewSubtitle: 'No SMS is sent; the OTP provider is not connected',
        initialRemaining: const Duration(minutes: 5),
        totalDuration: const Duration(minutes: 5),
      ),
    );
  }


  List<FlagReason> _flagReasons({
    required CardSummary? summary,
    required DateTime date,
    required int riskPercent,
  }) {
    if (summary == null) return const [];
    final reasons = <FlagReason>[];
    final ratio = summary.amountRatio;
    if (ratio != null && ratio >= 2) {
      reasons.add(FlagReason(
        label: '${ratio.toStringAsFixed(1)}× usual amount',
        level: TriageSignalLevel.critical,
      ));
    }
    final distance = summary.distanceKm;
    if (distance != null && distance >= 50) {
      reasons.add(FlagReason(
        label: '${distance.round()} km away',
        level: TriageSignalLevel.warning,
      ));
    }
    final start = summary.usualHourStart;
    final end = summary.usualHourEnd;
    if (start != null && end != null &&
        (start <= end ? (date.hour < start || date.hour > end) : (date.hour > end && date.hour < start))) {
      final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
      final suffix = date.hour < 12 ? 'AM' : 'PM';
      reasons.add(FlagReason(
        label: '$hour $suffix, outside usual hours',
        level: TriageSignalLevel.critical,
      ));
    }
    if (reasons.isEmpty) {
      reasons.add(FlagReason(
        label: 'Model risk $riskPercent in 100',
        level: TriageSignalLevel.warning,
      ));
    }
    return reasons;
  }

  /// The four Why-tab rows, derived from the backend's card_summary.
  /// Fields the backend omits render as a dash with no track marker.
  List<WhyMetric> _whyMetrics({
    required CardSummary? summary,
    required DateTime date,
    required String timeLabel,
  }) {
    const dash = '—';

    final ratio = summary?.amountRatio;
    final low = summary?.usualAmountLow;
    final high = summary?.usualAmountHigh;
    final amountDomain = _maxOf([ratio ?? 0, high ?? 0, 1.0]);

    final startHour = summary?.usualHourStart;
    final endHour = summary?.usualHourEnd;
    final outsideHours = startHour != null &&
        endHour != null &&
        startHour <= endHour &&
        (date.hour < startHour || date.hour > endHour);

    final distance = summary?.distanceKm;
    final usualDistance = summary?.usualDistanceKm;
    final distanceDomain = _maxOf([distance ?? 0, usualDistance ?? 0, 1.0]);

    final share = summary?.categoryShare;

    return [
      WhyMetric(
        title: 'Amount vs card average',
        valueLabel: ratio != null ? '${ratio.toStringAsFixed(1)}x' : dash,
        usualLabel: low != null && high != null
            ? 'Usual for this card: ${low.toStringAsFixed(1)}x'
                '–${high.toStringAsFixed(1)}x'
            : 'Usual for this card: $dash',
        normalStart: ratio != null && low != null ? low / amountDomain : null,
        normalEnd: ratio != null && high != null ? high / amountDomain : null,
        markerPosition: ratio != null ? ratio / amountDomain : null,
        level: ratio != null && high != null && ratio > high
            ? TriageSignalLevel.critical
            : TriageSignalLevel.neutral,
      ),
      WhyMetric(
        title: 'Time of day',
        valueLabel: timeLabel,
        usualLabel: startHour != null && endHour != null
            ? 'Usual for this card: ${_hourLabel(startHour)}'
                '–${_hourLabel(endHour)}'
            : 'Usual for this card: $dash',
        normalStart: startHour != null ? startHour / 24 : null,
        normalEnd: endHour != null ? endHour / 24 : null,
        markerPosition: (date.hour * 60 + date.minute) / (24 * 60),
        level: outsideHours
            ? TriageSignalLevel.warning
            : TriageSignalLevel.neutral,
      ),
      WhyMetric(
        title: 'Distance to merchant',
        valueLabel:
            distance != null ? '${distance.toStringAsFixed(1)} km' : dash,
        usualLabel: usualDistance != null
            ? 'Usual for this card: ${usualDistance.toStringAsFixed(1)} km'
            : 'Usual for this card: $dash',
        normalStart: usualDistance != null ? 0 : null,
        normalEnd:
            usualDistance != null ? usualDistance / distanceDomain : null,
        markerPosition: distance != null ? distance / distanceDomain : null,
        level: distance != null &&
                usualDistance != null &&
                distance > usualDistance
            ? TriageSignalLevel.warning
            : TriageSignalLevel.neutral,
      ),
      WhyMetric(
        title: 'Category share',
        valueLabel: share != null ? '${(share * 100).round()}%' : dash,
        usualLabel: 'Share of earlier payments on this card',
        normalStart: share != null ? 0 : null,
        normalEnd: share != null ? 1 : null,
        markerPosition: share,
      ),
    ];
  }

  /// Card history tab: bars, average, ratio badge, stat tiles and the
  /// recent-payments list, all from card_summary. Empty -> dashes.
  CardHistorySummary _cardHistory({
    required CardSummary? summary,
    required String cardLast4,
  }) {
    const dash = '—';
    final payments = summary?.recentPayments ?? const <CardPayment>[];

    if (summary == null || payments.isEmpty) {
      return CardHistorySummary(
        cardLast4: cardLast4,
        averageLabel: dash,
        latestBadgeLabel: dash,
        bars: const [],
        axisLabels: const [],
        paymentsIn24h: dash,
        timeSinceLast: dash,
        usualDistance: dash,
        recentPayments: const [],
      );
    }

    var maxAmount = 0.0;
    for (final payment in payments) {
      if (payment.amount > maxAmount) maxAmount = payment.amount;
    }

    return CardHistorySummary(
      cardLast4: cardLast4,
      averageLabel: summary.averageAmount != null
          ? formatMoney(summary.averageAmount!)
          : dash,
      latestBadgeLabel: summary.amountRatio != null
          ? 'Latest is ${summary.amountRatio!.toStringAsFixed(1)}x'
          : dash,
      bars: [
        for (var i = 0; i < payments.length; i++)
          CardPaymentBar(
            fraction: maxAmount > 0
                ? (payments[i].amount / maxAmount).clamp(0.0, 1.0).toDouble()
                : 0,
            isLatest: i == 0,
          ),
      ],
      axisLabels: _axisLabels(payments),
      paymentsIn24h: summary.paymentsLast24h?.toString() ?? dash,
      timeSinceLast: _durationLabel(summary.hoursSinceLast),
      usualDistance: summary.usualDistanceKm != null
          ? '${summary.usualDistanceKm!.toStringAsFixed(1)} km'
          : dash,
      recentPayments: [
        for (var i = 0; i < payments.length; i++)
          RecentPayment(
            merchant: _stripFraudPrefix(payments[i].merchant),
            dateTimeCategory: _paymentMetaLabel(payments[i]),
            amountLabel: formatMoney(payments[i].amount),
            isHighlighted: i == 0,
          ),
      ],
    );
  }

  double _maxOf(List<double> values) =>
      values.reduce((a, b) => a > b ? a : b);

  String _hourLabel(double hour) =>
      '${hour.round().clamp(0, 23).toString().padLeft(2, '0')}:00';

  String _durationLabel(double? hours) {
    if (hours == null) return '—';
    if (hours >= 24) return '${(hours / 24).toStringAsFixed(1)} d';
    return '${hours.toStringAsFixed(1)} h';
  }

  String _paymentMetaLabel(CardPayment payment) {
    final date = payment.dateTime;
    if (date == null) return payment.category;
    final stamp = '${date.day.toString().padLeft(2, '0')} ${_month(date.month)}, '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
    return '$stamp · ${payment.category}';
  }

  /// Newest, middle and oldest payment dates, padded to three labels so the
  /// axis always renders left / centre / right.
  List<String> _axisLabels(List<CardPayment> payments) {
    String labelOf(CardPayment payment) {
      final date = payment.dateTime;
      if (date == null) return '';
      return '${date.day.toString().padLeft(2, '0')} ${_month(date.month)}';
    }

    final labels = <String>[];
    if (payments.length >= 3) {
      labels
        ..add(labelOf(payments[0]))
        ..add(labelOf(payments[payments.length ~/ 2]))
        ..add(labelOf(payments[payments.length - 1]));
    } else if (payments.length == 2) {
      labels
        ..add(labelOf(payments[0]))
        ..add('')
        ..add(labelOf(payments[1]));
    } else if (payments.length == 1) {
      labels
        ..add(labelOf(payments[0]))
        ..add('')
        ..add('');
    }
    while (labels.length < 3) {
      labels.add('');
    }
    return labels;
  }

  String _month(int month) => const [
        'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
        'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
      ][month - 1];

  void dispose() {
    _apiClient.close();
    if (_ownsTransactions) _transactions.dispose();
  }
}
