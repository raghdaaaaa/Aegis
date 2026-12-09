import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';

import '../../data/models/activity_models.dart';
import '../../data/view_model/activity_view_model.dart';

Future<void> showActivityFilterSheet(
  BuildContext context,
  ActivityViewModel viewModel,
) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => ActivityFilterSheet(viewModel: viewModel),
  );
}

class ActivityFilterSheet extends StatelessWidget {
  const ActivityFilterSheet({
    super.key,
    required this.viewModel,
  });

  final ActivityViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    const options = [
      (filter: ActivityActionFilter.review, label: 'Review'),
      (filter: ActivityActionFilter.verify, label: 'Verify'),
      (filter: ActivityActionFilter.allowed, label: 'Allowed'),
    ];

    return SafeArea(
      top: false,
      child: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final selectedFilters = viewModel.selectedSheetFilters;

          return Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xl,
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
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Filter',
                        style: AppTypography.sectionTitle.copyWith(
                          fontSize: 20,
                          height: 1.15,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: viewModel.resetSheetFilters,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.teal,
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        textStyle: AppTypography.label.copyWith(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0,
                        ),
                      ),
                      child: const Text('Reset'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Action',
                  style: AppTypography.label.copyWith(
                    color: AppColors.muted,
                    fontSize: 11.5,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final option in options)
                      _FilterActionChip(
                        label: option.label,
                        selected: selectedFilters.contains(option.filter),
                        onTap: () => viewModel.toggleSheetFilter(option.filter),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FilterActionChip extends StatelessWidget {
  const _FilterActionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.navy : AppColors.white,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: selected ? AppColors.navy : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.label.copyWith(
              color: selected ? AppColors.white : AppColors.navy,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
            ),
          ),
        ),
      ),
    );
  }
}
