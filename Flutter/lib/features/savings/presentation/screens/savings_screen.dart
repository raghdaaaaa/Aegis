import 'package:flutter/material.dart';
import '../widgets/savings_widgets.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_bottom_nav.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../../activity/presentation/screens/activity_screen.dart';
import '../../../triage/presentation/screens/today_screen.dart';
import '../../../triage/presentation/screens/triage_screen.dart';
import '../../data/view_model/savings_view_model.dart';

class SavingsScreen extends StatefulWidget {
  const SavingsScreen({
    super.key,
    this.viewModel,
  });

  final SavingsViewModel? viewModel;

  @override
  State<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends State<SavingsScreen> {
  late final SavingsViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? SavingsViewModel();
    _viewModel.addListener(_onViewModelChanged);
    _viewModel.load();
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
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

  void _openToday() {
    TodayScreen.open(context);
  }

  void _openTriage() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const TriageScreen(),
      ),
    );
  }

  void _openActivity() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const ActivityScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final pagePadding = AppResponsive.pagePadding(context);
    final snapshot = _viewModel.currentSnapshot;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      pagePadding.left,
                      scale * 16,
                      pagePadding.right,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Savings',
                          style: AppTypography.sectionTitle.copyWith(
                            fontSize: 24,
                            height: 1.1,
                          ),
                        ),
                        SizedBox(height: scale * 14),
                        PeriodSegmentedControl(
                          selected: _viewModel.selectedPeriod,
                          onChanged: (period) {
                            _viewModel.selectPeriod(period);
                          },
                        ),
                        SizedBox(height: scale * 14),
                        // Show "Test period · from model evaluation" caption only for test period mode
                        if (_viewModel.isTestPeriodMode) ...[
                          Padding(
                            padding: EdgeInsets.only(bottom: scale * 4),
                            child: Text(
                              'Test period · from model evaluation',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.muted,
                                fontSize: 10,
                                letterSpacing: 0,
                              ),
                            ),
                          ),
                        ],
                        if (_viewModel.isLoading && snapshot == null)
                          const Padding(
                            padding: EdgeInsets.all(28),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (_viewModel.errorMessage != null && snapshot == null)
                          AppCard(
                            padding: EdgeInsets.all(scale * 20),
                            child: Column(
                              children: [
                                Text(
                                  'Could not load savings analytics',
                                  style: AppTypography.sectionTitle,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _viewModel.errorMessage!,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.bodySmall,
                                ),
                                const SizedBox(height: 12),
                                FilledButton(
                                  onPressed: _viewModel.load,
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          )
                        else if (snapshot == null)
                          AppCard(
                            padding: EdgeInsets.all(scale * 20),
                            borderRadius: AppRadii.lg,
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.analytics_outlined,
                                  size: 30,
                                  color: AppColors.muted,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'No savings data yet',
                                  style: AppTypography.sectionTitle,
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'Reviewed transaction outcomes will appear here when available.',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.bodySmall,
                                ),
                              ],
                            ),
                          )
                        else ...[
                          SavingsHeroCard(snapshot: snapshot, scale: scale),
                          SizedBox(height: scale * 14),
                          ModelComparisonCard(
                            comparisons: snapshot.comparisons,
                            scale: scale,
                          ),
                          SizedBox(height: scale * 16),
                          Text(
                            'Analyst outcomes',
                            style: AppTypography.title.copyWith(
                              fontSize: 15,
                              letterSpacing: -0.1,
                            ),
                          ),
                          SizedBox(height: scale * 10),
                          CostBreakdownCard(
                            items: snapshot.costBreakdown,
                            scale: scale,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                AppBottomNav(
                  selected: AppNavDestination.savings,
                  onTapToday: _openToday,
                  onTapTriage: _openTriage,
                  onTapActivity: _openActivity,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
