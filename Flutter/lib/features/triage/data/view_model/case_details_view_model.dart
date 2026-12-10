import 'package:flutter/foundation.dart';

import '../models/triage_models.dart';

/// Holds the Case details screen state: the selected tab and the labels the
/// header renders. Content itself comes from the supplied [TriageCase].
class CaseDetailsViewModel extends ChangeNotifier {
  CaseDetailsViewModel({
    required this.triageCase,
    CaseDetailsTab initialTab = CaseDetailsTab.why,
  }) : _selectedTab = initialTab;

  final TriageCase triageCase;
  CaseDetailsTab _selectedTab;

  CaseDetailsTab get selectedTab => _selectedTab;

  bool get isHistoryTab => _selectedTab == CaseDetailsTab.cardHistory;

  /// 'Case 108301' on the case tabs, 'Card ••4410' on the history tab.
  String get title =>
      isHistoryTab ? triageCase.cardTitleLabel : triageCase.caseTitleLabel;

  /// Right-hand status pill; hidden on the card history tab.
  String? get statusLabel => isHistoryTab ? null : triageCase.statusLabel;

  void selectTab(CaseDetailsTab tab) {
    if (tab == _selectedTab) return;
    _selectedTab = tab;
    notifyListeners();
  }
}
