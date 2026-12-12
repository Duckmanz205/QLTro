import 'package:flutter/foundation.dart';

class ApiConstants {
  static const String _customBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');
  static const String _customScheme = String.fromEnvironment('API_SCHEME', defaultValue: 'http');
  static const String _customHost = String.fromEnvironment('API_HOST', defaultValue: '');
  static const String _customPort = String.fromEnvironment('API_PORT', defaultValue: '5137');

  /// Returns the API base URL matching the active runtime platform,
  /// with optional --dart-define=API_BASE_URL=... or API_HOST / API_PORT overrides.
  static String get baseUrl {
    if (_customBaseUrl.trim().isNotEmpty) {
      return _customBaseUrl.trim().replaceFirst(RegExp(r'/+$'), '');
    }
    if (_customHost.trim().isNotEmpty) {
      return '$_customScheme://${_customHost.trim()}:$_customPort/api';
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return '$_customScheme://10.0.2.2:$_customPort/api';
    }
    return '$_customScheme://localhost:$_customPort/api';
  }

  /// Returns the scheme + host + port origin of the active API server.
  static String get baseOrigin => Uri.parse(baseUrl).origin;

  /// Normalizes localhost / Android emulator hostnames, ports, and relative /uploads paths
  /// so uploaded media loads on Web, Emulator, Physical Mobile, and VM deployments.
  static String? formatImageUrl(String? url) =>
      formatImageUrlForOrigin(url, baseOrigin);

  @visibleForTesting
  static String? formatImageUrlForOrigin(String? url, String activeOrigin) {
    if (url == null || url.trim().isEmpty) return null;
    final formatted = url.trim();
    if (formatted.startsWith('assets/')) return formatted;

    final origin = activeOrigin.replaceFirst(RegExp(r'/+$'), '');
    if (formatted.startsWith('/uploads/')) return '$origin$formatted';
    if (formatted.startsWith('uploads/')) return '$origin/$formatted';

    final uri = Uri.tryParse(formatted);
    if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
      const localHosts = {'localhost', '127.0.0.1', '10.0.2.2', '0.0.0.0'};
      if (localHosts.contains(uri.host) || uri.path.startsWith('/uploads/')) {
        final target = Uri.parse(origin);
        return uri
            .replace(scheme: target.scheme, host: target.host, port: target.port)
            .toString();
      }
    }
    return formatted;
  }
}
