import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_bottom_nav.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../../payment_check/presentation/screens/check_payment_screen.dart';
import '../../../savings/presentation/screens/savings_screen.dart';
import '../../../triage/data/models/triage_models.dart';
import '../../../triage/presentation/screens/case_details_screen.dart';
import '../../../triage/presentation/screens/today_screen.dart';
import '../../../triage/presentation/screens/triage_screen.dart';
import '../../../triage/presentation/screens/verification_screen.dart';
import '../../../triage/presentation/widgets/triage_shared_widgets.dart';
import '../../data/models/activity_models.dart';
import '../../data/view_model/activity_view_model.dart';
import '../widgets/activity_filter_sheet.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({
    super.key,
    this.viewModel,
  });

  final ActivityViewModel? viewModel;

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  late final ActivityViewModel _viewModel;
  late final bool _ownsViewModel;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? ActivityViewModel();
    _searchController = TextEditingController(text: _viewModel.searchQuery);
    _viewModel.addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    _searchController.dispose();
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  void _onViewModelChanged() {
    if (_searchController.text != _viewModel.searchQuery) {
      _searchController.value = TextEditingValue(
        text: _viewModel.searchQuery,
        selection: TextSelection.collapsed(
          offset: _viewModel.searchQuery.length,
        ),
      );
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _openItem(ActivityTransactionItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => item.opensVerification
            ? VerificationScreen(triageCase: item.triageCase)
            : CaseDetailsScreen(triageCase: item.triageCase),
      ),
    );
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

  void _openCheckPayment() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const CheckPaymentScreen(),
      ),
    );
  }

  void _openSavings() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const SavingsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final pagePadding = AppResponsive.pagePadding(context);
    final grouped = _viewModel.groupedItems;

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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Activity',
                                style: AppTypography.sectionTitle.copyWith(
                                  fontSize: 24,
                                  height: 1.1,
                                ),
                              ),
                            ),
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                TriageIconButton(
                                  icon: Icons.tune_rounded,
                                  tooltip: 'Filter activity',
                                  onPressed: () => showActivityFilterSheet(
                                    context,
                                    _viewModel,
                                  ),
                                ),
                                if (_viewModel.hasActiveSheetFilters)
                                  Positioned(
                                    top: -2,
                                    right: -2,
                                    child: Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: AppColors.navy,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: scale * 14),
                        _ActivitySearchField(
                          controller: _searchController,
                          onChanged: _viewModel.setSearchQuery,
                          onClear: () => _viewModel.setSearchQuery(''),
                        ),
                        SizedBox(height: scale * 12),
                        _ActivityTabBar(
                          selectedTab: _viewModel.selectedTab,
                          onSelectTab: _viewModel.selectTab,
                        ),
                        SizedBox(height: scale * 16),
                        if (grouped.isEmpty)
                          _EmptyActivityCard(
                            onReset: _viewModel.clearAllFilters,
                          )
                        else
                          for (final entry in grouped.entries) ...[
                            TriageSectionLabel(entry.key),
                            SizedBox(height: scale * 8),
                            AppCard(
                              padding: EdgeInsets.symmetric(
                                horizontal: scale * 14,
                                vertical: scale * 2,
                              ),
                              borderRadius: AppRadii.lg,
                              boxShadow: subtleCardShadow(),
                              child: Column(
                                children: [
                                  for (var i = 0;
                                      i < entry.value.length;
                                      i++) ...[
                                    _ActivityRow(
                                      item: entry.value[i],
                                      scale: scale,
                                      onTap: () => _openItem(entry.value[i]),
                                    ),
                                    if (i != entry.value.length - 1)
                                      const Divider(
                                        height: 1,
                                        color: AppColors.border,
                                      ),
                                  ],
                                ],
                              ),
                            ),
                            SizedBox(height: scale * 14),
                          ],
                        _CheckPaymentLinkCard(
                          scale: scale,
                          onTap: _openCheckPayment,
                        ),
                      ],
                    ),
                  ),
                ),
                AppBottomNav(
                  selected: AppNavDestination.activity,
                  onTapToday: _openToday,
                  onTapTriage: _openTriage,
                  onTapSavings: _openSavings,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivitySearchField extends StatelessWidget {
  const _ActivitySearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: TextField(
        key: const ValueKey('activity-search-field'),
        controller: controller,
        onChanged: onChanged,
        style: AppTypography.body.copyWith(
          fontSize: 13,
          letterSpacing: 0,
        ),
        decoration: InputDecoration(
          isDense: true,
          hintText: 'Merchant, category or ID',
          hintStyle: AppTypography.body.copyWith(
            color: AppColors.muted,
            fontSize: 12.5,
            letterSpacing: 0,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 18,
            color: AppColors.muted,
          ),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: AppColors.muted,
                  ),
                  onPressed: onClear,
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 11,
          ),
        ),
      ),
    );
  }
}

