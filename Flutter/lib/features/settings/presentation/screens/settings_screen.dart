import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../widgets/settings_widgets.dart';
import '../../../model_health/data/data_sources/backend_status_data_source.dart';
import '../../../model_health/presentation/screens/model_health_screen.dart';
import '../../../auth/data/services/auth_service.dart';
import '../../../triage/presentation/widgets/triage_shared_widgets.dart';
import '../../data/models/settings_models.dart';
import '../../data/view_model/settings_view_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    this.viewModel,
    this.authService,
    this.backendStatusDataSource,
  });

  final SettingsViewModel? viewModel;
  final AuthService? authService;
  final BackendStatusDataSource? backendStatusDataSource;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final SettingsViewModel _viewModel;
  late final bool _ownsViewModel;
  late final AuthService _authService;

  late final TextEditingController _otpCostController;
  late final TextEditingController _otpStopsController;
  late final TextEditingController _reviewCostController;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _authService = widget.authService ?? AuthService();
    _viewModel = widget.viewModel ??
        SettingsViewModel(defaults: _currentUserDefaults());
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

  SettingsDefaults _currentUserDefaults() {
    final user = Firebase.apps.isEmpty ? null : FirebaseAuth.instance.currentUser;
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

    return SettingsDefaults(
      profile: AnalystProfile(
        initials: initials,
        roleTitle: name.isNotEmpty ? name : 'Aegis analyst',
        teamSummary: email,
      ),
      otpCostText: '',
      otpStopsPercentText: '',
      reviewCostText: '',
      notifyHighRiskCases: false,
      notifyExpiredOtps: false,
      notifyDailySummary: false,
    );
  }

  void _onViewModelChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _openModelHealth() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ModelHealthScreen(dataSource: widget.backendStatusDataSource),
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
    try {
      await _authService.signOut();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not sign out: $error')),
      );
    }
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
                  SettingsProfileCard(
                    initials: profile.initials,
                    roleTitle: profile.roleTitle,
                    teamSummary: profile.teamSummary,
                    scale: scale,
                    onTap: _openModelHealth,
                  ),
                  SizedBox(height: scale * 18),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Decision costs · local only',
                          style: AppTypography.title.copyWith(
                            fontSize: 15,
                            letterSpacing: -0.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: scale * 10),
                  SettingsDecisionCostFields(
                    scale: scale,
                    otpCostController: _otpCostController,
                    otpStopsController: _otpStopsController,
                    reviewCostController: _reviewCostController,
                    onOtpCostChanged: _viewModel.setOtpCostText,
                    onOtpStopsChanged: _viewModel.setOtpStopsPercentText,
                    onReviewCostChanged: _viewModel.setReviewCostText,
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
                    'Notifications · local only',
                    style: AppTypography.title.copyWith(
                      fontSize: 15,
                      letterSpacing: -0.1,
                    ),
                  ),
                  SizedBox(height: scale * 10),
                  SettingsNotificationFields(
                    scale: scale,
                    notifyHighRiskCases: _viewModel.notifyHighRiskCases,
                    notifyExpiredOtps: _viewModel.notifyExpiredOtps,
                    notifyDailySummary: _viewModel.notifyDailySummary,
                    onHighRiskChanged: _viewModel.toggleHighRiskCases,
                    onExpiredOtpsChanged: _viewModel.toggleExpiredOtps,
                    onDailySummaryChanged: _viewModel.toggleDailySummary,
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
                              label: 'View status',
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
