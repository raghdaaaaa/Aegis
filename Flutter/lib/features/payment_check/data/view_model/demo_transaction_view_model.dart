import 'package:flutter/foundation.dart';

import '../data_sources/demo_transaction_data_source.dart';
import '../models/demo_transaction_models.dart';

class DemoTransactionViewModel extends ChangeNotifier {
  DemoTransactionViewModel({DemoTransactionDataSource? dataSource})
      : _dataSource = dataSource ?? DemoTransactionDataSource();

  final DemoTransactionDataSource _dataSource;
  final List<DemoTransaction> _transactions = [];
  final Map<String, AnalystDecision> _decisions = {};

  List<DemoTransaction> get transactions => List.unmodifiable(_transactions);
  Map<String, AnalystDecision> get decisions => Map.unmodifiable(_decisions);
  AnalystDecision? decisionFor(String transactionId) =>
      _decisions[transactionId];
  DemoTransaction? selectedTransaction;
  bool isLoading = false;
  bool isSubmitting = false;
  bool isLoadingDecisions = false;
  bool hasMore = true;
  String? errorMessage;
  String? decisionErrorMessage;

  int _offset = 0;

  Future<void> loadTransactions() async {
    if (isLoading || !hasMore) return;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      const limit = 50;
      final items = await _dataSource.getTransactions(
        limit: limit,
        offset: _offset,
      );
      _transactions.addAll(items);
      _offset += items.length;
      hasMore = items.length == limit;
      if (selectedTransaction == null && _transactions.isNotEmpty) {
        selectedTransaction = _transactions.first;
      }
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void selectTransaction(String? id) {
    if (id == null) return;
    for (final transaction in _transactions) {
      if (transaction.id == id) {
        selectedTransaction = transaction;
        errorMessage = null;
        notifyListeners();
        return;
      }
    }
  }

  Future<void> loadDecisions() async {
    if (isLoadingDecisions) return;

    isLoadingDecisions = true;
    decisionErrorMessage = null;
    notifyListeners();

    try {
      const pageSize = 500;
      final loaded = <AnalystDecision>[];
      var offset = 0;
      while (true) {
        final page = await _dataSource.getDecisions(
          limit: pageSize,
          offset: offset,
        );
        loaded.addAll(page);
        if (page.length < pageSize) break;
        offset += page.length;
      }
      _decisions
        ..clear()
        ..addEntries(
          loaded.map(
            (decision) => MapEntry(decision.transactionId, decision),
          ),
        );
    } catch (error) {
      decisionErrorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoadingDecisions = false;
      notifyListeners();
    }
  }

  Future<DemoPrediction?> submit({
    required double amount,
    required String merchant,
    required String category,
    required DateTime dateTime,
  }) async {
    final selected = selectedTransaction;
    if (selected == null || isSubmitting) return null;

    isSubmitting = true;
    errorMessage = null;
    notifyListeners();

    try {
      return await _dataSource.predict(
        selected.id,
        amount: amount,
        merchant: merchant,
        category: category,
        dateTime: dateTime,
      );
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
      return null;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _dataSource.dispose();
    super.dispose();
  }
}
