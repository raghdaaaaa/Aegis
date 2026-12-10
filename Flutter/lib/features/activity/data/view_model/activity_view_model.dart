import 'package:flutter/foundation.dart';

import '../../../payment_check/data/view_model/demo_transaction_view_model.dart';
import '../models/activity_models.dart';
import '../models/activity_transaction_mapper.dart';

class ActivityViewModel extends ChangeNotifier {
  ActivityViewModel({
    List<ActivityTransactionItem> items = const [],
  }) : _items = List.unmodifiable(items),
       _seededItems = items.isNotEmpty;

  List<ActivityTransactionItem> _items;
  String _searchQuery = '';
  ActivityTab _selectedTab = ActivityTab.all;
  final Set<ActivityActionFilter> _selectedFilters = {};
  DemoTransactionViewModel? _transactions;
  bool _seededItems;

  /// True while the bound source is loading transactions or decisions.
  bool isLoading = false;

  /// Load failure of the bound source, already formatted for display.
  String? errorMessage;

  /// Binds the transaction + decision source this screen renders and syncs
  /// the current state of that source into the list.
  void attach(DemoTransactionViewModel transactions) {
    if (identical(_transactions, transactions)) return;
    _transactions?.removeListener(_syncFromSource);
    _transactions = transactions;
    transactions.addListener(_syncFromSource);
    _syncFromSource();
  }

  /// Unbinds the source; the caller owns its disposal.
  void detach() {
    _transactions?.removeListener(_syncFromSource);
    _transactions = null;
  }

  /// First load of transactions and decision history.
  Future<void> load() async {
    final source = _transactions;
    if (source == null || isLoading) return;
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    await source.loadTransactions();
    await source.loadDecisions();
    isLoading = false;
    _syncFromSource();
  }

  /// Re-runs the load after a failure.
  Future<void> retry() => load();

  /// Refreshes the decision history, e.g. after returning from a screen that
  /// records a decision.
  Future<void> reloadDecisions() async {
    await _transactions?.loadDecisions();
    _syncFromSource();
  }

  /// Rebuilds the rows from the source: recorded decisions first (they carry
  /// their own display fields), then transactions nobody has decided yet.
  void _syncFromSource() {
    final source = _transactions;
    if (source == null) return;
    final decisions = source.decisions.values.toList();
    final sourceHasData =
        decisions.isNotEmpty || source.transactions.isNotEmpty;
    // Rows handed in by the caller stay on screen until the source has
    // something of its own to show.
    if (_seededItems && !sourceHasData) {
      errorMessage = source.errorMessage ?? source.decisionErrorMessage;
      isLoading = source.isLoading || source.isLoadingDecisions;
      notifyListeners();
      return;
    }
    _seededItems = false;
    final reviewedIds =
        decisions.map((decision) => decision.transactionId).toSet();
    _items = List.unmodifiable([
      ...decisions.map(activityItemFromDecision),
      ...source.transactions
          .where((transaction) => !reviewedIds.contains(transaction.id))
          .map(activityItemFromTransaction),
    ]);
    errorMessage = source.errorMessage ?? source.decisionErrorMessage;
    isLoading = source.isLoading || source.isLoadingDecisions;
    notifyListeners();
  }

  void replaceItems(List<ActivityTransactionItem> items) {
    _items = List.unmodifiable(items);
    notifyListeners();
  }

  String get searchQuery => _searchQuery;
  ActivityTab get selectedTab => _selectedTab;
  Set<ActivityActionFilter> get selectedFilters =>
      Set.unmodifiable(_selectedFilters);
  bool get hasActiveFilters => _selectedFilters.isNotEmpty;
  bool get hasItems => _items.isNotEmpty;

  /// Filtered rows grouped by day, newest day and newest row first.
  Map<String, List<ActivityTransactionItem>> get groupedItems {
    final query = _searchQuery.trim().toLowerCase();
    final filteredItems = _items.where((item) {
      final matchesQuery = query.isEmpty ||
          item.merchant.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query) ||
          item.id.toLowerCase().contains(query);
      final matchesTab = _selectedTab == ActivityTab.all ||
          item.action == _filterForTab(_selectedTab);
      final matchesSheet = _selectedFilters.isEmpty ||
          (item.action != null && _selectedFilters.contains(item.action));
      return matchesQuery && matchesTab && matchesSheet;
    }).toList()
      ..sort((a, b) {
        final aMoment = a.sortMoment;
        final bMoment = b.sortMoment;
        if (aMoment == null && bMoment == null) return 0;
        if (aMoment == null) return 1;
        if (bMoment == null) return -1;
        return bMoment.compareTo(aMoment);
      });

    final grouped = <String, List<ActivityTransactionItem>>{};
    for (final item in filteredItems) {
      grouped.putIfAbsent(item.dateGroup, () => []).add(item);
    }
    return grouped;
  }

  ActivityActionFilter? _filterForTab(ActivityTab tab) {
    return switch (tab) {
      ActivityTab.all => null,
      ActivityTab.review => ActivityActionFilter.review,
      ActivityTab.verify => ActivityActionFilter.verify,
      ActivityTab.allowed => ActivityActionFilter.allowed,
    };
  }

  void setSearchQuery(String value) {
    if (_searchQuery == value) return;
    _searchQuery = value;
    notifyListeners();
  }

  void selectTab(ActivityTab tab) {
    _selectedTab = tab;
    _selectedFilters.clear();
    notifyListeners();
  }

  void toggleFilter(ActivityActionFilter filter) {
    _selectedTab = ActivityTab.all;
    if (!_selectedFilters.add(filter)) {
      _selectedFilters.remove(filter);
    }
    notifyListeners();
  }

  void resetFilters() {
    _selectedTab = ActivityTab.all;
    _selectedFilters.clear();
    notifyListeners();
  }

  void clearAll() {
    _searchQuery = '';
    resetFilters();
  }

  @override
  void dispose() {
    detach();
    super.dispose();
  }
}
