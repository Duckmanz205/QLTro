import 'package:flutter/foundation.dart';

class ApiConstants {
  static const String _customHost = String.fromEnvironment('API_HOST', defaultValue: '');
  static const String _customPort = String.fromEnvironment('API_PORT', defaultValue: '5137');

  /// Returns the API base URL matching the active runtime platform,
  /// with optional --dart-define=API_HOST=... override.
  static String get baseUrl {
    if (_customHost.isNotEmpty) {
      return 'http://$_customHost:$_customPort/api';
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:$_customPort/api';
    }
    return 'http://localhost:$_customPort/api';
  }

  /// Normalizes localhost / Android emulator hostnames so uploaded media loads on Web, Emulator, and Physical Mobile.
  static String? formatImageUrl(String? url) {
    if (url == null || url.trim().isEmpty) return null;
    var formatted = url.trim();
    if (_customHost.isNotEmpty) {
      return formatted
          .replaceAll('localhost:', '$_customHost:')
          .replaceAll('127.0.0.1:', '$_customHost:')
          .replaceAll('10.0.2.2:', '$_customHost:');
    }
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
