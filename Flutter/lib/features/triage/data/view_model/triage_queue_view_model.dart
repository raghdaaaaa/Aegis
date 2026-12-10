import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'package:aegis/core/utils/number_format.dart';

import '../data_sources/triage_queue_data_source.dart';
import '../models/triage_models.dart';

/// Owns the triage queue: loading pages from the API, recording decisions,
/// undoing them, and exposing display-ready labels for the widgets.
class TriageQueueViewModel extends ChangeNotifier {
  TriageQueueViewModel({
    List<TriageCase>? cases,
    int initialIndex = 0,
    int? displayTotalCount,
    TriageQueueDataSource? dataSource,
    int pageSize = 30,
  })  : _dataSource = dataSource,
        _pageSize = pageSize,
        _cases = List<TriageCase>.unmodifiable(cases ?? const <TriageCase>[]),
        _currentIndex = (cases ?? const <TriageCase>[]).isEmpty
            ? 0
            : initialIndex.clamp(
                0,
                (cases ?? const <TriageCase>[]).length,
              ),
        displayTotalCount = displayTotalCount ??
            math.max((cases ?? const <TriageCase>[]).length, 0),
        _hasMore = dataSource != null,
        _isLoading = dataSource != null && (cases?.isEmpty ?? true);

  final TriageQueueDataSource? _dataSource;
  final int _pageSize;

  List<TriageCase> _cases;
  int displayTotalCount;
  final List<TriageDecisionRecord> _history = [];

  int _currentIndex;
  bool _isLoading;
  bool _isLoadingMore = false;
  bool _hasMore;
  int _scanOffset = 0;
  String? _loadError;

  List<TriageCase> get cases => _cases;
  int get currentIndex => _currentIndex;
  bool get isCompleted => _currentIndex >= _cases.length;
  bool get canUndo => _history.isNotEmpty;
  List<TriageDecisionRecord> get history => List.unmodifiable(_history);

  TriageCase? get currentCase => isCompleted ? null : _cases[_currentIndex];

  TriageDecisionRecord? get lastDecision =>
      _history.isEmpty ? null : _history.last;

  int get reviewedCount => _history.length;

  /// True when the view model should fetch its first page on creation.
  bool get autoLoads => _dataSource != null && _cases.isEmpty;

  /// Cases are available (used by the completed-queue summary card).
  bool get hasCases => _cases.isNotEmpty;

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String? get loadError => _loadError;

  int countByDecision(TriageDecision decision) =>
      _history.where((record) => record.decision == decision).length;

  int get currentDisplayNumber {
    if (_cases.isEmpty) return 0;
    if (isCompleted) return _cases.length;
    return _currentIndex + 1;
  }

  double get progressFraction {
    if (_cases.isEmpty || displayTotalCount <= 0) return 0.0;
    if (isCompleted) return 1.0;
    return (currentDisplayNumber / displayTotalCount).clamp(0.12, 1.0);
  }

  // ---------------------------------------------------------------- labels

  /// 'Case 3 of 1,978' — N from the loaded queue, M from the API queue count.
  String get caseProgressLabel =>
      'Case $currentDisplayNumber of ${formatGroupedInt(displayTotalCount)}';

  /// Cases still to review after the most recent decision.
  int get remainingCasesCount =>
      (displayTotalCount - reviewedCount).clamp(0, displayTotalCount);

  /// 'Next case · 12 left'.
  String get nextCaseLabel =>
      'Next case · ${formatGroupedInt(remainingCasesCount)} left';

  String get completionPillLabel => _cases.isEmpty
      ? 'No flagged transactions'
      : 'API queue reviewed';

  String get completionTitle =>
      _cases.isEmpty ? 'No cases available' : 'Queue reviewed';

  String get completionMessage => _cases.isEmpty
      ? 'No transactions in the current API batch were flagged by the model.'
      : 'All ${formatGroupedInt(_cases.length)} flagged transactions in this '
          'queue have been reviewed. Your decisions are saved by the backend.';

  String get legitCountLabel => formatGroupedInt(countByDecision(TriageDecision.legit));

  String get fraudCountLabel => formatGroupedInt(countByDecision(TriageDecision.fraud));

  String get otpCountLabel => formatGroupedInt(
        countByDecision(TriageDecision.otpSent) +
            countByDecision(TriageDecision.escalated),
      );

  // --------------------------------------------------------------- loading

