import 'package:flutter/foundation.dart';

import '../models/activity_models.dart';

class ActivityViewModel extends ChangeNotifier {
  ActivityViewModel({
    List<ActivityTransactionItem> items = const [],
  }) : _items = List.unmodifiable(items);

  List<ActivityTransactionItem> _items;
  String _searchQuery = '';
  ActivityTab _selectedTab = ActivityTab.all;
  final Set<ActivityActionFilter> _selectedFilters = {};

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
}
