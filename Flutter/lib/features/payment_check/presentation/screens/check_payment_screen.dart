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
import '../../../triage/presentation/widgets/triage_shared_widgets.dart';
import '../../data/data_sources/check_payment_sample_data_source.dart';
import '../../data/view_model/check_payment_view_model.dart';
import 'decision_screen.dart';

class CheckPaymentScreen extends StatefulWidget {
  const CheckPaymentScreen({
    super.key,
    this.viewModel,
  });

  final CheckPaymentViewModel? viewModel;

  @override
  State<CheckPaymentScreen> createState() => _CheckPaymentScreenState();
}

class _CheckPaymentScreenState extends State<CheckPaymentScreen> {
  late final CheckPaymentViewModel _viewModel;
  late final bool _ownsViewModel;

  late final TextEditingController _amountController;
  late final TextEditingController _merchantController;
  late final TextEditingController _cardController;
  late final TextEditingController _whenController;
  late final TextEditingController _locationController;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? CheckPaymentViewModel();
    _amountController = TextEditingController(text: _viewModel.amountText);
    _merchantController = TextEditingController(text: _viewModel.merchant);
    _cardController = TextEditingController(text: _viewModel.cardDisplay);
    _whenController = TextEditingController(text: _viewModel.whenText);
    _locationController = TextEditingController(text: _viewModel.locationText);
    _viewModel.addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    _amountController.dispose();
    _merchantController.dispose();
    _cardController.dispose();
    _whenController.dispose();
    _locationController.dispose();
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

