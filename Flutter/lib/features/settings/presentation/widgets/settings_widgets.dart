import 'package:flutter/material.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../../triage/presentation/widgets/triage_shared_widgets.dart';
import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';

class CostInputRow extends StatelessWidget {
  const CostInputRow({
    required this.fieldKey,
    required this.title,
    required this.subtitle,
    required this.controller,
    required this.onChanged,
    required this.scale,
  });

  final Key fieldKey;
  final String title;
  final String subtitle;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: scale * 11),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.label.copyWith(
                    color: AppColors.navy,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.caption.copyWith(
                    fontSize: 10,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: scale * 78,
            height: scale * 36,
            child: TextField(
              key: fieldKey,
              controller: controller,
              onChanged: onChanged,
              textAlign: TextAlign.center,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: AppTypography.label.copyWith(
                color: AppColors.navy,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0,
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: AppColors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.navy),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class NotificationSwitchRow extends StatelessWidget {
  const NotificationSwitchRow({
    required this.switchKey,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.scale,
  });

  final Key switchKey;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: scale * 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTypography.label.copyWith(
                  color: AppColors.navy,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Semantics(
              label: label,
              toggled: value,
              child: GestureDetector(
                key: switchKey,
                onTap: () => onChanged(!value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 38,
                  height: 21,
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    color: value ? AppColors.teal : AppColors.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 150),
                    alignment:
                        value ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsProfileCard extends StatelessWidget {
  const SettingsProfileCard({
    required this.initials,
    required this.roleTitle,
    required this.teamSummary,
    required this.scale,
    required this.onTap,
    super.key,
  });

  final String initials;
  final String roleTitle;
  final String teamSummary;
  final double scale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      borderRadius: AppRadii.lg,
      boxShadow: subtleCardShadow(),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: Padding(
          padding: EdgeInsets.all(scale * 14),
          child: Row(
            children: [
              Container(
                width: scale * 40,
                height: scale * 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(scale * 11),
                ),
                child: Text(
                  initials,
                  style: AppTypography.label.copyWith(
                    color: AppColors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                  ),
                ),
              ),
              SizedBox(width: scale * 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      roleTitle,
                      style: AppTypography.title.copyWith(
                        fontSize: 15,
                        letterSpacing: -0.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      teamSummary,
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

class SettingsDecisionCostFields extends StatelessWidget {
  const SettingsDecisionCostFields({
    required this.scale,
    required this.otpCostController,
    required this.otpStopsController,
    required this.reviewCostController,
    required this.onOtpCostChanged,
    required this.onOtpStopsChanged,
    required this.onReviewCostChanged,
    super.key,
  });

  final double scale;
  final TextEditingController otpCostController;
  final TextEditingController otpStopsController;
  final TextEditingController reviewCostController;
  final ValueChanged<String> onOtpCostChanged;
  final ValueChanged<String> onOtpStopsChanged;
  final ValueChanged<String> onReviewCostChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.symmetric(
        horizontal: scale * 16,
        vertical: scale * 4,
      ),
      borderRadius: AppRadii.lg,
      boxShadow: subtleCardShadow(),
      child: Column(
        children: [
          CostInputRow(
            fieldKey: const ValueKey('settings-otp-cost-field'),
            title: 'OTP cost',
            subtitle: 'Per code sent',
            controller: otpCostController,
            onChanged: onOtpCostChanged,
            scale: scale,
          ),
          const Divider(height: 1, color: AppColors.border),
          CostInputRow(
            fieldKey: const ValueKey('settings-otp-stops-field'),
            title: 'OTP stops',
            subtitle: 'Share of fraud blocked by a code',
            controller: otpStopsController,
            onChanged: onOtpStopsChanged,
            scale: scale,
          ),
          const Divider(height: 1, color: AppColors.border),
          CostInputRow(
            fieldKey: const ValueKey('settings-review-cost-field'),
            title: 'Review cost',
            subtitle: 'Analyst time per case',
            controller: reviewCostController,
            onChanged: onReviewCostChanged,
            scale: scale,
          ),
        ],
      ),
    );
  }
}

class SettingsNotificationFields extends StatelessWidget {
  const SettingsNotificationFields({
    required this.scale,
    required this.notifyHighRiskCases,
    required this.notifyExpiredOtps,
    required this.notifyDailySummary,
    required this.onHighRiskChanged,
    required this.onExpiredOtpsChanged,
    required this.onDailySummaryChanged,
    super.key,
  });

  final double scale;
  final bool notifyHighRiskCases;
  final bool notifyExpiredOtps;
  final bool notifyDailySummary;
  final ValueChanged<bool> onHighRiskChanged;
  final ValueChanged<bool> onExpiredOtpsChanged;
  final ValueChanged<bool> onDailySummaryChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.symmetric(
        horizontal: scale * 16,
        vertical: scale * 4,
      ),
      borderRadius: AppRadii.lg,
      boxShadow: subtleCardShadow(),
      child: Column(
        children: [
          NotificationSwitchRow(
            switchKey: const ValueKey('settings-high-risk-switch'),
            label: 'Cases over \\$1,000 at risk',
            value: notifyHighRiskCases,
            onChanged: onHighRiskChanged,
            scale: scale,
          ),
          const Divider(height: 1, color: AppColors.border),
          NotificationSwitchRow(
            switchKey: const ValueKey('settings-expired-otp-switch'),
            label: 'Expired OTPs',
            value: notifyExpiredOtps,
            onChanged: onExpiredOtpsChanged,
            scale: scale,
          ),
          const Divider(height: 1, color: AppColors.border),
          NotificationSwitchRow(
            switchKey: const ValueKey('settings-daily-summary-switch'),
            label: 'Daily summary',
            value: notifyDailySummary,
            onChanged: onDailySummaryChanged,
            scale: scale,
          ),
        ],
      ),
    );
  }
}

