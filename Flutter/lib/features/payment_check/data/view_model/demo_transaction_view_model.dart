import 'package:flutter/foundation.dart';

import '../data_sources/demo_transaction_data_source.dart';
import '../models/demo_transaction_models.dart';

class DemoTransactionViewModel extends ChangeNotifier {
  DemoTransactionViewModel({DemoTransactionDataSource? dataSource})
      : _dataSource = dataSource ?? DemoTransactionDataSource();

  final DemoTransactionDataSource _dataSource;
  final List<DemoTransaction> _transactions = [];

  List<DemoTransaction> get transactions => List.unmodifiable(_transactions);
  DemoTransaction? selectedTransaction;
  bool isLoading = false;
  bool isSubmitting = false;
  bool hasMore = true;
  String? errorMessage;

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

  Future<DemoPrediction?> submit() async {
    final selected = selectedTransaction;
    if (selected == null || isSubmitting) return null;

    isSubmitting = true;
    errorMessage = null;
    notifyListeners();

    try {
      return await _dataSource.predict(selected.id);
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
