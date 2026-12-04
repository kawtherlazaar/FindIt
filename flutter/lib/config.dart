import 'package:flutter/foundation.dart';

class AppConfig {
  // Option pour passer une URL personnalisée au build via --dart-define=API_URL=...
  static const String _envUrl = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_envUrl.isNotEmpty) return _envUrl;
    // Sur le Web, localhost (127.0.0.1) correspond au PC local.
    // Sur Émulateur Android, 10.0.2.2 pointe vers le localhost du PC.
    return kIsWeb ? 'http://localhost:8080/api' : 'http://10.0.2.2:8080/api';
  }

  static String get apiBaseUrl => baseUrl;

  static String get serverBaseUrl {
    final base = baseUrl;
    if (base.endsWith('/api')) {
      return base.substring(0, base.length - 4);
    }
    return base;
  }

  static String? getImageUrl(String? path) {
    if (path == null || path.trim().isEmpty) return null;
    final trimmed = path.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (trimmed.startsWith('/')) {
      return '$serverBaseUrl$trimmed';
    }
    return '$serverBaseUrl/uploads/$trimmed';
  }
}
