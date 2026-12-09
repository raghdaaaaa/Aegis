import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_brand_mark.dart';
import 'package:aegis/core/widgets/app_button.dart';

import '../../../auth/presentation/screens/login_screen.dart';
import '../widgets/onboarding_speed_illustration.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    this.onSkip,
    this.onNext,
  });

  final VoidCallback? onSkip;
  final VoidCallback? onNext;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const int _pageCount = 2;

  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    unawaited(
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky));
  }

  @override
  void dispose() {
    _pageController.dispose();
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    super.dispose();
  }

  void _openLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const LoginScreen(),
      ),
    );
  }

  void _handleSkip() {
    if (widget.onSkip != null) {
      widget.onSkip!();
      return;
    }
    _openLogin();
  }

  Future<void> _handleNext() async {
    if (_currentPage < _pageCount - 1) {
      await _pageController.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    if (widget.onNext != null) {
      widget.onNext!();
      return;
    }
    _openLogin();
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
                      onPressed: _handleSkip,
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
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  children: [
                    _OnboardingProtectPage(scale: scale),
                    _OnboardingCostPage(scale: scale),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _OnboardingPageIndicator(
                currentPage: _currentPage,
                pageCount: _pageCount,
                scale: scale,
              ),
              const SizedBox(height: AppSpacing.md),
              AppPrimaryButton(label: 'Next', onPressed: _handleNext),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingProtectPage extends StatelessWidget {
  const _OnboardingProtectPage({required this.scale});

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

class _OnboardingCostPage extends StatelessWidget {
  const _OnboardingCostPage({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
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
  const _OnboardingPageIndicator({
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
              _PageDot(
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
