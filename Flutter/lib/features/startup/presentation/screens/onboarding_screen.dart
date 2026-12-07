import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_brand_mark.dart';
import 'package:aegis/core/widgets/app_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onSkip,
    required this.onNext,
  });

  final VoidCallback onSkip;
  final VoidCallback onNext;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky));
  }

  @override
  void dispose() {
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final horizontalPadding = AppResponsive.pagePadding(context).horizontal;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            AppSpacing.lg,
            horizontalPadding,
            AppSpacing.md,
          ),
          child: Column(
            children: [
              SizedBox(
                height: scale * 32.927,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ColorFiltered(
                      colorFilter: const ColorFilter.matrix([
                        -1,
                        0,
                        0,
                        0,
                        275,
                        0,
                        -1,
                        0,
                        0,
                        288,
                        0,
                        0,
                        -1,
                        0,
                        316,
                        0,
                        0,
                        0,
                        1,
                        0,
                      ]),
                      child: AppBrandMark(size: scale * 32.927),
                    ),
                    TextButton(
                      onPressed: widget.onSkip,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.muted,
                        minimumSize: Size(0, scale * 32.927),
                        padding: EdgeInsets.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                        textStyle: AppTypography.label.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: const Text('Skip'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _OnboardingHeadline(),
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
                            child: _ExampleCostCard(scale: scale),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _OnboardingPageIndicator(scale: scale),
              const SizedBox(height: AppSpacing.md),
              AppPrimaryButton(label: 'Next', onPressed: widget.onNext),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingHeadline extends StatelessWidget {
  const _OnboardingHeadline();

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

class _ExampleCostCard extends StatelessWidget {
  const _ExampleCostCard({required this.scale});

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
            _CostComparisonRow(
              scale: scale,
              label: 'Allow',
              amount: '\$3,173',
              fraction: 1,
            ),
            const SizedBox(height: 11.439),
            _CostComparisonRow(
              scale: scale,
              label: 'Verify',
              amount: '\$477',
              fraction: 0.77,
            ),
            const SizedBox(height: 11.439),
            _CostComparisonRow(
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

class _CostComparisonRow extends StatelessWidget {
  const _CostComparisonRow({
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

class _OnboardingPageIndicator extends StatelessWidget {
  const _OnboardingPageIndicator({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Page 2 of 3',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PageDot(width: 6.6, color: AppColors.border, scale: scale),
            SizedBox(width: 6, height: 1),
            _PageDot(width: 24.1, color: AppColors.navy, scale: scale),
            SizedBox(width: 6, height: 1),
            _PageDot(width: 6.6, color: AppColors.border, scale: scale),
          ],
        ),
      ),
    );
  }
}

class _PageDot extends StatelessWidget {
  const _PageDot({
    required this.width,
    required this.color,
    required this.scale,
  });

  final double width;
  final Color color;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width * scale,
      height: 6.6 * scale,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    );
  }
}
