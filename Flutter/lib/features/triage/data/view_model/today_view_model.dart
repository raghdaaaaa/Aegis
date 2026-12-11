import 'package:flutter/foundation.dart';
import 'package:aegis/core/utils/number_format.dart';

import '../data_sources/triage_queue_data_source.dart';
import '../models/triage_models.dart';

enum TodayStatus { loading, loaded, error }

/// Loads the /api/dashboard snapshot for the Today screen and exposes
/// display-ready labels so widgets never format or parse anything.
class TodayViewModel extends ChangeNotifier {
  TodayViewModel({TriageQueueDataSource? dataSource})
      : _dataSource = dataSource ?? TriageQueueDataSource(),
        _ownsDataSource = dataSource == null;

  static const _dash = '—';

  final TriageQueueDataSource _dataSource;
  final bool _ownsDataSource;

  TodayStatus _status = TodayStatus.loading;
  TodayDashboardSnapshot? _snapshot;
  String? _errorMessage;

  TodayStatus get status => _status;
  TodayDashboardSnapshot? get snapshot => _snapshot;
  String? get errorMessage => _errorMessage;

  /// Shared queue data source, forwarded to the triage flow opened from Today
  /// so both screens read and write the same review state.
  TriageQueueDataSource get triageDataSource => _dataSource;

  String get queueCountLabel => _countLabel(_snapshot?.queueCount);

  String get recallLabel {
    final recall = _snapshot?.recall;
    if (recall == null) return _dash;
    return '${(recall * 100).toStringAsFixed(1)}%';
  }

  String get reviewedLabel => _countLabel(_snapshot?.reviewedCount);

  String get otpLabel => _countLabel(_snapshot?.otpSentCount);

  // ------------------------------------------------------------- display labels

  static const _weekdays = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// e.g. 'Tuesday, 10 Dec 2026'.
  String get dateLabel {
    final now = DateTime.now();
    return '${_weekdays[now.weekday - 1]}, ${now.day} '
        '${_months[now.month - 1]} ${now.year}';
  }

  String get greetingLabel {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  /// Up to two initials from a display name or email; '—' when empty.
  String initialsLabel(String source) {
    final words = source
        .trim()
        .split(RegExp(r'[^A-Za-z0-9]+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) return _dash;
    if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
    return (words.first.substring(0, 1) + words[1].substring(0, 1))
        .toUpperCase();
  }

  /// Caption under the attention list: the largest expected loss first.
  String get expectedLossLabel {
    final entries = _snapshot?.attentionEntries ?? const [];
    final top = entries.isEmpty ? _dash : entries.first.atRiskLabel;
    return 'Highest first: $top expected loss on one card';
  }

  static String _countLabel(int? value) => value?.toString() ?? _dash;

  Future<void> load() async {
    _status = TodayStatus.loading;
    _errorMessage = null;
    notifyListeners();
    await _refresh();
  }

  /// Reload without flashing the loading state (used after decisions).
  Future<void> refresh() => _refresh();

  /// Records an analyst decision; returns an error message or null on success.
  Future<String?> recordDecision(
    String transactionId,
    TriageDecision decision,
  ) async {
    try {
      await _dataSource.recordDecision(transactionId, decision);
      await _refresh();
      return null;
    } catch (error) {
      return error.toString().replaceFirst('Exception: ', '');
    }
  }

  Future<void> _refresh() async {
    try {
      _snapshot = await _dataSource.getDashboard();
      _errorMessage = null;
      _status = TodayStatus.loaded;
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      _status = TodayStatus.error;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    if (_ownsDataSource) _dataSource.dispose();
    super.dispose();
  }
}
