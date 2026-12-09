import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data_sources/triage_sample_data_source.dart';
import '../models/triage_models.dart';

/// Client-side ViewModel managing OTP countdown, expiration, resend, and
/// escalation states for a verification session.
class VerificationViewModel extends ChangeNotifier {
  VerificationViewModel({
    TriageCase? triageCase,
    VerificationStatus? initialStatus,
    Duration? initialRemaining,
    bool enableTicker = true,
  })  : triageCase =
            triageCase ?? TriageSampleDataSource.verificationSampleCase,
        _enableTicker = enableTicker {
    final config = this.triageCase.otpConfig;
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
  int _resendCount = 0;

  VerificationStatus get status => _status;
  Duration get remaining => _remaining;
  int get resendCount => _resendCount;
  OtpSessionConfig get config => triageCase.otpConfig;

  double get progressFraction {
    if (config.totalDuration.inSeconds <= 0) return 0.0;
    return (_remaining.inSeconds / config.totalDuration.inSeconds)
        .clamp(0.0, 1.0);
  }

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

  void resendCode() {
    final resetDuration = config.initialRemaining > Duration.zero
        ? config.initialRemaining
        : config.totalDuration;
    _resendCount += 1;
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