  Future<void> _pickCategory() async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Select category',
                  style: AppTypography.sectionTitle.copyWith(fontSize: 20),
                ),
                const SizedBox(height: AppSpacing.sm),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final category
                          in CheckPaymentSampleDataSource.categories)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            category,
                            style: AppTypography.body.copyWith(
                              fontWeight: category == _viewModel.category
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            ),
                          ),
                          trailing: category == _viewModel.category
                              ? const Icon(
                                  Icons.check_rounded,
                                  color: AppColors.teal,
                                )
                              : null,
                          onTap: () => Navigator.of(sheetContext).pop(category),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (chosen != null) {
      _viewModel.setCategory(chosen);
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

  void _openSavings() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const SavingsScreen(),
      ),
    );
  }

  void _openDecisionPreview() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DecisionScreen(draft: _viewModel.draft),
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
                        Text(
                          'Check a payment',
                          style: AppTypography.sectionTitle.copyWith(
                            fontSize: 24,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Get a decision before you approve it manually',
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 12.5,
                            letterSpacing: 0,
                          ),
                        ),
                        SizedBox(height: scale * 16),
                        _AmountInputCard(
                          controller: _amountController,
                          errorText: _viewModel.amountError,
                          onChanged: _viewModel.setAmountText,
                          scale: scale,
                        ),
                        SizedBox(height: scale * 12),
                        _LabeledField(
                          label: 'Merchant',
                          errorText: _viewModel.merchantError,
                          child: TextField(
                            key: const ValueKey('check-merchant-field'),
                            controller: _merchantController,
                            onChanged: _viewModel.setMerchant,
                            style: AppTypography.body.copyWith(
                              fontSize: 13.5,
                              letterSpacing: 0,
                            ),
                            decoration: _inputDecoration(),
                          ),
                        ),
                        SizedBox(height: scale * 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: _LabeledField(
                                label: 'Category',
                                errorText: _viewModel.categoryError,
                                child: InkWell(
                                  key: const ValueKey('check-category-selector'),
                                  onTap: _pickCategory,
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.sm),
                                  child: Container(
                                    height: 46,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(
                                        AppRadii.sm,
                                      ),
                                      border: Border.all(
                                        color: _viewModel.categoryError != null
                                            ? AppColors.red
                                            : AppColors.border,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            _viewModel.category,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.body.copyWith(
                                              fontSize: 13.5,
                                              letterSpacing: 0,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          size: 18,
                                          color: AppColors.muted,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: scale * 10),
                            Expanded(
                              flex: 2,
                              child: _LabeledField(
                                label: 'Card',
                                errorText: _viewModel.cardError,
                                child: TextField(
                                  key: const ValueKey('check-card-field'),
                                  controller: _cardController,
                                  onChanged: _viewModel.setCardDisplay,
                                  style: AppTypography.body.copyWith(
                                    fontSize: 13.5,
                                    letterSpacing: 0,
                                  ),
                                  decoration: _inputDecoration(),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: scale * 12),
                        _LabeledField(
                          label: 'When',
                          errorText: _viewModel.whenError,
                          child: TextField(
                            key: const ValueKey('check-when-field'),
                            controller: _whenController,
                            onChanged: _viewModel.setWhenText,
                            style: AppTypography.body.copyWith(
                              fontSize: 13.5,
                              letterSpacing: 0,
                            ),
                            decoration: _inputDecoration(
                              prefixIcon: const Icon(
                                Icons.calendar_today_outlined,
                                size: 16,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: scale * 12),
                        _LabeledField(
                          label: 'Merchant location',
                          errorText: _viewModel.locationError,
                          child: TextField(
                            key: const ValueKey('check-location-field'),
                            controller: _locationController,
                            onChanged: _viewModel.setLocationText,
                            style: AppTypography.body.copyWith(
                              fontSize: 13.5,
                              letterSpacing: 0,
                            ),
                            decoration: _inputDecoration(
                              prefixIcon: const Icon(
                                Icons.location_on_outlined,
                                size: 17,
                                color: AppColors.muted,
                              ),
                              suffixIcon: Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: UnconstrainedBox(
                                  child: TriageStatusPill(
                                    label: _viewModel.distanceLabel,
                                    tone: TriageTone.amber,
                                    horizontalPadding: 9,
                                    verticalPadding: 4,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: scale * 14),
                        AppCard(
                          color: AppColors.warm,
                          borderRadius: AppRadii.md,
                          padding: EdgeInsets.symmetric(
                            horizontal: scale * 14,
                            vertical: scale * 12,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                size: 16,
                                color: AppColors.teal,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Card history is loaded automatically.',
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 11.5,
                                    letterSpacing: 0,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_viewModel.submissionError != null) ...[
                          SizedBox(height: scale * 10),
                          AppCard(
                            key: const ValueKey('check-submission-error'),
                            color: AppColors.amberTint,
                            borderColor: AppColors.amber.withAlpha(80),
                            borderRadius: AppRadii.md,
                            padding: EdgeInsets.symmetric(
                              horizontal: scale * 14,
                              vertical: scale * 11,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.warning_amber_rounded,
                                  size: 16,
                                  color: AppColors.amber,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _viewModel.submissionError!,
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.navy,
                                          fontSize: 11,
                                          height: 1.35,
                                          letterSpacing: 0,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      TextButton(
                                        key: const ValueKey(
                                          'check-preview-decision-button',
                                        ),
                                        onPressed: _openDecisionPreview,
                                        style: TextButton.styleFrom(
                                          foregroundColor: AppColors.teal,
                                          padding: EdgeInsets.zero,
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          textStyle: AppTypography.label.copyWith(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0,
                                          ),
                                        ),
                                        child: const Text(
                                          'Preview sample decision',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        SizedBox(height: scale * 14),
                        SizedBox(
                          height: 50,
                          width: double.infinity,
                          child: FilledButton(
                            key: const ValueKey('check-submit-button'),
                            onPressed: _viewModel.isSubmitting
                                ? null
                                : _viewModel.submit,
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
                                letterSpacing: 0,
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

  InputDecoration _inputDecoration({
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    final theme = Theme.of(context).inputDecorationTheme;
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      prefixIcon: prefixIcon,
      prefixIconConstraints: prefixIcon == null
          ? null
          : const BoxConstraints(minWidth: 38, minHeight: 44),
      suffixIcon: suffixIcon,
      border: theme.border,
      enabledBorder: theme.enabledBorder,
      focusedBorder: theme.focusedBorder,
    );
  }
}

class _AmountInputCard extends StatelessWidget {
  const _AmountInputCard({
    required this.controller,
    required this.errorText,
    required this.onChanged,
    required this.scale,
  });

  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String> onChanged;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          padding: EdgeInsets.fromLTRB(
            scale * 16,
            scale * 14,
            scale * 16,
            scale * 10,
          ),
          borderRadius: AppRadii.lg,
          borderColor: errorText != null ? AppColors.red : AppColors.border,
          boxShadow: subtleCardShadow(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TriageSectionLabel('AMOUNT'),
              const SizedBox(height: 4),
              TextField(
                key: const ValueKey('check-amount-field'),
                controller: controller,
                onChanged: onChanged,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: AppTypography.display.copyWith(
                  fontSize: 30,
                  height: 1.1,
                ),
                decoration: const InputDecoration(
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 5),
          Text(
            errorText!,
            style: AppTypography.caption.copyWith(
              color: AppColors.red,
              fontSize: 11,
              letterSpacing: 0,
            ),
          ),
        ],
      ],
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.child,
    this.errorText,
  });

  final String label;
  final Widget child;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.label.copyWith(
            color: AppColors.muted,
            fontSize: 11.5,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 6),
        child,
        if (errorText != null) ...[
          const SizedBox(height: 5),
          Text(
            errorText!,
            style: AppTypography.caption.copyWith(
              color: AppColors.red,
              fontSize: 11,
              letterSpacing: 0,
            ),
          ),
        ],
      ],
    );
  }
}
