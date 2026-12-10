import 'package:flutter/foundation.dart';

import '../models/triage_models.dart';

/// Manages the currently supplied triage queue and its local review state.
class TriageQueueViewModel extends ChangeNotifier {
  TriageQueueViewModel({
    List<TriageCase>? cases,
    int initialIndex = 0,
    int? displayTotalCount,
  })  : _cases =
            List<TriageCase>.unmodifiable(cases ?? const <TriageCase>[]),
        _currentIndex = (cases ?? const <TriageCase>[]).isEmpty
            ? 0
            : initialIndex.clamp(
                0,
                (cases ?? const <TriageCase>[]).length,
              ),
        displayTotalCount =
            displayTotalCount ?? 0;

  List<TriageCase> _cases;
  int displayTotalCount;
  final List<TriageDecisionRecord> _history = [];

  int _currentIndex;

  List<TriageCase> get cases => _cases;
  int get currentIndex => _currentIndex;
  bool get isCompleted => _currentIndex >= _cases.length;
  bool get canUndo => _history.isNotEmpty;
  List<TriageDecisionRecord> get history => List.unmodifiable(_history);

  TriageCase? get currentCase => isCompleted ? null : _cases[_currentIndex];

  TriageDecisionRecord? get lastDecision =>
      _history.isEmpty ? null : _history.last;

  int get reviewedCount => _history.length;

  int countByDecision(TriageDecision decision) =>
      _history.where((record) => record.decision == decision).length;

  int get currentDisplayNumber {
    if (_cases.isEmpty) return 0;
    if (isCompleted) return _cases.length;
    return _currentIndex + 1;
  }

  double get progressFraction {
    if (_cases.isEmpty) return 0.0;
    if (isCompleted) return 1.0;
    return ((_currentIndex + 1) / _cases.length).clamp(0.12, 1.0);
  }

  void replaceCases(List<TriageCase> cases) {
    _cases = List<TriageCase>.unmodifiable(cases);
    _currentIndex = 0;
    _history.clear();
    displayTotalCount = cases.length;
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
}
