import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'package:aegis/core/errors/app_exceptions.dart';

import '../models/auth_user.dart';

class AuthService {
  AuthService({FirebaseAuth? firebaseAuth}) : _firebaseAuth = firebaseAuth;

  final FirebaseAuth? _firebaseAuth;

  FirebaseAuth get _auth => _firebaseAuth ?? FirebaseAuth.instance;

  bool get isAvailable {
    if (_firebaseAuth != null) return true;
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Stream<AuthUser?> get authStateChanges async* {
    if (!isAvailable) {
      yield null;
      return;
    }
    yield* _auth.authStateChanges().map(_toAuthUser);
  }

  AuthUser? get currentUser {
    if (!isAvailable) return null;
    return _toAuthUser(_auth.currentUser);
  }

  Future<void> signIn({
    required String email,
    required String password,
    bool staySignedIn = true,
  }) async {
    try {
      await _applyWebPersistence(staySignedIn);
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on AuthServiceException {
      rethrow;
    } on FirebaseAuthException catch (error) {
      throw AuthServiceException(_messageForCode(error.code));
    } on FirebaseException catch (error) {
      throw AuthServiceException(_messageForCode(error.code));
    } catch (_) {
      throw const AuthServiceException(
        'Sign-in is unavailable right now. Please try again.',
      );
    }
  }

  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
    bool staySignedIn = true,
  }) async {
    try {
      await _applyWebPersistence(staySignedIn);
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      try {
        await credential.user?.updateDisplayName(fullName.trim());
      } on FirebaseException {
        // The account exists and is signed in; the display name is optional.
      }
    } on AuthServiceException {
      rethrow;
    } on FirebaseAuthException catch (error) {
      throw AuthServiceException(_messageForCode(error.code));
    } on FirebaseException catch (error) {
      throw AuthServiceException(_messageForCode(error.code));
    } catch (_) {
      throw const AuthServiceException(
        'Account creation is unavailable right now. Please try again.',
      );
    }
  }

  Future<void> signOut() async {
    if (!isAvailable) return;
    try {
      await _auth.signOut();
    } on FirebaseException catch (error) {
      throw AuthServiceException(_messageForCode(error.code));
    } catch (_) {
      throw const AuthServiceException(
        'Sign-out could not be completed. Please try again.',
      );
    }
  }

  Future<String?> getIdToken({bool forceRefresh = false}) async {
    if (!isAvailable) return null;
    final user = _auth.currentUser;
    if (user == null) return null;
    try {
      return await user.getIdToken(forceRefresh);
    } catch (_) {
      throw const AuthenticationRequiredException();
    }
  }

  Future<void> _applyWebPersistence(bool staySignedIn) async {
    if (!kIsWeb || !isAvailable) return;
    try {
      await _auth.setPersistence(
        staySignedIn ? Persistence.LOCAL : Persistence.NONE,
      );
    } on FirebaseException catch (error) {
      throw AuthServiceException(_messageForCode(error.code));
    } catch (_) {
      throw const AuthServiceException(
        'Session persistence could not be configured. Please try again.',
      );
    }
  }

  AuthUser? _toAuthUser(User? user) {
    if (user == null) return null;
    return AuthUser(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
    );
  }

  String _messageForCode(String code) {
    switch (code) {
      case 'email-already-in-use':
      case 'credential-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'weak-password':
        return 'Choose a stronger password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'The email or password is incorrect.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection and try again.';
      case 'operation-not-allowed':
        return 'Email and password sign-in is not enabled for this project.';
      case 'requires-recent-login':
        return 'Please sign in again to continue.';
      case 'internal-error':
        return 'Authentication is temporarily unavailable. Please try again.';
      case 'app-not-authorized':
      case 'invalid-api-key':
        return 'Authentication is not configured correctly for this build.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}

class AuthServiceException implements Exception {
  const AuthServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
