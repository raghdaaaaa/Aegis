import 'package:flutter/foundation.dart';

import '../data_sources/activity_sample_data_source.dart';
import '../models/activity_models.dart';

/// Manages search, tab, and filter bottom-sheet state for Activity items.
class ActivityViewModel extends ChangeNotifier {
  ActivityViewModel({
    List<ActivityTransactionItem>? items,
  }) : _items = List<ActivityTransactionItem>.unmodifiable(
          items ?? ActivitySampleDataSource.items,
        );

  final List<ActivityTransactionItem> _items;

  String _searchQuery = '';
  ActivityTab _selectedTab = ActivityTab.all;
  final Set<ActivityActionFilter> _sheetFilters = {};

  String get searchQuery => _searchQuery;
  ActivityTab get selectedTab => _selectedTab;
  Set<ActivityActionFilter> get selectedSheetFilters =>
      Set<ActivityActionFilter>.unmodifiable(_sheetFilters);
  bool get hasActiveSheetFilters => _sheetFilters.isNotEmpty;

  List<ActivityTransactionItem> get filteredItems {
    final normalizedQuery = _searchQuery.trim().toLowerCase();

    return _items.where((item) {
      if (!_matchesActionFilter(item)) return false;
      if (normalizedQuery.isEmpty) return true;

      return item.displayMerchant.toLowerCase().contains(normalizedQuery) ||
          item.triageCase.merchant.toLowerCase().contains(normalizedQuery) ||
          item.triageCase.category.toLowerCase().contains(normalizedQuery) ||
          item.triageCase.id.toLowerCase().contains(normalizedQuery);
    }).toList();
  }

  Map<String, List<ActivityTransactionItem>> get groupedItems {
    final grouped = <String, List<ActivityTransactionItem>>{};
    for (final item in filteredItems) {
      grouped.putIfAbsent(item.dateGroup, () => []).add(item);
    }
    return grouped;
  }

  bool _matchesActionFilter(ActivityTransactionItem item) {
    if (_selectedTab == ActivityTab.all) {
      if (_sheetFilters.isEmpty) return true;
      return item.actionFilter != null &&
          _sheetFilters.contains(item.actionFilter);
    }

    final tabFilter = switch (_selectedTab) {
      ActivityTab.all => null,
      ActivityTab.review => ActivityActionFilter.review,
      ActivityTab.verify => ActivityActionFilter.verify,
      ActivityTab.allowed => ActivityActionFilter.allowed,
    };
    return item.actionFilter == tabFilter;
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void selectTab(ActivityTab tab) {
    if (_selectedTab == tab && _sheetFilters.isEmpty) return;
    _selectedTab = tab;
    _sheetFilters.clear();
    notifyListeners();
  }

  void toggleSheetFilter(ActivityActionFilter filter) {
    _selectedTab = ActivityTab.all;
    if (!_sheetFilters.add(filter)) {
      _sheetFilters.remove(filter);
    }
    notifyListeners();
  }

  void resetSheetFilters() {
    if (_sheetFilters.isEmpty && _selectedTab == ActivityTab.all) return;
    _sheetFilters.clear();
    _selectedTab = ActivityTab.all;
    notifyListeners();
  }

  void clearAllFilters() {
    _searchQuery = '';
    _selectedTab = ActivityTab.all;
    _sheetFilters.clear();
    notifyListeners();
  }
}
