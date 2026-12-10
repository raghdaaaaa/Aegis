import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_brand_mark.dart';
import 'package:aegis/core/widgets/app_button.dart';

import '../widgets/onboarding_widgets.dart';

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
  bool _isAdvancing = false;
  bool _isFinishing = false;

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

  void _handleSkip() {
    _finish(widget.onSkip);
  }

  Future<void> _handleNext() async {
    if (_isAdvancing || _isFinishing) return;
    if (_currentPage < _pageCount - 1) {
      setState(() => _isAdvancing = true);
      try {
        await _pageController.animateToPage(
          _currentPage + 1,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      } finally {
        if (mounted) setState(() => _isAdvancing = false);
      }
      return;
    }
    _finish(widget.onNext);
  }

  void _finish(VoidCallback? callback) {
    if (callback == null || _isFinishing) return;
    setState(() => _isFinishing = true);
    callback();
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
                      onPressed:
                          (_isAdvancing || _isFinishing) ? null : _handleSkip,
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
                    OnboardingProtectPage(scale: scale),
                    OnboardingSignalsPage(scale: scale),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              OnboardingPageIndicator(
                currentPage: _currentPage,
                pageCount: _pageCount,
                scale: scale,
              ),
              const SizedBox(height: AppSpacing.md),
              AppPrimaryButton(
                label: 'Next',
                onPressed:
                    (_isAdvancing || _isFinishing) ? null : _handleNext,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
