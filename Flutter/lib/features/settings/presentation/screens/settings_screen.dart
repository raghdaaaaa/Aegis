import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../../auth/presentation/screens/login_screen.dart';
import '../../../model_health/presentation/screens/model_health_screen.dart';
import '../../../triage/presentation/widgets/triage_shared_widgets.dart';
import '../../data/view_model/settings_view_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    this.viewModel,
  });

  final SettingsViewModel? viewModel;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final SettingsViewModel _viewModel;
  late final bool _ownsViewModel;

  late final TextEditingController _otpCostController;
  late final TextEditingController _otpStopsController;
  late final TextEditingController _reviewCostController;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? SettingsViewModel();
    _otpCostController = TextEditingController(text: _viewModel.otpCostText);
    _otpStopsController =
        TextEditingController(text: _viewModel.otpStopsPercentText);
    _reviewCostController =
        TextEditingController(text: _viewModel.reviewCostText);
    _viewModel.addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    _otpCostController.dispose();
    _otpStopsController.dispose();
    _reviewCostController.dispose();
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  void _onViewModelChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _openModelHealth() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ModelHealthScreen(),
      ),
    );
  }

  Future<void> _confirmSignOut() async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        title: Text(
          'Sign out',
          style: AppTypography.title.copyWith(fontSize: 17),
        ),
        content: Text(
          'End this local preview session and return to the sign-in screen?',
          style: AppTypography.bodySmall.copyWith(color: AppColors.navy),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.red),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );

    if (!mounted || shouldSignOut != true) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final pagePadding = AppResponsive.pagePadding(context);
    final canPop = Navigator.of(context).canPop();
    final profile = _viewModel.profile;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                pagePadding.left,
                scale * 16,
                pagePadding.right,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (canPop) ...[
                        TriageIconButton(
                          icon: Icons.chevron_left_rounded,
                          tooltip: 'Back',
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Text(
                          'Settings',
                          style: AppTypography.sectionTitle.copyWith(
                            fontSize: 24,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: scale * 16),
                  AppCard(
                    padding: EdgeInsets.zero,
                    borderRadius: AppRadii.lg,
                    boxShadow: subtleCardShadow(),
                    child: InkWell(
                      onTap: _openModelHealth,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      child: Padding(
                        padding: EdgeInsets.all(scale * 14),
                        child: Row(
                          children: [
                            Container(
                              width: scale * 40,
                              height: scale * 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.navy,
                                borderRadius: BorderRadius.circular(scale * 11),
                              ),
                              child: Text(
                                profile.initials,
                                style: AppTypography.label.copyWith(
                                  color: AppColors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0,
                                ),
                              ),
                            ),
                            SizedBox(width: scale * 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    profile.roleTitle,
                                    style: AppTypography.title.copyWith(
                                      fontSize: 15,
                                      letterSpacing: -0.1,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    profile.teamSummary,
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 10.5,
                                      letterSpacing: 0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: AppColors.muted,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: scale * 18),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Decision costs',
                          style: AppTypography.title.copyWith(
                            fontSize: 15,
                            letterSpacing: -0.1,
                          ),
                        ),
                      ),
                      Text(
                        'Admin',
                        style: AppTypography.caption.copyWith(
                          fontSize: 10.5,
                          letterSpacing: 0,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: scale * 10),
                  AppCard(
                    padding: EdgeInsets.symmetric(
                      horizontal: scale * 16,
                      vertical: scale * 4,
                    ),
                    borderRadius: AppRadii.lg,
                    boxShadow: subtleCardShadow(),
                    child: Column(
                      children: [
                        _CostInputRow(
                          fieldKey: const ValueKey('settings-otp-cost-field'),
                          title: 'OTP cost',
                          subtitle: 'Per code sent',
                          controller: _otpCostController,
                          onChanged: _viewModel.setOtpCostText,
                          scale: scale,
                        ),
                        const Divider(height: 1, color: AppColors.border),
                        _CostInputRow(
                          fieldKey: const ValueKey('settings-otp-stops-field'),
                          title: 'OTP stops',
                          subtitle: 'Share of fraud blocked by a code',
                          controller: _otpStopsController,
                          onChanged: _viewModel.setOtpStopsPercentText,
                          scale: scale,
                        ),
                        const Divider(height: 1, color: AppColors.border),
                        _CostInputRow(
                          fieldKey:
                              const ValueKey('settings-review-cost-field'),
                          title: 'Review cost',
                          subtitle: 'Analyst time per case',
                          controller: _reviewCostController,
                          onChanged: _viewModel.setReviewCostText,
                          scale: scale,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: scale * 10),
                  AppCard(
                    color: AppColors.warm,
                    borderRadius: AppRadii.md,
                    padding: EdgeInsets.all(scale * 13),
                    child: Text.rich(
                      TextSpan(
                        style: AppTypography.caption.copyWith(
                          color: AppColors.navy,
                          fontSize: 11,
                          height: 1.35,
                          letterSpacing: 0,
                        ),
                        children: [
                          const TextSpan(
                            text: 'Verify when expected loss is above ',
                          ),
                          TextSpan(
                            text: _viewModel.verifyThresholdLabel,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const TextSpan(text: ' · review above '),
                          TextSpan(
                            text: _viewModel.reviewThresholdLabel,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: scale * 18),
                  Text(
                    'Notifications',
                    style: AppTypography.title.copyWith(
                      fontSize: 15,
                      letterSpacing: -0.1,
                    ),
                  ),
                  SizedBox(height: scale * 10),
                  AppCard(
                    padding: EdgeInsets.symmetric(
                      horizontal: scale * 16,
                      vertical: scale * 4,
                    ),
                    borderRadius: AppRadii.lg,
                    boxShadow: subtleCardShadow(),
                    child: Column(
                      children: [
                        _NotificationSwitchRow(
                          switchKey:
                              const ValueKey('settings-high-risk-switch'),
                          label: 'Cases over \$1,000 at risk',
                          value: _viewModel.notifyHighRiskCases,
                          onChanged: _viewModel.toggleHighRiskCases,
                          scale: scale,
                        ),
                        const Divider(height: 1, color: AppColors.border),
                        _NotificationSwitchRow(
                          switchKey:
                              const ValueKey('settings-expired-otp-switch'),
                          label: 'Expired OTPs',
                          value: _viewModel.notifyExpiredOtps,
                          onChanged: _viewModel.toggleExpiredOtps,
                          scale: scale,
                        ),
                        const Divider(height: 1, color: AppColors.border),
                        _NotificationSwitchRow(
                          switchKey:
                              const ValueKey('settings-daily-summary-switch'),
                          label: 'Daily summary',
                          value: _viewModel.notifyDailySummary,
                          onChanged: _viewModel.toggleDailySummary,
                          scale: scale,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: scale * 12),
                  AppCard(
                    padding: EdgeInsets.zero,
                    borderRadius: AppRadii.md,
                    boxShadow: subtleCardShadow(),
                    child: InkWell(
                      key: const ValueKey('settings-model-health-link'),
                      onTap: _openModelHealth,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: scale * 16,
                          vertical: scale * 13,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Model health',
                                style: AppTypography.label.copyWith(
                                  color: AppColors.navy,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0,
                                ),
                              ),
                            ),
                            const TriageStatusPill(
                              label: 'Not connected',
                              tone: TriageTone.amber,
                              horizontalPadding: 9,
                              verticalPadding: 3,
                              fontSize: 10,
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: AppColors.muted,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: scale * 14),
                  Center(
                    child: TextButton.icon(
                      onPressed: _confirmSignOut,
                      icon: const Icon(
                        Icons.logout_rounded,
                        size: 16,
                        color: AppColors.red,
                      ),
                      label: const Text('Sign out'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.red,
                        textStyle: AppTypography.label.copyWith(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CostInputRow extends StatelessWidget {
  const _CostInputRow({
    required this.fieldKey,
    required this.title,
    required this.subtitle,
    required this.controller,
    required this.onChanged,
    required this.scale,
  });

  final Key fieldKey;
  final String title;
  final String subtitle;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: scale * 11),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.label.copyWith(
                    color: AppColors.navy,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.caption.copyWith(
                    fontSize: 10,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: scale * 78,
            height: scale * 36,
            child: TextField(
              key: fieldKey,
              controller: controller,
              onChanged: onChanged,
              textAlign: TextAlign.center,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: AppTypography.label.copyWith(
                color: AppColors.navy,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0,
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: AppColors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.navy),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationSwitchRow extends StatelessWidget {
  const _NotificationSwitchRow({
    required this.switchKey,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.scale,
  });

  final Key switchKey;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: scale * 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTypography.label.copyWith(
                  color: AppColors.navy,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Semantics(
              label: label,
              toggled: value,
              child: GestureDetector(
                key: switchKey,
                onTap: () => onChanged(!value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 38,
                  height: 21,
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    color: value ? AppColors.teal : AppColors.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 150),
                    alignment:
                        value ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
