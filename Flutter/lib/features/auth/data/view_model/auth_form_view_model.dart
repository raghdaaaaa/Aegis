import 'package:flutter/foundation.dart';

enum AuthFormMode {
  signIn,
  signUp,
}

/// Manages local auth form inputs, validation, password visibility, and honest
/// offline workspace-preview notices while no auth backend exists.
class AuthFormViewModel extends ChangeNotifier {
  AuthFormViewModel({
    required this.mode,
    bool initialStaySignedIn = true,
  }) : _staySignedIn = initialStaySignedIn;

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final AuthFormMode mode;

  String _fullName = '';
  String _email = '';
  String _password = '';
  bool _passwordVisible = false;
  bool _staySignedIn;

  String? _fullNameError;
  String? _emailError;
  String? _passwordError;
  String? _noticeMessage;

  String get fullName => _fullName;
  String get email => _email;
  String get password => _password;
  bool get passwordVisible => _passwordVisible;
  bool get staySignedIn => _staySignedIn;

  String? get fullNameError => _fullNameError;
  String? get emailError => _emailError;
  String? get passwordError => _passwordError;
  String? get noticeMessage => _noticeMessage;

  void setFullName(String value) {
    _fullName = value;
    if (_fullNameError != null || _noticeMessage != null) {
      _fullNameError = null;
      _noticeMessage = null;
      notifyListeners();
    }
  }

  void setEmail(String value) {
    _email = value;
    if (_emailError != null || _noticeMessage != null) {
      _emailError = null;
      _noticeMessage = null;
      notifyListeners();
    }
  }

  void setPassword(String value) {
    _password = value;
    if (_passwordError != null || _noticeMessage != null) {
      _passwordError = null;
      _noticeMessage = null;
      notifyListeners();
    }
  }

  void togglePasswordVisibility() {
    _passwordVisible = !_passwordVisible;
    notifyListeners();
  }

  void setStaySignedIn(bool value) {
    if (_staySignedIn == value) return;
    _staySignedIn = value;
    if (_noticeMessage != null) {
      _noticeMessage = null;
    }
    notifyListeners();
  }

  bool submitCredentials() {
    final trimmedName = _fullName.trim();
    final trimmedEmail = _email.trim();

    if (mode == AuthFormMode.signUp) {
      _fullNameError = trimmedName.isEmpty ? 'Enter your full name.' : null;
    } else {
      _fullNameError = null;
    }

    if (trimmedEmail.isEmpty) {
      _emailError = 'Enter your work email.';
    } else if (!_emailPattern.hasMatch(trimmedEmail)) {
      _emailError = 'Enter a valid work email.';
    } else {
      _emailError = null;
    }

    if (_password.isEmpty) {
      _passwordError = 'Enter your password.';
    } else if (mode == AuthFormMode.signUp && _password.length < 8) {
      _passwordError = 'Password must be at least 8 characters.';
    } else {
      _passwordError = null;
    }

    final hasError = _fullNameError != null ||
        _emailError != null ||
        _passwordError != null;
    if (hasError) {
      _noticeMessage = null;
      notifyListeners();
      return false;
    }

    _noticeMessage = mode == AuthFormMode.signUp
        ? 'Account creation is not connected to a backend yet. You can open the local workspace preview below.'
        : 'Sign-in is not connected to a backend yet. You can open the local workspace preview below.';
    notifyListeners();
    return true;
  }

  void requestCompanySso() {
    _fullNameError = null;
    _emailError = null;
    _passwordError = null;
    _noticeMessage =
        'Company SSO is not connected in this build. You can open the local workspace preview below.';
    notifyListeners();
  }
}
