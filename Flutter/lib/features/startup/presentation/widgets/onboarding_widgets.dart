import 'package:flutter/material.dart';
import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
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

class OnboardingSignalsPage extends StatelessWidget {
  const OnboardingSignalsPage({required this.scale});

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
            'For every payment, Aegis compares the cost of three actions and '
            'picks the lowest.',
            style: AppTypography.bodySmall.copyWith(height: 1.4),
          ),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: scale * 323.781),
              child: const OnboardingCostComparisonCard(),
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
    final style = AppTypography.sectionTitle.copyWith(height: 1.375);

    return Text.rich(
      TextSpan(
        style: style,
        children: [
          const TextSpan(text: 'Don\'t ask\n"is it fraud?"\n'),
          TextSpan(
            text: 'Ask "what\'s cheapest?"',
            style: style.copyWith(color: AppColors.teal),
          ),
        ],
      ),
    );
  }
}

class OnboardingCostComparisonCard extends StatelessWidget {
  const OnboardingCostComparisonCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'EXAMPLE · \$4,152.73 AT 76% RISK',
            style: AppTypography.label.copyWith(
              color: AppColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 16),
          const _CostActionRow(
            label: 'Allow',
            price: '\$3,173',
            fraction: 0.95,
          ),
          const SizedBox(height: 12),
          const _CostActionRow(
            label: 'Verify',
            price: '\$477',
            fraction: 0.55,
          ),
          const SizedBox(height: 12),
          const _CostActionRow(
            label: 'Review',
            price: '\$8',
            fraction: 0.16,
            highlight: true,
          ),
          const SizedBox(height: 14),
          Text(
            'Review costs \$8, which is far below the expected loss, '
            'so it gets reviewed.',
            style: AppTypography.caption.copyWith(
              fontSize: 10.5,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _CostActionRow extends StatelessWidget {
  const _CostActionRow({
    required this.label,
    required this.price,
    required this.fraction,
    this.highlight = false,
  });

  final String label;
  final String price;
  final double fraction;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 48,
          child: Text(
            label,
            style: AppTypography.label.copyWith(
              color: AppColors.navy,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: fraction,
            child: Container(
              height: 8,
              decoration: BoxDecoration(
                color: highlight ? AppColors.teal : AppColors.border,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 52,
          child: Text(
            price,
            textAlign: TextAlign.right,
            style: AppTypography.label.copyWith(
              color: highlight ? AppColors.teal : AppColors.navy,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
            ),
          ),
        ),
      ],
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
