import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../widgets/settings_widgets.dart';
import '../../../auth/data/models/auth_user.dart';
import '../../../auth/data/services/auth_service.dart';
import '../../../model_health/presentation/screens/model_health_screen.dart';
import '../../../triage/presentation/widgets/triage_shared_widgets.dart';
import '../../data/models/settings_models.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    this.authService,
  });

  final AuthService? authService;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final AuthService _authService;
  late final AnalystProfile _profile;
  bool _isSigningOut = false;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
    _profile = _profileFor(_authService.currentUser);
  }

  AnalystProfile _profileFor(AuthUser? user) {
    final name = user?.displayName?.trim() ?? '';
    final email = user?.email?.trim() ?? '';
    final initials = name.isNotEmpty
        ? name
            .split(RegExp(r'\s+'))
            .where((part) => part.isNotEmpty)
            .take(2)
            .map((part) => part[0].toUpperCase())
            .join()
        : (email.isNotEmpty ? email[0].toUpperCase() : '—');

    return AnalystProfile(
      initials: initials,
      roleTitle: name.isNotEmpty ? name : 'Aegis analyst',
      teamSummary: email,
    );
  }

  void _openModelHealth() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ModelHealthScreen(),
      ),
    );
  }

  Future<void> _openProfileDetails() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        title: Text(
          'Profile',
          style: AppTypography.title.copyWith(fontSize: 17),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _profile.roleTitle,
              style: AppTypography.body.copyWith(color: AppColors.navy),
            ),
            if (_profile.teamSummary.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                _profile.teamSummary,
                style: AppTypography.bodySmall,
              ),
            ],
            const SizedBox(height: 10),
            Text(
              'Profile details come from the signed-in account.',
              style: AppTypography.caption.copyWith(color: AppColors.muted),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSignOut() async {
    if (_isSigningOut) return;
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        title: Text(
          'Sign out',
          style: AppTypography.title.copyWith(fontSize: 17),
        ),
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

    setState(() => _isSigningOut = true);
    try {
      await _authService.signOut();
    } on AuthServiceException catch (error) {
      if (!mounted) return;
      setState(() => _isSigningOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSigningOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sign-out could not be completed. Please try again.'),
        ),
      );
      return;
    }

    if (!mounted) return;
    setState(() => _isSigningOut = false);
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final pagePadding = AppResponsive.pagePadding(context);
    final canPop = Navigator.of(context).canPop();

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
                  SettingsProfileCard(
                    initials: _profile.initials,
                    roleTitle: _profile.roleTitle,
                    teamSummary: _profile.teamSummary,
                    scale: scale,
                    onTap: _openProfileDetails,
                  ),
                  SizedBox(height: scale * 18),
                  Text(
                    'Application',
                    style: AppTypography.title.copyWith(
                      fontSize: 15,
                      letterSpacing: -0.1,
                    ),
                  ),
                  SizedBox(height: scale * 10),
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
                              label: 'View status',
                              tone: TriageTone.neutral,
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
                      onPressed: _isSigningOut ? null : _confirmSignOut,
                      icon: const Icon(
                        Icons.logout_rounded,
                        size: 16,
                        color: AppColors.red,
                      ),
                      label: Text(_isSigningOut ? 'Signing out...' : 'Sign out'),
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
