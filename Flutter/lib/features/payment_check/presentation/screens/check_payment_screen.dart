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
import '../../data/view_model/demo_transaction_view_model.dart';
import 'demo_decision_screen.dart';

class CheckPaymentScreen extends StatefulWidget {
  const CheckPaymentScreen({
    super.key,
    this.initialTransactionId,
    this.viewModel,
  });

  final String? initialTransactionId;
  final DemoTransactionViewModel? viewModel;

  @override
  State<CheckPaymentScreen> createState() => _CheckPaymentScreenState();
}

class _CheckPaymentScreenState extends State<CheckPaymentScreen> {
  static const _categories = [
    'shopping_net',
    'shopping_pos',
    'grocery_pos',
    'grocery_net',
    'misc_net',
    'misc_pos',
    'entertainment',
    'health_fitness',
    'gas_transport',
    'home',
    'kids_pets',
    'personal_care',
    'food_dining',
    'travel',
  ];

  late final DemoTransactionViewModel _viewModel;
  late final bool _ownsViewModel;
  late final TextEditingController _amountController;
  late final TextEditingController _merchantController;
  late final TextEditingController _dateController;
  String? _category;
  DateTime? _selectedDate;
  bool _formInitialized = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _merchantController = TextEditingController();
    _dateController = TextEditingController();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? DemoTransactionViewModel();
    _viewModel.addListener(_onViewModelChanged);
    _viewModel.loadTransactions().then((_) {
      if (!mounted) return;
      if (widget.initialTransactionId != null) {
        _viewModel.selectTransaction(widget.initialTransactionId);
      }
      _syncFormFromSelection();
    });
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    if (_ownsViewModel) _viewModel.dispose();
    _amountController.dispose();
    _merchantController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    if (!mounted) return;
    if (!_formInitialized && _viewModel.selectedTransaction != null) {
      _syncFormFromSelection();
    }
    setState(() {});
  }

  void _syncFormFromSelection() {
    final transaction = _viewModel.selectedTransaction;
    if (transaction == null) return;
    _amountController.text = transaction.amount.toStringAsFixed(2);
    _merchantController.text = transaction.merchant.replaceFirst('fraud_', '');
    _category = _categories.contains(transaction.category)
        ? transaction.category
        : _categories.first;
    _selectedDate = transaction.dateTime;
    _dateController.text = _formatDate(transaction.dateTime);
    _formInitialized = true;
    setState(() {});
  }

  String _formatDate(DateTime value) {
    final local = value.toLocal();
    String two(int number) => number.toString().padLeft(2, '0');
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${two(local.day)} ${months[local.month - 1]} ${local.year}, '
        '${two(local.hour)}:${two(local.minute)}';
  }

  Future<void> _pickDate() async {
    final current = _selectedDate ?? DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2010),
      lastDate: DateTime(2035),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: AppColors.navy,
            surface: AppColors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (date == null || !mounted) return;
    _selectedDate = DateTime(
      date.year,
      date.month,
      date.day,
      current.hour,
      current.minute,
    );
    _dateController.text = _formatDate(_selectedDate!);
    setState(() {});
  }

  Future<void> _submit() async {
    final selected = _viewModel.selectedTransaction;
    final amount = double.tryParse(_amountController.text.trim());
    final merchant = _merchantController.text.trim();
    if (selected == null || amount == null || amount <= 0 ||
        merchant.isEmpty || _category == null || _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid amount and merchant.')),
      );
      return;
    }

    final result = await _viewModel.submit(
      amount: amount,
      merchant: merchant,
      category: _category!,
      dateTime: _selectedDate!,
    );
    if (!mounted) return;
    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_viewModel.errorMessage ?? 'Could not get a decision.')),
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => DemoDecisionScreen(result: result)),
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

  Widget _fieldLabel(String label) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(label, style: AppTypography.label.copyWith(
          fontSize: 12,
          color: AppColors.muted,
        )),
      );

  InputDecoration _decoration({Widget? suffixIcon}) => InputDecoration(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.navy, width: 1.3),
        ),
      );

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
                        Text('Check a payment', style: AppTypography.sectionTitle.copyWith(
                          fontSize: 27,
                          height: 1.12,
                        )),
                        const SizedBox(height: 5),
                        Text(
                          'Get a decision before you approve it manually',
                          style: AppTypography.bodySmall.copyWith(fontSize: 12.5),
                        ),
                        SizedBox(height: scale * 18),
                        _fieldLabel('AMOUNT'),
                        TextField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: AppTypography.sectionTitle.copyWith(fontSize: 29),
                          decoration: _decoration(),
                        ),
                        SizedBox(height: scale * 12),
                        _fieldLabel('Merchant'),
                        TextField(
                          controller: _merchantController,
                          textCapitalization: TextCapitalization.words,
                          style: AppTypography.body.copyWith(fontSize: 14),
                          decoration: _decoration(),
                        ),
                        SizedBox(height: scale * 12),
                        Text(
                          'Choose a transaction from the test dataset to load its original card history.',
                          style: AppTypography.caption.copyWith(fontSize: 11),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Earlier card transactions are retrieved from fraudTrain.csv.',
                          style: AppTypography.caption.copyWith(fontSize: 11),
                        ),
                        const SizedBox(height: 10),
                        if (_viewModel.transactions.isEmpty && !_viewModel.isLoading)
                          AppCard(
                            padding: const EdgeInsets.all(14),
                            borderRadius: AppRadii.md,
                            child: Text(
                              _viewModel.errorMessage ?? 'No benchmark transactions are available.',
                              style: AppTypography.bodySmall,
                            ),
                          ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _fieldLabel('Category'),
                                  DropdownButtonFormField<String>(
                                    initialValue: _category,
                                    isExpanded: true,
                                    decoration: _decoration(),
                                    items: _categories.map((item) => DropdownMenuItem(
                                      value: item,
                                      child: Text(item.replaceAll('_', ' '), overflow: TextOverflow.ellipsis),
                                    )).toList(),
                                    onChanged: (value) => setState(() => _category = value),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _fieldLabel('Card'),
                                  if (_viewModel.transactions.isEmpty)
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
                                      decoration: BoxDecoration(
                                        color: AppColors.white,
                                        border: Border.all(color: AppColors.border),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text('Select transaction', style: AppTypography.bodySmall),
                                    )
                                  else
                                  DropdownButtonFormField<String>(
                                    initialValue: selected?.id,
                                    isExpanded: true,
                                    decoration: _decoration(),
                                    items: _viewModel.transactions.map((item) => DropdownMenuItem(
                                      value: item.id,
                                      child: Text(item.card.replaceAll('••••', '••'), overflow: TextOverflow.ellipsis),
                                    )).toList(),
                                    onChanged: (id) {
                                      _viewModel.selectTransaction(id);
                                      _syncFormFromSelection();
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: scale * 12),
                        _fieldLabel('When'),
                        TextField(
                          controller: _dateController,
                          readOnly: true,
                          onTap: _pickDate,
                          style: AppTypography.body.copyWith(fontSize: 14),
                          decoration: _decoration(
                            suffixIcon: const Icon(Icons.calendar_today_outlined, size: 17),
                          ),
                        ),
                        SizedBox(height: scale * 12),
                        _fieldLabel('Merchant location'),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.location_on_outlined, size: 17, color: AppColors.muted),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  selected?.merchantLocation.isNotEmpty == true
                                      ? selected!.merchantLocation
                                      : 'Location unavailable',
                                  style: AppTypography.bodySmall.copyWith(color: AppColors.navy),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: scale * 12),
                        AppCard(
                          color: AppColors.warm,
                          borderRadius: AppRadii.md,
                          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline, color: AppColors.teal, size: 17),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  'Card history is loaded automatically for the selected card.',
                                  style: AppTypography.caption.copyWith(fontSize: 11.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_viewModel.isLoading && _viewModel.transactions.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(18),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        if (_viewModel.errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              _viewModel.errorMessage!,
                              style: AppTypography.caption.copyWith(color: AppColors.red),
                            ),
                          ),
                        SizedBox(height: scale * 16),
                        SizedBox(
                          height: 50,
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: selected == null || _viewModel.isSubmitting ? null : _submit,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.navy,
                              foregroundColor: AppColors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppRadii.md),
                              ),
                              textStyle: AppTypography.button.copyWith(color: AppColors.white, fontSize: 14),
                            ),
                            child: _viewModel.isSubmitting
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white),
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
