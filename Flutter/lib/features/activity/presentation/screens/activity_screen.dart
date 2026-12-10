import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_bottom_nav.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../../payment_check/data/models/demo_transaction_models.dart';
import '../../../payment_check/data/view_model/demo_transaction_view_model.dart';
import '../../../payment_check/presentation/screens/check_payment_screen.dart';
import '../../../savings/presentation/screens/savings_screen.dart';
import '../../../triage/data/data_sources/triage_queue_data_source.dart';
import '../../../triage/presentation/screens/today_screen.dart';
import '../../../triage/presentation/screens/triage_screen.dart';
import '../../data/models/activity_models.dart';
import '../../data/view_model/activity_view_model.dart';
import '../widgets/activity_check_payment_card.dart';
import '../widgets/activity_date_header.dart';
import '../widgets/activity_empty_state.dart';
import '../widgets/activity_filter_sheet.dart';
import '../widgets/activity_header.dart';
import '../widgets/activity_search_field.dart';
import '../widgets/activity_tab_bar.dart';
import '../widgets/activity_transaction_row.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({
    super.key,
    this.viewModel,
    this.transactionsViewModel,
    this.dashboardDataSource,
  });

  final ActivityViewModel? viewModel;
  final DemoTransactionViewModel? transactionsViewModel;
  final TriageQueueDataSource? dashboardDataSource;

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  late final ActivityViewModel _viewModel;
  late final bool _ownsViewModel;
  late final TextEditingController _searchController;
  late final DemoTransactionViewModel _transactionsViewModel;
  late final bool _ownsTransactionsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? ActivityViewModel();
    _searchController = TextEditingController(text: _viewModel.searchQuery);
    _viewModel.addListener(_onViewModelChanged);
    _ownsTransactionsViewModel = widget.transactionsViewModel == null;
    _transactionsViewModel = widget.transactionsViewModel ?? DemoTransactionViewModel();
    _transactionsViewModel.addListener(_onTransactionsChanged);
    if (_ownsViewModel && _ownsTransactionsViewModel) {
      _transactionsViewModel.loadTransactions();
    }
  }

  @override
  void dispose() {
    _transactionsViewModel.removeListener(_onTransactionsChanged);
    if (_ownsTransactionsViewModel) _transactionsViewModel.dispose();
    _viewModel.removeListener(_onViewModelChanged);
    _searchController.dispose();
    if (_ownsViewModel) _viewModel.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    if (_searchController.text != _viewModel.searchQuery) {
      _searchController.value = TextEditingValue(
        text: _viewModel.searchQuery,
        selection: TextSelection.collapsed(offset: _viewModel.searchQuery.length),
      );
    }
    if (mounted) setState(() {});
  }

  void _onTransactionsChanged() {
    if (!mounted) return;
    _viewModel.replaceItems(
      _transactionsViewModel.transactions.map(_toActivityItem).toList(),
    );
  }

  ActivityTransactionItem _toActivityItem(DemoTransaction transaction) {
    final merchant = transaction.merchant.replaceFirst(RegExp(r'^fraud_'), '');
    final words = merchant
        .split(RegExp(r'[^A-Za-z0-9]+'))
        .where((word) => word.isNotEmpty)
        .toList();
    final initials = words.isEmpty
        ? 'TX'
        : words.take(2).map((word) => word[0].toUpperCase()).join();
    final date = transaction.dateTime;
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
    ];
    final dateGroup = '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
    final time = '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    return ActivityTransactionItem(
      id: transaction.id,
      dateGroup: dateGroup,
      initials: initials,
      merchant: merchant,
      category: transaction.category,
      timeLabel: time,
      amountLabel: '\$ ${transaction.amount.toStringAsFixed(2)}',
      action: null,
      decisionLabel: 'Decision unavailable',
      status: ActivityStatus.neutral,
    );
  }

  void _openCheckPayment() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => CheckPaymentScreen(
        transactionsViewModel: _transactionsViewModel,
      ),
    ));
  }

  void _openTransaction(String transactionId) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => CheckPaymentScreen(
        initialTransactionId: transactionId,
        transactionsViewModel: _transactionsViewModel,
      ),
    ));
  }

  void _openToday() => TodayScreen.open(
        context,
        dashboardDataSource: widget.dashboardDataSource,
      );

  void _openTriage() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => const TriageScreen(),
    ));
  }

  void _openSavings() {
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => const SavingsScreen(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final pagePadding = AppResponsive.pagePadding(context);
    final groupedItems = _viewModel.groupedItems;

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
                      pagePadding.left, scale * 16, pagePadding.right, AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ActivityHeader(
                          hasActiveFilters: _viewModel.hasActiveFilters,
                          onFilter: () => showActivityFilterSheet(context, _viewModel),
                        ),
                        SizedBox(height: scale * 14),
                        ActivitySearchField(
                          controller: _searchController,
                          onChanged: _viewModel.setSearchQuery,
                          onClear: () => _viewModel.setSearchQuery(''),
                        ),
                        SizedBox(height: scale * 12),
                        ActivityTabBar(
                          selectedTab: _viewModel.selectedTab,
                          onSelect: _viewModel.selectTab,
                        ),
                        SizedBox(height: scale * 16),
                        if (groupedItems.isEmpty)
                          _viewModel.hasItems
                              ? ActivityEmptyState(onClear: _viewModel.clearAll)
                              : ActivityEmptyState(
                                  title: _transactionsViewModel.errorMessage == null
                                      ? 'No transactions yet'
                                      : 'Could not load transactions',
                                  message: _transactionsViewModel.errorMessage ??
                                      'Transactions will appear here.',
                                )
                        else
                          for (final group in groupedItems.entries) ...[
                            ActivityDateHeader(label: group.key),
                            SizedBox(height: scale * 8),
                            AppCard(
                              padding: EdgeInsets.symmetric(horizontal: scale * 14, vertical: scale * 2),
                              borderRadius: AppRadii.lg,
                              child: Column(
                                children: [
                                  for (var index = 0; index < group.value.length; index++) ...[
                                    ActivityTransactionRow(
                                      item: group.value[index],
                                      onTap: () => _openTransaction(group.value[index].id),
                                    ),
                                    if (index != group.value.length - 1)
                                      const Divider(height: 1, color: AppColors.border),
                                  ],
                                ],
                              ),
                            ),
                            SizedBox(height: scale * 14),
                          ],
                        ActivityCheckPaymentCard(onTap: _openCheckPayment),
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
