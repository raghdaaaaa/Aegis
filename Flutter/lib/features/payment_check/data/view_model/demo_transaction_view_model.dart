import 'package:flutter/foundation.dart';
import 'package:aegis/core/utils/number_format.dart';

import '../../../triage/data/models/cost_policy.dart';
import '../data_sources/demo_transaction_data_source.dart';
import '../models/demo_transaction_models.dart';

class DemoTransactionViewModel extends ChangeNotifier {
  DemoTransactionViewModel({DemoTransactionDataSource? dataSource})
      : _dataSource = dataSource ?? DemoTransactionDataSource();

  /// Category values accepted by `/demo/predict` and offered by the
  /// check-a-payment form.
  static const categories = [
    'shopping_net',
    'shopping_pos',
    'grocery_pos',
    'grocery_net',
    'misc_net',
    'misc_pos',
    'entertainment',
    'health_fitness',
    'gas_transport',
    'home',
    'kids_pets',
    'personal_care',
    'food_dining',
    'travel',
  ];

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

  // Check-a-payment form state. The screen only mirrors these values into its
  // controllers; parsing, validation and formatting happen here.
  String amountText = '';
  String merchantText = '';
  String? category = categories.first;
  DateTime? selectedDate;
  String dateLabel = '';
  String? formErrorMessage;

  /// Distance of the last decision, e.g. '118 km'. Null until the backend
  /// returns a `card_summary` with a distance, so the chip stays hidden.
  String? distanceChipLabel;

  DemoPrediction? lastPrediction;
  String? _syncedTransactionId;

  // Decision result screen state.
  CostBreakdown? costs;
  AnalystDecision? savedDecision;
  bool isSavingDecision = false;
  String? decisionSaveError;

  // Decision screen labels, derived from [lastPrediction] so the screen never
  // formats a number or builds a label itself.
  bool get riskIsHigh => lastPrediction?.isFraud ?? false;

  String? get riskBadgeLabel {
    final prediction = lastPrediction;
    if (prediction == null) return null;
    return prediction.isFraud ? 'HIGH RISK' : 'LOW RISK';
  }

  String? get riskHeadline {
    final prediction = lastPrediction;
    if (prediction == null) return null;
    return prediction.isFraud
        ? 'Potential fraud detected'
        : 'No fraud detected';
  }

  String? get amountLabel {
    final prediction = lastPrediction;
    if (prediction == null) return null;
    return '\$ ${prediction.transaction.amount.toStringAsFixed(2)}';
  }

  String? get merchantLabel =>
      lastPrediction?.transaction.merchant
          .replaceFirst(RegExp(r'^fraud_'), '');

  String? get transactionCaptionLabel {
    final prediction = lastPrediction;
    if (prediction == null) return null;
    return prediction.transaction.category;
  }

  List<({String label, String value})> get decisionMetricRows {
    final prediction = lastPrediction;
    if (prediction == null) return const [];
    return [
      (label: 'Fraud probability', value: _percent(prediction.rawProbability)),
      (label: 'Decision threshold', value: _percent(prediction.threshold)),
      (
        label: 'Selected model',
        value: prediction.selectedSystem.toUpperCase(),
      ),
    ];
  }

  String? get recommendationLabel {
    final breakdown = costs;
    if (breakdown == null) return null;
    return switch (breakdown.recommendedAction) {
      CostAction.review => 'Send to review',
      CostAction.verify => 'Send OTP',
      CostAction.allow => 'Allow',
    };
  }

  String? get recommendationCostLine {
    final breakdown = costs;
    if (breakdown == null) return null;
    final selected = breakdown.rows.firstWhere(
      (row) => row.action == breakdown.recommendedAction,
    );
    return switch (breakdown.recommendedAction) {
      CostAction.review => 'Costs ${formatMoney(CostPolicy.costReview)} instead of an expected ${breakdown.expectedLossLabel} loss if allowed.',
      CostAction.verify => 'Costs about ${selected.priceLabel} instead of an expected ${breakdown.expectedLossLabel} loss if allowed.',
      CostAction.allow => 'No action needed. Expected loss is ${breakdown.expectedLossLabel}.',
    };
  }

  String? get riskFrequencyLabel {
    final prediction = lastPrediction;
    if (prediction == null) return null;
    return '${(prediction.calibratedHybridProbability * 100).round()} in 100';
  }

  String? get mainReasonLabel {
    final prediction = lastPrediction;
    if (prediction == null) return null;
    final summary = prediction.cardSummary;
    final ratio = summary?.amountRatio == null
        ? '—'
        : '${summary!.amountRatio!.toStringAsFixed(1)}x card average';
    final distance = summary?.distanceKm == null
        ? '—'
        : '${summary!.distanceKm!.toStringAsFixed(1)} km';
    final start = summary?.usualHourStart;
    final end = summary?.usualHourEnd;
    final hour = start != null && end != null
        ? '${start.round().toString().padLeft(2, '0')}:00–${end.round().toString().padLeft(2, '0')}:00 usual'
        : '—';
    return 'Main reason: amount $ratio · distance $distance · hour $hour.';
  }

