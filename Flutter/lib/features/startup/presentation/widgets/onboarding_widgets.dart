import 'package:flutter/material.dart';
import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_brand_mark.dart';
import 'package:aegis/core/widgets/app_button.dart';
import '../widgets/onboarding_speed_illustration.dart';

class OnboardingProtectPage extends StatelessWidget {
  const OnboardingProtectPage({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.sectionTitle.copyWith(height: 1.375);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              style: style,
              children: [
                const TextSpan(text: 'Protect every\ntransaction\n'),
                TextSpan(
                  text: 'without slowing\ngood customers.',
                  style: style.copyWith(color: AppColors.teal),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Aegis scores payments in real time so genuine buyers breeze '
            'through checkout.',
            style: AppTypography.bodySmall.copyWith(height: 1.4),
          ),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: scale * 323.781),
              child: OnboardingSpeedIllustrationCard(scale: scale),
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingCostPage extends StatelessWidget {
  const OnboardingCostPage({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const OnboardingHeadline(),
          const SizedBox(height: AppSpacing.md),
          Text(
            'For every payment, Aegis compares the cost of '
            'three actions and picks the lowest.',
            style: AppTypography.bodySmall.copyWith(height: 1.4),
          ),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: scale * 323.781,
              ),
              child: SizedBox(
                width: double.infinity,
                child: ExampleCostCard(scale: scale),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingHeadline extends StatelessWidget {
  const OnboardingHeadline();

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.sectionTitle.copyWith(
      height: 1.375,
    );

    return Text.rich(
      TextSpan(
        style: style,
        children: [
          const TextSpan(text: 'Don\'t ask\n"is it fraud?"\n'),
          TextSpan(
            text: 'Ask "what\'s\ncheapest?"',
            style: style.copyWith(color: AppColors.teal),
          ),
        ],
      ),
    );
  }
}

class ExampleCostCard extends StatelessWidget {
  const ExampleCostCard({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: scale * 172.317),
      child: Container(
        padding: EdgeInsets.fromLTRB(
          scale * 18.11,
          16.82,
          scale * 18.11,
          14.45,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'EXAMPLE · \$4,152.73 AT 76% RISK',
              style: AppTypography.label.copyWith(
                fontSize: 10,
                height: 1.4,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 11.84),
            CostComparisonRow(
              scale: scale,
              label: 'Allow',
              amount: '\$3,173',
              fraction: 1,
            ),
            const SizedBox(height: 11.439),
            CostComparisonRow(
              scale: scale,
              label: 'Verify',
              amount: '\$477',
              fraction: 0.77,
            ),
            const SizedBox(height: 11.439),
            CostComparisonRow(
              scale: scale,
              label: 'Review',
              amount: '\$8',
              fraction: 0.268,
              emphasized: true,
            ),
            const SizedBox(height: 11.41),
            Text(
              'Review costs \$8, which is far below the expected loss, '
              'so it gets reviewed.',
              style: AppTypography.caption.copyWith(fontSize: 10, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

class CostComparisonRow extends StatelessWidget {
  const CostComparisonRow({
    required this.scale,
    required this.label,
    required this.amount,
    required this.fraction,
    this.emphasized = false,
  });

  final double scale;
  final String label;
  final String amount;
  final double fraction;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final foregroundColor = emphasized ? AppColors.teal : AppColors.navy;

    return SizedBox(
      height: 16,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final labelWidth = scale * 79.024;
          final amountWidth = scale * 43.903;
          final trailingGap = scale * 39.707;
          final maximumTrackWidth = scale * 122.927;
          final trackWidth =
              (constraints.maxWidth - labelWidth - amountWidth - trailingGap)
                  .clamp(0.0, maximumTrackWidth)
                  .toDouble();
          final actualTrailingGap =
              constraints.maxWidth - labelWidth - amountWidth - trackWidth;

          return Row(
            children: [
              SizedBox(
                width: labelWidth,
                child: Text(
                  label,
                  style: AppTypography.label.copyWith(
                    color: foregroundColor,
                    fontSize: 12.622,
                  ),
                ),
              ),
              SizedBox(
                width: trackWidth,
                height: 13.171,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: ColoredBox(
                    color: AppColors.warm,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: fraction,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: emphasized
                                ? AppColors.teal
                                : AppColors.muted.withAlpha(76),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: actualTrailingGap),
              SizedBox(
                width: amountWidth,
                child: Text(
                  amount,
                  maxLines: 1,
                  textAlign: TextAlign.right,
                  style: AppTypography.label.copyWith(
                    color: foregroundColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class OnboardingPageIndicator extends StatelessWidget {
  const OnboardingPageIndicator({
    required this.currentPage,
    required this.pageCount,
    required this.scale,
  });

  final int currentPage;
  final int pageCount;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Page ${currentPage + 1} of $pageCount',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var index = 0; index < pageCount; index++) ...[
              PageDot(
                width: index == currentPage ? 24.1 : 6.6,
                color:
                    index == currentPage ? AppColors.navy : AppColors.border,
                scale: scale,
              ),
              if (index < pageCount - 1) const SizedBox(width: 6, height: 1),
            ],
          ],
        ),
      ),
    );
  }
}

class PageDot extends StatelessWidget {
  const PageDot({
    required this.width,
    required this.color,
    required this.scale,
  });

  final double width;
  final Color color;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: width * scale,
      height: 6.6 * scale,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }
}
