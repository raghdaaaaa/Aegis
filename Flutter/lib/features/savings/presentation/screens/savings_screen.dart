import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_bottom_nav.dart';

import '../../../activity/presentation/screens/activity_screen.dart';
import '../../../triage/presentation/screens/today_screen.dart';
import '../../../triage/presentation/screens/triage_screen.dart';
import '../../data/models/savings_models.dart';
import '../../data/view_model/savings_view_model.dart';
import '../widgets/savings_widgets.dart';

class SavingsScreen extends StatefulWidget {
  const SavingsScreen({super.key, this.viewModel});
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
    _viewModel.addListener(_onChanged);
    _viewModel.load();
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onChanged);
    if (_ownsViewModel) _viewModel.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  void _openToday() => TodayScreen.open(context);

  void _openTriage() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const TriageScreen()),
    );
  }

  void _openActivity() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const ActivityScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final padding = AppResponsive.pagePadding(context);
    final period = _viewModel.selectedPeriod;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      padding.left, scale * 16, padding.right, AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Savings',
                            style: AppTypography.sectionTitle.copyWith(
                              fontSize: 24, height: 1.1,
                            )),
                        SizedBox(height: scale * 14),
                        PeriodSegmentedControl(
                          selected: period,
                          onChanged: _viewModel.selectPeriod,
                        ),
                        SizedBox(height: scale * 16),
                        if (_viewModel.isLoading)
                          const Padding(
                            padding: EdgeInsets.all(30),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (_viewModel.errorMessage != null)
                          SavingsErrorCard(
                            message: _viewModel.errorMessage!,
                            onRetry: _viewModel.retry,
                          )
                        else if (_viewModel.isPolicyTab)
                          PolicyComparisonContent(
                            comparison: _viewModel.policyComparison,
                            scale: scale,
                          )
                        else
                          AnalyticsPeriodContent(
                            analytics: _viewModel.currentAnalytics,
                            scale: scale,
                          ),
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
