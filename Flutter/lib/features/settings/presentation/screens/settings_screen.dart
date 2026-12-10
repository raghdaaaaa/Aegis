import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../../auth/presentation/screens/login_screen.dart';
import '../../../model_health/presentation/screens/model_health_screen.dart';
import '../../data/models/settings_models.dart';
import '../widgets/settings_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final AnalystProfile _profile;
  bool _highValueAlerts = true;
  bool _expiredOtpAlerts = true;
  bool _dailySummary = false;

  @override
  void initState() {
    super.initState();
    _profile = _currentUserProfile();
  }

  AnalystProfile _currentUserProfile() {
    final user = Firebase.apps.isEmpty ? null : FirebaseAuth.instance.currentUser;
    final name = user?.displayName?.trim() ?? '';
    final email = user?.email?.trim() ?? '';
    final initials = name.isNotEmpty
        ? name
            .split(RegExp(r'\\s+'))
            .where((part) => part.isNotEmpty)
            .take(2)
            .map((part) => part[0].toUpperCase())
            .join()
        : (email.isNotEmpty ? email[0].toUpperCase() : 'FA');

    return AnalystProfile(
      initials: initials,
      roleTitle: name.isNotEmpty ? name : 'Fraud Analyst',
      teamSummary: email.isNotEmpty ? email : 'Review team · 41 cases today',
    );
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
        title: Text('Sign out', style: AppTypography.title.copyWith(fontSize: 17)),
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
    if (Firebase.apps.isNotEmpty) {
      await FirebaseAuth.instance.signOut();
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );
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
            Text(
              trailing,
              style: AppTypography.caption.copyWith(fontSize: 11),
            ),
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
            child: Text(title, style: AppTypography.bodySmall.copyWith(
              color: AppColors.navy,
              fontSize: 13,
            )),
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
                    initials: _profile.initials,
                    roleTitle: _profile.roleTitle,
                    teamSummary: _profile.teamSummary,
                    scale: scale,
                    onTap: _openModelHealth,
                  ),
                  SizedBox(height: scale * 18),
                  _sectionTitle('Decision costs', trailing: 'Admin'),
                  AppCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    borderRadius: AppRadii.lg,
                    child: Column(
                      children: [
                        _costRow('OTP cost', 'Per code sent', '\$1.00'),
                        const Divider(height: 1),
                        _costRow('OTP stops', 'Share of fraud blocked by a code', '85%'),
                        const Divider(height: 1),
                        _costRow('Review cost', 'Analyst time per case', '\$8.00'),
                      ],
                    ),
                  ),
                  SizedBox(height: scale * 14),
                  AppCard(
                    color: AppColors.warm,
                    borderRadius: AppRadii.md,
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
                    child: Text.rich(
                      TextSpan(
                        style: AppTypography.bodySmall.copyWith(fontSize: 12.5),
                        children: const [
                          TextSpan(text: 'Verify when expected loss is above '),
                          TextSpan(text: '\$1.18', style: TextStyle(fontWeight: FontWeight.w800)),
                          TextSpan(text: ' · review above '),
                          TextSpan(text: '\$46.67', style: TextStyle(fontWeight: FontWeight.w800)),
                        ],
                      ),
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
                          value: _highValueAlerts,
                          onChanged: (value) => setState(() => _highValueAlerts = value),
                        ),
                        const Divider(height: 1, indent: 14, endIndent: 14),
                        _notificationRow(
                          title: 'Expired OTPs',
                          value: _expiredOtpAlerts,
                          onChanged: (value) => setState(() => _expiredOtpAlerts = value),
                        ),
                        const Divider(height: 1, indent: 14, endIndent: 14),
                        _notificationRow(
                          title: 'Daily summary',
                          value: _dailySummary,
                          onChanged: (value) => setState(() => _dailySummary = value),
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
  }
}
