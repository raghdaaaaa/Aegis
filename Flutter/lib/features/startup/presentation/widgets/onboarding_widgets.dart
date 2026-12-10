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
                const TextSpan(text: 'Review suspicious\ntransactions\n'),
                TextSpan(
                  text: 'with clear model\nsignals.',
                  style: style.copyWith(color: AppColors.teal),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Aegis evaluates transaction records and surfaces model signals to '
            'support analyst review.',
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
            'Review the supervised and anomaly signals returned by the model, '
            'then record an analyst decision.',
            style: AppTypography.bodySmall.copyWith(height: 1.4),
          ),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: scale * 323.781),
              child: const OnboardingModelSignalsCard(),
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
          const TextSpan(text: 'Review with\nclear model\n'),
          TextSpan(
            text: 'signals.',
            style: style.copyWith(color: AppColors.teal),
          ),
        ],
      ),
    );
  }
}

class OnboardingModelSignalsCard extends StatelessWidget {
  const OnboardingModelSignalsCard({super.key});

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
            'MODEL OUTPUT',
            style: AppTypography.label.copyWith(
              color: AppColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 18),
          _ModelSignalRow(label: 'Supervised probability'),
          const SizedBox(height: 14),
          _ModelSignalRow(label: 'Anomaly probability'),
          const SizedBox(height: 18),
          Text(
            'Values appear after the API evaluates a transaction.',
            style: AppTypography.caption.copyWith(fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}

class _ModelSignalRow extends StatelessWidget {
  const _ModelSignalRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.label.copyWith(
              color: AppColors.navy,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'API output',
          style: AppTypography.caption.copyWith(
            color: AppColors.teal,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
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
