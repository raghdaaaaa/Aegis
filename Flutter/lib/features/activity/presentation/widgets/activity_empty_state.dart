import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/widgets/app_card.dart';

class ActivityEmptyState extends StatelessWidget {
  const ActivityEmptyState({
    super.key,
    this.title = 'No matching transactions',
    this.message = 'Try clearing the search query or action filters.',
    this.onClear,
    this.actionLabel = 'Clear filters',
    this.width,
  });

  final String title;
  final String message;
  final VoidCallback? onClear;

  /// Label of the action button rendered when [onClear] is set, e.g. the
  /// "Retry" of an error state.
  final String actionLabel;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTypography.title.copyWith(fontSize: 15)),
            const SizedBox(height: 4),
            Text(message, style: AppTypography.caption.copyWith(fontSize: 11.5)),
            if (onClear != null) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: onClear,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.teal,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(actionLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
