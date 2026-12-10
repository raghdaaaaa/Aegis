import 'package:shared_preferences/shared_preferences.dart';

/// Small, injectable wrapper around the preferences the startup and auth
/// flows need. Storage failures never block sign-in.
class AppPreferences {
  static const _onboardingKey = 'aegis.onboarding_complete.v1';
  static const _staySignedInKey = 'aegis.stay_signed_in.v1';

  Future<bool> isOnboardingComplete() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return preferences.getBool(_onboardingKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> setOnboardingComplete(bool value) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return await preferences.setBool(_onboardingKey, value);
    } catch (_) {
      return false;
    }
  }

  Future<bool> shouldStaySignedIn() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return preferences.getBool(_staySignedInKey) ?? true;
    } catch (_) {
      return true;
    }
  }

  Future<void> setStaySignedIn(bool value) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool(_staySignedInKey, value);
    } catch (_) {
      // The choice still applies to the current session.
    }
  }
}