  List<({String label, String value, bool isHighRisk})> get decisionScoreRows {
    final prediction = lastPrediction;
    if (prediction == null) return const [];
    return [
      (
        label: 'Known-pattern model',
        value: prediction.calibratedSupervisedProbability.toStringAsFixed(2),
        isHighRisk: prediction.calibratedSupervisedProbability >= 0.5,
      ),
      (
        label: 'Unusual-for-card model',
        value: prediction.calibratedAnomalyProbability.toStringAsFixed(2),
        isHighRisk: prediction.calibratedAnomalyProbability >= 0.5,
      ),
    ];
  }

  static String _percent(double value) =>
      '${(value * 100).toStringAsFixed(2)}%';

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
        syncFormFromSelection();
      }
    } catch (error) {
      errorMessage = _messageOf(error);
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
        syncFormFromSelection();
        notifyListeners();
        return;
      }
    }
  }

  /// Copies the selected benchmark transaction into the form fields. It runs
  /// once per transaction so later edits by the analyst are not overwritten.
  void syncFormFromSelection() {
    final transaction = selectedTransaction;
    if (transaction == null || _syncedTransactionId == transaction.id) return;
    _syncedTransactionId = transaction.id;
    amountText = transaction.amount.toStringAsFixed(2);
    merchantText = transaction.merchant.replaceFirst('fraud_', '');
    category = categories.contains(transaction.category)
        ? transaction.category
        : categories.first;
    selectedDate = transaction.dateTime;
    dateLabel = _formatDate(transaction.dateTime);
    // A distance belongs to a specific decision, not to a card selection.
    distanceChipLabel = null;
    notifyListeners();
  }

  void setAmount(String value) => amountText = value;

  void setMerchant(String value) => merchantText = value;

  void setCategory(String? value) {
    if (value == null || value == category) return;
    category = value;
    notifyListeners();
  }

  /// Date the "When" picker opens on.
  DateTime get initialPickDate => selectedDate ?? DateTime.now();

  /// Applies a picked calendar day, keeping the time of the current value.
  void setDate(DateTime picked) {
    final base = selectedDate ?? DateTime.now();
    selectedDate = DateTime(
      picked.year,
      picked.month,
      picked.day,
      base.hour,
      base.minute,
    );
    dateLabel = _formatDate(selectedDate!);
    notifyListeners();
  }

  /// Validates the form, asks the backend for a decision and keeps the result
  /// for the decision screen. Returns false with [formErrorMessage] set when
  /// the form is incomplete or the request failed.
  Future<bool> submitDecision() async {
    final selected = selectedTransaction;
    final amount = double.tryParse(amountText.trim());
    final merchant = merchantText.trim();
    if (selected == null ||
        amount == null ||
        amount <= 0 ||
        merchant.isEmpty ||
        category == null ||
        selectedDate == null) {
      formErrorMessage = 'Enter a valid amount and merchant.';
      notifyListeners();
      return false;
    }

    isSubmitting = true;
    formErrorMessage = null;
    notifyListeners();

    try {
      final prediction = await _dataSource.predict(
        selected.id,
        amount: amount,
        merchant: merchant,
        category: category!,
        dateTime: selectedDate!,
      );
      showPrediction(prediction);
      distanceChipLabel = _distanceLabel(prediction);
      return true;
    } catch (error) {
      formErrorMessage = _messageOf(error);
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  /// Keeps a prediction for the decision screen and derives its CostPolicy
  /// comparison (recommended action and the three action costs).
  void showPrediction(DemoPrediction result) {
    lastPrediction = result;
    costs = CostPolicy.evaluate(
      probability: result.calibratedHybridProbability
          .clamp(0.0, 1.0)
          .toDouble(),
      amount: result.transaction.amount,
    );
    notifyListeners();
  }

  /// Loads the analyst decision already stored for [transactionId], if any.
  Future<void> loadDecisionFor(String transactionId) async {
    try {
      savedDecision = await _dataSource.getDecision(transactionId);
    } catch (_) {
      // The model result stays usable when the decision lookup fails.
      savedDecision = null;
    }
    notifyListeners();
  }

  /// Records the analyst decision through `POST /api/decisions`. Returns false
  /// with [decisionSaveError] set when the backend rejects the request.
  Future<bool> recordDecisionFor(
    String transactionId,
    String decision,
  ) async {
    isSavingDecision = true;
    decisionSaveError = null;
    notifyListeners();
    try {
      savedDecision = await _dataSource.recordDecision(
        transactionId: transactionId,
        decision: decision,
      );
      return true;
    } catch (error) {
      decisionSaveError = _messageOf(error);
      return false;
    } finally {
      isSavingDecision = false;
      notifyListeners();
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
      decisionErrorMessage = _messageOf(error);
    } finally {
      isLoadingDecisions = false;
      notifyListeners();
    }
  }

  String? _distanceLabel(DemoPrediction prediction) {
    final distance = prediction.cardSummary?.distanceKm;
    return distance == null ? null : '${distance.toStringAsFixed(0)} km';
  }

  String _messageOf(Object error) =>
      error.toString().replaceFirst('Exception: ', '');

  String _formatDate(DateTime value) {
    final local = value.toLocal();
    String two(int number) => number.toString().padLeft(2, '0');
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${two(local.day)} ${months[local.month - 1]} ${local.year}, '
        '${two(local.hour)}:${two(local.minute)}';
  }

  @override
  void dispose() {
    _dataSource.dispose();
    super.dispose();
  }
}
