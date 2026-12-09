import '../../../triage/data/data_sources/triage_sample_data_source.dart';
import '../../../triage/data/models/triage_models.dart';
import '../models/check_payment_models.dart';

/// Sample defaults, categories, and UI preview decision for Check a Payment.
class CheckPaymentSampleDataSource {
  const CheckPaymentSampleDataSource._();

  static const initialDraft = CheckPaymentDraft(
    amountText: '\$5,920.50',
    merchant: 'Kozey-Boehm',
    category: 'Shopping online',
    cardDisplay: '•••7714',
    whenText: '26 Dec 2020, 03:02',
    locationText: '41.68, -73.12',
    distanceLabel: '118 km',
  );

  static const List<String> categories = [
    'Shopping online',
    'Misc online',
    'Misc POS',
    'Grocery',
    'Entertainment',
    'Gas & transport',
    'Home',
    'Food & dining',
  ];

  static const List<ActionCostOption> sampleDecisionCosts = [
    ActionCostOption(
      label: 'Allow',
      amountLabel: '\$2,378.41',
      fraction: 1.0,
      description: 'Expected fraud loss if allowed without review.',
    ),
    ActionCostOption(
      label: 'Verify',
      amountLabel: '\$357.76',
      fraction: 0.56,
      description: 'Residual loss after SMS verification.',
    ),
    ActionCostOption(
      label: 'Review',
      amountLabel: '\$8.00',
      fraction: 0.22,
      description: 'Manual analyst review cost — lowest expected cost.',
      isRecommended: true,
    ),
  ];

  static PaymentDecisionPreview buildSampleDecision([CheckPaymentDraft? draft]) {
    final seed = draft ?? initialDraft;
    final baseCase = TriageSampleDataSource.kozeyBoehmCase;
    final normalizedAmount = seed.amountText.trim().startsWith('\$')
        ? seed.amountText.trim()
        : '\$${seed.amountText.trim()}';
    final cardDigits = seed.cardDisplay.replaceAll('•', '').trim();

    final previewCase = TriageCase(
      id: baseCase.id,
      statusLabel: baseCase.statusLabel,
      riskScore: baseCase.riskScore,
      amountLabel:
          normalizedAmount.length > 1 ? normalizedAmount : baseCase.amountLabel,
      merchant: seed.merchant.trim().isNotEmpty
          ? seed.merchant.trim()
          : baseCase.merchant,
      category: seed.category.trim().isNotEmpty
          ? seed.category.trim()
          : baseCase.category,
      dateTimeLabel: seed.whenText.trim().isNotEmpty
          ? seed.whenText.trim()
          : baseCase.dateTimeLabel,
      shortDateTimeLabel: baseCase.shortDateTimeLabel,
      cardLast4: cardDigits.isNotEmpty ? cardDigits : baseCase.cardLast4,
      actionCosts: sampleDecisionCosts,
      flagReasons: baseCase.flagReasons,
      whyMetrics: baseCase.whyMetrics,
      anomalyScore: 0.95,
      fraudPatternScore: 0.40,
      cardHistory: baseCase.cardHistory,
      otpConfig: baseCase.otpConfig,
    );

    return PaymentDecisionPreview(
      triageCase: previewCase,
      recommendedTitle: 'Send to review',
      reviewCostHighlight: '\$8',
      expectedLossHighlight: '\$2,378',
      knownPatternScore: '0.40',
      unusualCardScore: '0.95',
      mainReason:
          "21× this card's usual amount, ${seed.distanceLabel} from home, at 3 AM.",
      riskPillLabel: '40 in 100',
    );
  }
}
