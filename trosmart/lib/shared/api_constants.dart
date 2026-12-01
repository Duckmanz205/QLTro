import 'package:flutter/foundation.dart';

class ApiConstants {
  /// Returns the API base URL matching the active runtime platform.
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5137/api';
    }
    return 'http://localhost:5137/api';
  }

  /// Normalizes localhost / Android emulator hostnames so uploaded media loads on both Web and Mobile.
  static String? formatImageUrl(String? url) {
    if (url == null || url.trim().isEmpty) return null;
    var formatted = url.trim();
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      formatted = formatted
          .replaceAll('localhost:', '10.0.2.2:')
          .replaceAll('127.0.0.1:', '10.0.2.2:');
    } else {
      formatted = formatted.replaceAll('10.0.2.2:', 'localhost:');
    }
    return formatted;
  }
}
