import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

enum AuthFormMode {
  signIn,
  signUp,
}

class AuthFormViewModel extends ChangeNotifier {
  AuthFormViewModel({
    required this.mode,
    AuthService? authService,
    bool initialStaySignedIn = true,
  })  : _authService = authService ?? AuthService(),
        _staySignedIn = initialStaySignedIn;

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final AuthFormMode mode;
  final AuthService _authService;

  String _fullName = '';
  String _email = '';
  String _password = '';
  bool _passwordVisible = false;
  bool _staySignedIn;
  bool _isLoading = false;

  String? _fullNameError;
  String? _emailError;
  String? _passwordError;
  String? _noticeMessage;

  String get fullName => _fullName;
  String get email => _email;
  String get password => _password;
  bool get passwordVisible => _passwordVisible;
  bool get staySignedIn => _staySignedIn;
  bool get isLoading => _isLoading;

  String? get fullNameError => _fullNameError;
  String? get emailError => _emailError;
  String? get passwordError => _passwordError;
  String? get noticeMessage => _noticeMessage;

  void setFullName(String value) {
    final shouldNotify = _fullNameError != null || _noticeMessage != null;
    _fullName = value;
    _fullNameError = null;
    _noticeMessage = null;
    if (shouldNotify) notifyListeners();
  }

  void setEmail(String value) {
    final shouldNotify = _emailError != null || _noticeMessage != null;
    _email = value;
    _emailError = null;
    _noticeMessage = null;
    if (shouldNotify) notifyListeners();
  }

  void setPassword(String value) {
    final shouldNotify = _passwordError != null || _noticeMessage != null;
    _password = value;
    _passwordError = null;
    _noticeMessage = null;
    if (shouldNotify) notifyListeners();
  }

  void togglePasswordVisibility() {
    _passwordVisible = !_passwordVisible;
    notifyListeners();
  }

  void setStaySignedIn(bool value) {
    if (_staySignedIn == value) return;
    _staySignedIn = value;
    notifyListeners();
  }

  Future<bool> submitCredentials() async {
    if (_isLoading) return false;

    if (!_validate()) {
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _noticeMessage = null;
    notifyListeners();

    try {
      if (mode == AuthFormMode.signUp) {
        await _authService.signUp(
          fullName: _fullName.trim(),
          email: _email.trim(),
          password: _password,
        );
      } else {
        await _authService.signIn(
          email: _email.trim(),
          password: _password,
        );
      }
      return true;
    } on AuthServiceException catch (error) {
      _noticeMessage = error.message;
      return false;
    } catch (_) {
      _noticeMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool _validate() {
    final trimmedName = _fullName.trim();
    final trimmedEmail = _email.trim();

    _fullNameError = mode == AuthFormMode.signUp && trimmedName.isEmpty
        ? 'Enter your full name.'
        : null;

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

    return _fullNameError == null &&
        _emailError == null &&
        _passwordError == null;
  }

  void requestCompanySso() {
    if (_isLoading) return;
    _noticeMessage = 'Company SSO is not connected in this build.';
    notifyListeners();
  }
}
);

  final AuthFormMode mode;
  final AuthService _authService;

  String _fullName = '';
  String _email = '';
  String _password = '';
  bool _passwordVisible = false;
  bool _staySignedIn;
  bool _isLoading = false;

  String? _fullNameError;
  String? _emailError;
  String? _passwordError;
  String? _noticeMessage;

  String get fullName => _fullName;
  String get email => _email;
  String get password => _password;
  bool get passwordVisible => _passwordVisible;
  bool get staySignedIn => _staySignedIn;
  bool get isLoading => _isLoading;

  String? get fullNameError => _fullNameError;
  String? get emailError => _emailError;
  String? get passwordError => _passwordError;
  String? get noticeMessage => _noticeMessage;

  void setFullName(String value) {
    final shouldNotify = _fullNameError != null || _noticeMessage != null;
    _fullName = value;
    _fullNameError = null;
    _noticeMessage = null;
    if (shouldNotify) notifyListeners();
  }

  void setEmail(String value) {
    final shouldNotify = _emailError != null || _noticeMessage != null;
    _email = value;
    _emailError = null;
    _noticeMessage = null;
    if (shouldNotify) notifyListeners();
  }

  void setPassword(String value) {
    final shouldNotify = _passwordError != null || _noticeMessage != null;
    _password = value;
    _passwordError = null;
    _noticeMessage = null;
    if (shouldNotify) notifyListeners();
  }

  void togglePasswordVisibility() {
    _passwordVisible = !_passwordVisible;
    notifyListeners();
  }

  void setStaySignedIn(bool value) {
    if (_staySignedIn == value) return;
    _staySignedIn = value;
    notifyListeners();
  }

  Future<bool> submitCredentials() async {
    if (_isLoading) return false;

    if (!_validate()) {
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _noticeMessage = null;
    notifyListeners();

    try {
      if (mode == AuthFormMode.signUp) {
        await _authService.signUp(
          fullName: _fullName.trim(),
          email: _email.trim(),
          password: _password,
        );
      } else {
        await _authService.signIn(
          email: _email.trim(),
          password: _password,
        );
      }
      return true;
    } on AuthServiceException catch (error) {
      _noticeMessage = error.message;
      return false;
    } catch (_) {
      _noticeMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool _validate() {
    final trimmedName = _fullName.trim();
    final trimmedEmail = _email.trim();

    _fullNameError = mode == AuthFormMode.signUp && trimmedName.isEmpty
        ? 'Enter your full name.'
        : null;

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

    return _fullNameError == null &&
        _emailError == null &&
        _passwordError == null;
  }

  void requestCompanySso() {
    if (_isLoading) return;
    _noticeMessage = 'Company SSO is not connected in this build.';
    notifyListeners();
  }
}
