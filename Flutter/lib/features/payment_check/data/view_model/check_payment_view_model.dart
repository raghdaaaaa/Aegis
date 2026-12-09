import 'package:flutter/foundation.dart';

import '../data_sources/check_payment_sample_data_source.dart';
import '../models/check_payment_models.dart';

typedef CheckPaymentSubmitHandler = Future<void> Function(
  CheckPaymentDraft draft,
);

/// Manages editable fields, validation, loading, and isolated submission state
/// for Check a Payment.
class CheckPaymentViewModel extends ChangeNotifier {
  CheckPaymentViewModel({
    CheckPaymentDraft? initialDraft,
    CheckPaymentSubmitHandler? onSubmit,
  }) : _onSubmit = onSubmit {
    final seed = initialDraft ?? CheckPaymentSampleDataSource.initialDraft;
    _amountText = seed.amountText;
    _merchant = seed.merchant;
    _category = seed.category;
    _cardDisplay = seed.cardDisplay;
    _whenText = seed.whenText;
    _locationText = seed.locationText;
    _distanceLabel = seed.distanceLabel;
  }

  final CheckPaymentSubmitHandler? _onSubmit;

  late String _amountText;
  late String _merchant;
  late String _category;
  late String _cardDisplay;
  late String _whenText;
  late String _locationText;
  late String _distanceLabel;

  bool _isSubmitting = false;
  String? _amountError;
  String? _merchantError;
  String? _categoryError;
  String? _cardError;
  String? _whenError;
  String? _locationError;
  String? _submissionError;

  String get amountText => _amountText;
  String get merchant => _merchant;
  String get category => _category;
  String get cardDisplay => _cardDisplay;
  String get whenText => _whenText;
  String get locationText => _locationText;
  String get distanceLabel => _distanceLabel;

  bool get isSubmitting => _isSubmitting;
  String? get amountError => _amountError;
  String? get merchantError => _merchantError;
  String? get categoryError => _categoryError;
  String? get cardError => _cardError;
  String? get whenError => _whenError;
  String? get locationError => _locationError;
  String? get submissionError => _submissionError;

  CheckPaymentDraft get draft => CheckPaymentDraft(
        amountText: _amountText,
        merchant: _merchant,
        category: _category,
        cardDisplay: _cardDisplay,
        whenText: _whenText,
        locationText: _locationText,
        distanceLabel: _distanceLabel,
      );

  void setAmountText(String value) {
    _amountText = value;
    if (_amountError != null || _submissionError != null) {
      _amountError = null;
      _submissionError = null;
      notifyListeners();
    }
  }

  void setMerchant(String value) {
    _merchant = value;
    if (_merchantError != null || _submissionError != null) {
      _merchantError = null;
      _submissionError = null;
      notifyListeners();
    }
  }

  void setCategory(String value) {
    _category = value;
    _categoryError = null;
    _submissionError = null;
    notifyListeners();
  }

  void setCardDisplay(String value) {
    _cardDisplay = value;
    if (_cardError != null || _submissionError != null) {
      _cardError = null;
      _submissionError = null;
      notifyListeners();
    }
  }

  void setWhenText(String value) {
    _whenText = value;
    if (_whenError != null || _submissionError != null) {
      _whenError = null;
      _submissionError = null;
      notifyListeners();
    }
  }

  void setLocationText(String value) {
    _locationText = value;
    if (_locationError != null || _submissionError != null) {
      _locationError = null;
      _submissionError = null;
      notifyListeners();
    }
  }

  bool validate() {
    _amountError = _validateAmount(_amountText);
    _merchantError =
        _merchant.trim().isEmpty ? 'Merchant name is required' : null;
    _categoryError = _category.trim().isEmpty ? 'Select a category' : null;
    _cardError =
        _cardDisplay.trim().isEmpty ? 'Card number is required' : null;
    _whenError = _whenText.trim().isEmpty ? 'Date and time are required' : null;
    _locationError = _validateLocation(_locationText);

    final isValid = _amountError == null &&
        _merchantError == null &&
        _categoryError == null &&
        _cardError == null &&
        _whenError == null &&
        _locationError == null;

    notifyListeners();
    return isValid;
  }

  Future<void> submit() async {
    _submissionError = null;
    if (!validate()) return;

    _isSubmitting = true;
    notifyListeners();

    try {
      final customHandler = _onSubmit;
      if (customHandler != null) {
        await customHandler(draft);
      } else {
        await Future<void>.value();
        // The current backend POST /predict endpoint requires full cc_num,
        // cardholder lat/long, city_pop, dob, and explicit card_history.
        _submissionError =
            'Decision lookup is not connected to the API yet. The current /predict endpoint requires full cardholder coordinates, DOB, and explicit card history.';
      }
    } catch (error) {
      _submissionError = error.toString();
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  String? _validateAmount(String raw) {
    final cleaned = raw.replaceAll('\$', '').replaceAll(',', '').trim();
    if (cleaned.isEmpty) {
      return 'Amount is required';
    }
    final parsed = double.tryParse(cleaned);
    if (parsed == null || !parsed.isFinite || parsed <= 0) {
      return 'Enter a valid amount greater than 0';
    }
    return null;
  }

  String? _validateLocation(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return 'Merchant location is required';
    }
    final parts = trimmed.split(',');
    if (parts.length != 2) {
      return 'Enter coordinates as latitude, longitude';
    }
    final lat = double.tryParse(parts[0].trim());
    final lng = double.tryParse(parts[1].trim());
    if (lat == null ||
        lng == null ||
        lat < -90 ||
        lat > 90 ||
        lng < -180 ||
        lng > 180) {
      return 'Enter valid latitude (-90..90) and longitude (-180..180)';
    }
    return null;
  }
}
