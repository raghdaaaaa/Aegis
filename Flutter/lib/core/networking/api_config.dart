import 'package:flutter/foundation.dart';

class ApiConfig {
  static String get baseUrl {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://192.168.137.1:8000';
    }
    return 'http://127.0.0.1:8000';
  }
}
