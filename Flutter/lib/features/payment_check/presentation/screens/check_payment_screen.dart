import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_bottom_nav.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../../activity/presentation/screens/activity_screen.dart';
import '../../../savings/presentation/screens/savings_screen.dart';
import '../../../triage/presentation/screens/today_screen.dart';
import '../../../triage/presentation/screens/triage_screen.dart';
import '../../data/models/demo_transaction_models.dart';
import '../../data/view_model/demo_transaction_view_model.dart';
import 'demo_decision_screen.dart';

class CheckPaymentScreen extends StatefulWidget {
  const CheckPaymentScreen({
    super.key,
    this.transactionsViewModel,
    this.initialTransactionId,
  });

  final DemoTransactionViewModel? transactionsViewModel;
  final String? initialTransactionId;

  @override
  State<CheckPaymentScreen> createState() => _CheckPaymentScreenState();
}

class _CheckPaymentScreenState extends State<CheckPaymentScreen> {
  late final DemoTransactionViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.transactionsViewModel == null;
    _viewModel = widget.transactionsViewModel ?? DemoTransactionViewModel();
    _viewModel.addListener(_onViewModelChanged);
    if (_ownsViewModel) {
      _loadTransactions();
    } else if (widget.initialTransactionId != null) {
      _viewModel.selectTransaction(widget.initialTransactionId);
    }
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    if (_ownsViewModel) _viewModel.dispose();
    super.dispose();
  }

  Future<void> _loadTransactions() async {
    await _viewModel.loadTransactions();
    if (!mounted || widget.initialTransactionId == null) return;
    _viewModel.selectTransaction(widget.initialTransactionId);
  }

  void _onViewModelChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _submit() async {
    final result = await _viewModel.submit();
    if (!mounted || result == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DemoDecisionScreen(result: result),
      ),
    );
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

  void _openSavings() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const SavingsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final padding = AppResponsive.pagePadding(context);
    final selected = _viewModel.selectedTransaction;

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
                      padding.left,
                      scale * 16,
                      padding.right,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Check a payment',
                          style: AppTypography.sectionTitle.copyWith(
                            fontSize: 24,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Choose a transaction from the test dataset to get a model decision.',
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 12.5,
                          ),
                        ),
                        SizedBox(height: scale * 18),
                        AppCard(
                          color: AppColors.warm,
                          borderRadius: AppRadii.md,
                          padding: EdgeInsets.all(scale * 14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.dataset_outlined,
                                color: AppColors.teal,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Demo mode · fraudTest.csv. The API retrieves the selected card history from fraudTrain.csv.',
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 11.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: scale * 18),
                        Text(
                          'Select transaction',
                          style: AppTypography.label.copyWith(fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        if (_viewModel.isLoading &&
                            _viewModel.transactions.isEmpty)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: CircularProgressIndicator(),
                            ),
                          )
                        else if (_viewModel.transactions.isEmpty)
                          AppCard(
                            padding: const EdgeInsets.all(16),
                            borderRadius: AppRadii.md,
                            child: Text(
                              _viewModel.errorMessage ??
                                  'No demo transactions are available.',
                              style: AppTypography.bodySmall,
                            ),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(AppRadii.md),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                isExpanded: true,
                                value: selected?.id,
                                hint: const Text('Choose a transaction'),
                                items: [
                                  for (final transaction
                                      in _viewModel.transactions)
                                    DropdownMenuItem(
                                      value: transaction.id,
                                      child: Text(
                                        '${transaction.merchant} · \$ ${transaction.amount.toStringAsFixed(2)}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                ],
                                onChanged: _viewModel.selectTransaction,
                              ),
                            ),
                          ),
                        if (selected != null) ...[
                          SizedBox(height: scale * 14),
                          _SelectedTransactionCard(transaction: selected),
                        ],
                        if (_viewModel.hasMore &&
                            _viewModel.transactions.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.center,
                            child: TextButton(
                              onPressed: _viewModel.isLoading
                                  ? null
                                  : _viewModel.loadTransactions,
                              child: _viewModel.isLoading
                                  ? const SizedBox.square(
                                      dimension: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Load more transactions'),
                            ),
                          ),
                        ],
                        if (_viewModel.errorMessage != null &&
                            _viewModel.transactions.isNotEmpty) ...[
                          SizedBox(height: scale * 8),
                          Text(
                            _viewModel.errorMessage!,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.red,
                            ),
                          ),
                        ],
                        SizedBox(height: scale * 20),
                        SizedBox(
                          height: 50,
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: selected == null ||
                                    _viewModel.isSubmitting
                                ? null
                                : _submit,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.navy,
                              foregroundColor: AppColors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadii.md),
                              ),
                              textStyle: AppTypography.button.copyWith(
                                color: AppColors.white,
                                fontSize: 14,
                              ),
                            ),
                            child: _viewModel.isSubmitting
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.white,
                                    ),
                                  )
                                : const Text('Get decision'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AppBottomNav(
                  selected: null,
                  onTapToday: _openToday,
                  onTapTriage: _openTriage,
                  onTapActivity: _openActivity,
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

class _SelectedTransactionCard extends StatelessWidget {
  const _SelectedTransactionCard({required this.transaction});

  final DemoTransaction transaction;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      borderRadius: AppRadii.md,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(transaction.merchant, style: AppTypography.sectionTitle),
          const SizedBox(height: 8),
          _DetailRow(
            label: 'Amount',
            value: '\$ ${transaction.amount.toStringAsFixed(2)}',
          ),
          _DetailRow(label: 'Category', value: transaction.category),
          _DetailRow(label: 'Date', value: transaction.dateTime.toString()),
          _DetailRow(label: 'Card', value: transaction.card),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(label, style: AppTypography.caption),
          ),
          Expanded(child: Text(value, style: AppTypography.bodySmall)),
        ],
      ),
    );
  }
}
