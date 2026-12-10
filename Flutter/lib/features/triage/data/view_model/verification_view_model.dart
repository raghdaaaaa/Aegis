import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/triage_models.dart';

/// Manages the local OTP preview countdown, progress steps and review states.
///
/// Everything the Verification screen renders (countdown text, status copy,
/// progress steps, cost line) is exposed here as ready-made labels.
class VerificationViewModel extends ChangeNotifier {
  VerificationViewModel({
    required this.triageCase,
    VerificationStatus? initialStatus,
    Duration? initialRemaining,
    bool enableTicker = true,
  }) : _enableTicker = enableTicker {
    final config = triageCase.otpConfig;
    _status = initialStatus ?? config.initialStatus;
    _remaining = initialRemaining ?? config.initialRemaining;
    if (_status == VerificationStatus.waiting && _remaining <= Duration.zero) {
      _status = VerificationStatus.expired;
    }
    _startTickerIfWaiting();
  }

  final TriageCase triageCase;
  final bool _enableTicker;

  Timer? _timer;
  late VerificationStatus _status;
  late Duration _remaining;
  int _previewRestartCount = 0;

  VerificationStatus get status => _status;
  Duration get remaining => _remaining;
  int get previewRestartCount => _previewRestartCount;
  OtpSessionConfig get config => triageCase.otpConfig;

  double get progressFraction {
    if (config.totalDuration.inSeconds <= 0) return 0.0;
    return (_remaining.inSeconds / config.totalDuration.inSeconds)
        .clamp(0.0, 1.0);
  }

  // ---------------------------------------------------------------- labels

  /// '4:12' — countdown text inside the ring.
  String get remainingLabel {
    final totalSeconds = remaining.inSeconds.clamp(0, 3599);
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  /// Status pill: Verify / Verified / Expired / Review.
  String get badgeLabel => switch (_status) {
        VerificationStatus.waiting => 'Verify',
        VerificationStatus.verified => 'Verified',
        VerificationStatus.expired => 'Expired',
        VerificationStatus.escalated => 'Review',
      };

  String get headline => switch (_status) {
        VerificationStatus.waiting => 'Waiting for the cardholder',
        VerificationStatus.verified => 'Cardholder verified',
        VerificationStatus.expired => 'Verification code expired',
        VerificationStatus.escalated => 'Escalated to review',
      };

  String get subtitle => switch (_status) {
        VerificationStatus.waiting => 'One-time code sent by SMS to the '
            'number on file',
        VerificationStatus.verified =>
          'Confirmed in local preview — no SMS backend is connected yet',
        VerificationStatus.expired =>
          'Preview timer ended; no cardholder response is available',
        VerificationStatus.escalated =>
          'Moved to manual review in local preview mode',
      };

  /// Shown under the status card so the preview is never mistaken for a
  /// real SMS round trip.
  String get previewNote => previewRestartCount > 0
      ? 'Local preview simulation · no SMS is actually sent '
          '(restarted $previewRestartCount×)'
      : 'Local preview simulation · no SMS is actually sent';

  /// 'Code sent · 5 min window' — window length from the case config.
  String get codeSentLabel =>
      'Code sent · ${config.totalDuration.inMinutes} min window';

  /// From CostPolicy: expected loss vs the cost of an OTP.
  String get costLineLabel => triageCase.costs.otpLineLabel;

  /// The four progress steps, states included.
  List<VerificationProgressStep> get steps {
    final step3State = switch (_status) {
      VerificationStatus.waiting => VerificationStepState.activeAmber,
      VerificationStatus.verified => VerificationStepState.completed,
      VerificationStatus.expired => VerificationStepState.activeRed,
      VerificationStatus.escalated => VerificationStepState.pending,
    };

    final step3Subtitle = switch (_status) {
      VerificationStatus.waiting => 'No reply yet from the number on file',
      VerificationStatus.verified => 'Cardholder approved in local preview',
      VerificationStatus.expired => 'Verification window expired',
      VerificationStatus.escalated => 'Skipped after manual escalation',
    };

    final step4State = switch (_status) {
      VerificationStatus.waiting => VerificationStepState.pending,
      VerificationStatus.verified => VerificationStepState.pending,
      VerificationStatus.expired => VerificationStepState.activeAmber,
      VerificationStatus.escalated => VerificationStepState.activeRed,
    };

    final step4Subtitle = switch (_status) {
      VerificationStatus.waiting => 'If the code expires or is wrong',
      VerificationStatus.verified => 'Not needed after confirmation',
      VerificationStatus.expired => 'Ready for analyst review',
      VerificationStatus.escalated => 'Queued for analyst review locally',
    };

    return [
      VerificationProgressStep(
        title: config.flaggedTitle,
        subtitle: config.flaggedSubtitle,
        state: VerificationStepState.completed,
      ),
      VerificationProgressStep(
        title: previewRestartCount > 0
            ? 'Code sent again ($previewRestartCount×)'
            : 'Code sent',
        subtitle: config.otpPreviewSubtitle,
        state: VerificationStepState.completed,
      ),
      VerificationProgressStep(
        title: 'Waiting for reply',
        subtitle: step3Subtitle,
        state: step3State,
      ),
      VerificationProgressStep(
        title: 'Escalate to review',
        subtitle: step4Subtitle,
        state: step4State,
      ),
    ];
  }

  // --------------------------------------------------------------- actions

  void _startTickerIfWaiting() {
    _timer?.cancel();
    if (!_enableTicker || _status != VerificationStatus.waiting) {
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remaining.inSeconds <= 1) {
        _timer?.cancel();
        _remaining = Duration.zero;
        _status = VerificationStatus.expired;
        notifyListeners();
        return;
      }
      _remaining -= const Duration(seconds: 1);
      notifyListeners();
    });
  }

  void restartPreview() {
    final resetDuration = config.initialRemaining > Duration.zero
        ? config.initialRemaining
        : config.totalDuration;
    _previewRestartCount += 1;
    _status = VerificationStatus.waiting;
    _remaining = resetDuration;
    _startTickerIfWaiting();
    notifyListeners();
  }

  void escalateNow() {
    _timer?.cancel();
    _status = VerificationStatus.escalated;
    notifyListeners();
  }

  void markVerified() {
    _timer?.cancel();
    _status = VerificationStatus.verified;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