class _ActivityTabBar extends StatelessWidget {
  const _ActivityTabBar({
    required this.selectedTab,
    required this.onSelectTab,
  });

  final ActivityTab selectedTab;
  final ValueChanged<ActivityTab> onSelectTab;

  @override
  Widget build(BuildContext context) {
    const tabs = [
      (tab: ActivityTab.all, label: 'All'),
      (tab: ActivityTab.review, label: 'Review'),
      (tab: ActivityTab.verify, label: 'Verify'),
      (tab: ActivityTab.allowed, label: 'Allowed'),
    ];

    return Container(
      padding: const EdgeInsets.all(3.5),
      decoration: BoxDecoration(
        color: AppColors.warm,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Row(
        children: [
          for (final entry in tabs)
            Expanded(
              child: Semantics(
                button: true,
                selected: selectedTab == entry.tab,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelectTab(entry.tab),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    padding: const EdgeInsets.symmetric(
                      vertical: 7.5,
                      horizontal: 4,
                    ),
                    decoration: BoxDecoration(
                      color: selectedTab == entry.tab
                          ? AppColors.white
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadii.sm - 3),
                      boxShadow: selectedTab == entry.tab
                          ? [
                              BoxShadow(
                                color: AppColors.navy.withAlpha(10),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        entry.label,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        style: AppTypography.label.copyWith(
                          color: selectedTab == entry.tab
                              ? AppColors.navy
                              : AppColors.muted,
                          fontSize: 11.5,
                          fontWeight: selectedTab == entry.tab
                              ? FontWeight.w700
                              : FontWeight.w600,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.item,
    required this.scale,
    required this.onTap,
  });

  final ActivityTransactionItem item;
  final double scale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = colorsForTone(toneForSignal(item.signalLevel));
    final initialsColor = item.signalLevel == TriageSignalLevel.critical
        ? const Color(0xFFE5574C)
        : tone.foreground;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: scale * 10.5),
        child: Row(
          children: [
            Container(
              width: scale * 38,
              height: scale * 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tone.background,
                borderRadius: BorderRadius.circular(scale * 10.5),
              ),
              child: Text(
                item.initials,
                style: AppTypography.label.copyWith(
                  color: initialsColor,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
              ),
            ),
            SizedBox(width: scale * 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.displayMerchant,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.label.copyWith(
                      color: AppColors.navy,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.triageCase.category} · ${item.timeLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      fontSize: 10,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: scale * 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  item.triageCase.amountLabel,
                  style: AppTypography.label.copyWith(
                    color: AppColors.navy,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.decisionLabel,
                      style: AppTypography.caption.copyWith(
                        color: tone.foreground,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0,
                      ),
                    ),
                    if (item.hasCheckmark) ...[
                      const SizedBox(width: 2),
                      Icon(
                        Icons.check_rounded,
                        size: 10,
                        color: tone.foreground,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyActivityCard extends StatelessWidget {
  const _EmptyActivityCard({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderRadius: AppRadii.lg,
      boxShadow: subtleCardShadow(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'No matching transactions',
            style: AppTypography.title.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            'Try clearing the search query or action filters.',
            style: AppTypography.caption.copyWith(fontSize: 11.5),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: onReset,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.teal,
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Clear filters'),
          ),
        ],
      ),
    );
  }
}

class _CheckPaymentLinkCard extends StatelessWidget {
  const _CheckPaymentLinkCard({
    required this.scale,
    required this.onTap,
  });

  final double scale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.warm,
      borderRadius: AppRadii.md,
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: scale * 14,
            vertical: scale * 12,
          ),
          child: Row(
            children: [
              const Icon(
                Icons.fact_check_outlined,
                size: 17,
                color: AppColors.navy,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Check a payment manually',
                      style: AppTypography.label.copyWith(
                        color: AppColors.navy,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0,
                      ),
                    ),
                    Text(
                      'Get a decision before manual approval',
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
    );
  }
}
