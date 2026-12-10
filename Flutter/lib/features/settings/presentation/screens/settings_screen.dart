import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../../auth/presentation/screens/login_screen.dart';
import '../../../model_health/presentation/screens/model_health_screen.dart';
import '../../data/view_model/settings_view_model.dart';
import '../widgets/settings_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.viewModel});

  final SettingsViewModel? viewModel;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final SettingsViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? SettingsViewModel();
  }

  @override
  void dispose() {
    if (_ownsViewModel) _viewModel.dispose();
    super.dispose();
  }

  void _openModelHealth() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ModelHealthScreen()),
    );
  }

  Future<void> _confirmSignOut() async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        title: Text('Sign out',
            style: AppTypography.title.copyWith(fontSize: 17)),
        content: Text(
          'Sign out of your Aegis account?',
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
    final wasSignedIn = _viewModel.isSignedIn;
    try {
      await _viewModel.signOut();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not sign out. Please try again.')),
      );
      return;
    }
    if (!mounted) return;
    if (wasSignedIn) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  Widget _sectionTitle(String title, {String? trailing}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTypography.title.copyWith(
                fontSize: 15,
                letterSpacing: -0.1,
              ),
            ),
          ),
          if (trailing != null)
            Text(trailing, style: AppTypography.caption.copyWith(fontSize: 11)),
        ],
      ),
    );
  }

  Widget _costRow(String title, String subtitle, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.label.copyWith(fontSize: 13)),
                const SizedBox(height: 3),
                Text(subtitle, style: AppTypography.caption),
              ],
            ),
          ),
          Container(
            width: 80,
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.white,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              value,
              style: AppTypography.label.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _notificationRow({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.navy,
                fontSize: 13,
              ),
            ),
          ),
          Switch.adaptive(
            value: value,
            activeThumbColor: AppColors.teal,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final pagePadding = AppResponsive.pagePadding(context);

    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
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
                          if (Navigator.of(context).canPop()) ...[
                            IconButton(
                              tooltip: 'Back',
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(Icons.arrow_back_rounded),
                              color: AppColors.navy,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 40,
                                minHeight: 40,
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Expanded(
                            child: Text(
                              'Settings',
                              style: AppTypography.sectionTitle.copyWith(
                                fontSize: 28,
                                height: 1.1,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: scale * 16),
                      SettingsProfileCard(
                        key: const ValueKey('settings-model-health-link'),
                        initials: profile.initials,
                        roleTitle: profile.roleTitle,
                        teamSummary: profile.teamSummary,
                        scale: scale,
                        onTap: _openModelHealth,
                      ),
                      SizedBox(height: scale * 18),
                      _sectionTitle('Decision costs', trailing: 'Admin'),
                      AppCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 2,
                        ),
                        borderRadius: AppRadii.lg,
                        child: Column(
                          children: [
                            _costRow('OTP cost', 'Per code sent',
                                _viewModel.otpCostLabel),
                            const Divider(height: 1),
                            _costRow('OTP stops',
                                'Share of fraud blocked by a code',
                                _viewModel.otpStopLabel),
                            const Divider(height: 1),
                            _costRow('Review cost', 'Analyst time per case',
                                _viewModel.reviewCostLabel),
                          ],
                        ),
                      ),
                      SizedBox(height: scale * 14),
                      AppCard(
                        color: AppColors.warm,
                        borderRadius: AppRadii.md,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 13,
                        ),
                        child: Text(
                          'Verify when expected loss is above ${_viewModel.verifyAboveLossLabel} · review above ${_viewModel.reviewAboveLossLabel}',
                          style: AppTypography.bodySmall.copyWith(fontSize: 12.5),
                        ),
                      ),
                      SizedBox(height: scale * 18),
                      _sectionTitle('Notifications'),
                      AppCard(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        borderRadius: AppRadii.lg,
                        child: Column(
                          children: [
                            _notificationRow(
                              title: 'Cases over \$1,000 at risk',
                              value: _viewModel.highValueAlerts,
                              onChanged: _viewModel.setHighValueAlerts,
                            ),
                            const Divider(
                                height: 1, indent: 14, endIndent: 14),
                            _notificationRow(
                              title: 'Expired OTPs',
                              value: _viewModel.expiredOtpAlerts,
                              onChanged: _viewModel.setExpiredOtpAlerts,
                            ),
                            const Divider(
                                height: 1, indent: 14, endIndent: 14),
                            _notificationRow(
                              title: 'Daily summary',
                              value: _viewModel.dailySummary,
                              onChanged: _viewModel.setDailySummary,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: scale * 18),
                      Center(
                        child: TextButton.icon(
                          onPressed: _confirmSignOut,
                          icon: const Icon(Icons.logout_rounded, size: 16),
                          label: const Text('Sign out'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.red,
                            textStyle: AppTypography.label.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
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
      },
    );
  }
}