  /// Fetches the first page. No-op when there is no data source (tests inject
  /// a queue directly).
  Future<void> load() async {
    final source = _dataSource;
    if (source == null) return;
    _isLoading = true;
    _loadError = null;
    _hasMore = true;
    _scanOffset = 0;
    notifyListeners();
    try {
      final page = await source.getFlaggedCasePage(limit: _pageSize);
      _scanOffset = page.scanOffset;
      _hasMore = page.hasMore;
      _isLoading = false;
      replaceCases(page.cases, queueCount: page.queueCount);
      await _maybeLoadMore();
    } catch (error) {
      _isLoading = false;
      _loadError = messageFor(error);
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    final source = _dataSource;
    if (source == null || _isLoadingMore || !_hasMore) return;
    _isLoadingMore = true;
    notifyListeners();
    try {
      final page = await source.getFlaggedCasePage(
        limit: _pageSize,
        scanOffset: _scanOffset,
      );
      _scanOffset = page.scanOffset;
      _hasMore = page.hasMore;
      appendCases(page.cases);
    } catch (error) {
      _loadError = messageFor(error);
      _hasMore = false;
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
    if (isCompleted && _hasMore) await loadMore();
  }

  Future<void> _maybeLoadMore() async {
    if (_dataSource == null || !_hasMore || _isLoadingMore) return;
    if (!isCompleted) return;
    await loadMore();
  }

  // ------------------------------------------------------------- decisions

  /// Records the decision for the current case.
  /// Returns the error message (null on success) and whether the queue
  /// actually advanced.
  Future<({String? error, bool applied})> decide(TriageDecision decision) async {
    final active = currentCase;
    if (active == null) return (error: null, applied: false);
    return decideIfActive(active.id, decision);
  }

  /// Records the decision for [caseId] and advances when it is still the
  /// current case. Nothing advances when the API call fails.
  Future<({String? error, bool applied})> decideIfActive(
    String caseId,
    TriageDecision decision,
  ) async {
    final persistError = await _persist(caseId, decision);
    if (persistError != null) return (error: persistError, applied: false);
    final applied = applyDecisionIfActive(caseId, decision);
    if (applied) await _maybeLoadMore();
    return (error: null, applied: applied);
  }

  /// Deletes the last decision from the API and steps back to that case.
  /// Returns an error message or null on success.
  Future<String?> undo() async {
    final previous = lastDecision;
    if (previous == null) return null;
    final source = _dataSource;
    if (source != null) {
      try {
        await source.deleteDecision(previous.triageCase.id);
      } catch (error) {
        return messageFor(error);
      }
    }
    undoLast();
    return null;
  }

  Future<String?> _persist(String caseId, TriageDecision decision) async {
    final source = _dataSource;
    if (source == null) return null;
    try {
      await source.recordDecision(caseId, decision);
      return null;
    } catch (error) {
      return messageFor(error);
    }
  }

  // ---------------------------------------------------------- queue mutation

  void replaceCases(List<TriageCase> cases, {int? queueCount}) {
    _cases = List<TriageCase>.unmodifiable(cases);
    _currentIndex = 0;
    _history.clear();
    displayTotalCount = math.max(cases.length, queueCount ?? 0);
    notifyListeners();
  }

  void appendCases(List<TriageCase> cases) {
    final existingIds = _cases.map((item) => item.id).toSet();
    final newCases = cases
        .where((item) => existingIds.add(item.id))
        .toList(growable: false);
    if (newCases.isEmpty) return;
    _cases = List<TriageCase>.unmodifiable([..._cases, ...newCases]);
    displayTotalCount = _cases.length;
    notifyListeners();
  }

  void applyDecision(TriageDecision decision) {
    final active = currentCase;
    if (active == null) return;
    _history.add(
      TriageDecisionRecord(
        index: _currentIndex,
        triageCase: active,
        decision: decision,
      ),
    );
    _currentIndex += 1;
    notifyListeners();
  }

  bool applyDecisionIfActive(String caseId, TriageDecision decision) {
    final active = currentCase;
    if (active == null || active.id != caseId) return false;
    applyDecision(decision);
    return true;
  }

  TriageDecisionRecord? undoLast() {
    if (_history.isEmpty) return null;
    final previous = _history.removeLast();
    _currentIndex = previous.index;
    notifyListeners();
    return previous;
  }

  void reset() {
    _history.clear();
    _currentIndex = 0;
    notifyListeners();
  }

  /// Strips the 'Exception: ' prefix the API client wraps errors in.
  static String messageFor(Object error) =>
      error.toString().replaceFirst('Exception: ', '');
}
