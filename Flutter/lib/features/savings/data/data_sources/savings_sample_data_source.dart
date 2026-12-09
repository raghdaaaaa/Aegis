import '../../../triage/data/models/triage_models.dart';
import '../models/savings_models.dart';

/// Temporary sample savings figures per reporting window.
class SavingsSampleDataSource {
  const SavingsSampleDataSource._();

  static const Map<SavingsPeriod, SavingsPeriodSnapshot> snapshots = {
    SavingsPeriod.week: SavingsPeriodSnapshot(
      period: SavingsPeriod.week,
      periodLabel: 'Week',
      savedPer100kLabel: '\$196,420',
      totalSavingsLabel: '\$43,212 total saved',
      comparisonLine: '\$200,880 without a model → \$4,460 with Aegis (-97.8%)',
      aegisCostLabel: '\$4,460',
      comparisons: [
        SavingsModelComparison(
          name: 'No model',
          costLabel: '\$200,880',
          barFraction: 1.0,
          subtitle: '0% of fraud stopped',
        ),
        SavingsModelComparison(
          name: 'Fixed threshold',
          costLabel: '\$19,140',
          barFraction: 0.16,
          subtitle: '82.9% stopped · all flags reviewed',
        ),
        SavingsModelComparison(
          name: 'Aegis (cost-aware)',
          costLabel: '\$4,460',
          barFraction: 0.045,
          subtitle: '92.4% stopped',
          isAdopted: true,
        ),
        SavingsModelComparison(
          name: 'Aegis + Isolation Forest',
          costLabel: '\$4,380',
          barFraction: 0.042,
          subtitle: '92.7% stopped · not adopted (saving under 5%)',
        ),
      ],
      costBreakdown: [
        SavingsCostBreakdownItem(
          amountLabel: '\$1,090',
          label: 'fraud missed',
          weight: 24,
          level: TriageSignalLevel.critical,
        ),
        SavingsCostBreakdownItem(
          amountLabel: '\$420',
          label: 'OTPs',
          weight: 10,
          level: TriageSignalLevel.warning,
        ),
        SavingsCostBreakdownItem(
          amountLabel: '\$2,950',
          label: 'reviews',
          weight: 66,
          level: TriageSignalLevel.neutral,
        ),
      ],
    ),
    SavingsPeriod.month: SavingsPeriodSnapshot(
      period: SavingsPeriod.month,
      periodLabel: 'Month',
      savedPer100kLabel: '\$198,310',
      totalSavingsLabel: '\$184,428 total saved',
      comparisonLine: '\$202,650 without a model → \$4,340 with Aegis (-97.9%)',
      aegisCostLabel: '\$4,340',
      comparisons: [
        SavingsModelComparison(
          name: 'No model',
          costLabel: '\$202,650',
          barFraction: 1.0,
          subtitle: '0% of fraud stopped',
        ),
        SavingsModelComparison(
          name: 'Fixed threshold',
          costLabel: '\$18,520',
          barFraction: 0.15,
          subtitle: '83.7% stopped · all flags reviewed',
        ),
        SavingsModelComparison(
          name: 'Aegis (cost-aware)',
          costLabel: '\$4,340',
          barFraction: 0.045,
          subtitle: '92.9% stopped',
          isAdopted: true,
        ),
        SavingsModelComparison(
          name: 'Aegis + Isolation Forest',
          costLabel: '\$4,255',
          barFraction: 0.042,
          subtitle: '93.1% stopped · not adopted (saving under 5%)',
        ),
      ],
      costBreakdown: [
        SavingsCostBreakdownItem(
          amountLabel: '\$1,015',
          label: 'fraud missed',
          weight: 23,
          level: TriageSignalLevel.critical,
        ),
        SavingsCostBreakdownItem(
          amountLabel: '\$415',
          label: 'OTPs',
          weight: 10,
          level: TriageSignalLevel.warning,
        ),
        SavingsCostBreakdownItem(
          amountLabel: '\$2,910',
          label: 'reviews',
          weight: 67,
          level: TriageSignalLevel.neutral,
        ),
      ],
    ),
    SavingsPeriod.halfYear: SavingsPeriodSnapshot(
      period: SavingsPeriod.halfYear,
      periodLabel: 'Jun – Dec 2020',
      savedPer100kLabel: '\$199,704',
      totalSavingsLabel: '\$1,109,795 total saved',
      comparisonLine: '\$203,938 without a model → \$4,234 with Aegis (-97.9%)',
      aegisCostLabel: '\$4,234',
      comparisons: [
        SavingsModelComparison(
          name: 'No model',
          costLabel: '\$203,938',
          barFraction: 1.0,
          subtitle: '0% of fraud stopped',
        ),
        SavingsModelComparison(
          name: 'Fixed threshold',
          costLabel: '\$18,074',
          barFraction: 0.14,
          subtitle: '84.2% stopped · all flags reviewed',
        ),
        SavingsModelComparison(
          name: 'Aegis (cost-aware)',
          costLabel: '\$4,234',
          barFraction: 0.04,
          subtitle: '93.2% stopped',
          isAdopted: true,
        ),
        SavingsModelComparison(
          name: 'Aegis + Isolation Forest',
          costLabel: '\$4,138',
          barFraction: 0.038,
          subtitle: '93.5% stopped · not adopted (saving under 5%)',
        ),
      ],
      costBreakdown: [
        SavingsCostBreakdownItem(
          amountLabel: '\$983',
          label: 'fraud missed',
          weight: 23,
          level: TriageSignalLevel.critical,
        ),
        SavingsCostBreakdownItem(
          amountLabel: '\$403',
          label: 'OTPs',
          weight: 10,
          level: TriageSignalLevel.warning,
        ),
        SavingsCostBreakdownItem(
          amountLabel: '\$2,847',
          label: 'reviews',
          weight: 67,
          level: TriageSignalLevel.neutral,
        ),
      ],
    ),
  };
}
