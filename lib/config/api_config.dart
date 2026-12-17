import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Stores and manages the remote PHP + MySQL API base URL.
/// Can be updated at runtime from the Server Settings dialog without recompiling.
class ApiConfig {
  static const String _prefKey = 'paw_rescue_api_base_url';

  static String get defaultBaseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1/paw_rescue/api';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2/paw_rescue/api';
    }
    return 'http://127.0.0.1/paw_rescue/api';
  }

  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    if (saved == null || saved.trim().isEmpty) {
      return defaultBaseUrl;
    }
    return _normalizeUrl(saved);
  }

  static Future<void> setBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    final cleaned = _normalizeUrl(url);
    if (cleaned.isEmpty) {
      await prefs.remove(_prefKey);
    } else {
      await prefs.setString(_prefKey, cleaned);
    }
  }

  static Future<String> endpoint(String path) async {
    final base = await getBaseUrl();
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return '$base/$cleanPath';
  }

  static String get clientUserAgent {
    if (kIsWeb) return 'Web Browser (Flutter Paw Rescue)';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'Android Mobile (Flutter Paw Rescue)';
      case TargetPlatform.iOS:
        return 'iOS Mobile (Flutter Paw Rescue)';
      case TargetPlatform.windows:
        return 'Windows Desktop (Flutter Paw Rescue)';
      case TargetPlatform.macOS:
        return 'macOS Desktop (Flutter Paw Rescue)';
      case TargetPlatform.linux:
        return 'Linux Desktop (Flutter Paw Rescue)';
      case TargetPlatform.fuchsia:
        return 'Fuchsia (Flutter Paw Rescue)';
    }
  }

  /// Tests whether the configured PHP + MySQL server is reachable.
  static Future<({bool connected, String message})> testConnection({
    String? customBaseUrl,
  }) async {
    final base = customBaseUrl != null && customBaseUrl.trim().isNotEmpty
        ? _normalizeUrl(customBaseUrl)
        : await getBaseUrl();

    try {
      final response = await http
          .get(Uri.parse('$base/health.php'))
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data['status'] == 'ok') {
          return (
            connected: true,
            message: 'Connected to Paw Rescue PHP + MySQL Server.',
          );
        }
        return (
          connected: false,
          message: (data['message'] ?? 'Database error on server.').toString(),
        );
      }
      return (
        connected: false,
        message: 'Server returned HTTP ${response.statusCode}.',
      );
    } catch (_) {
      return (
        connected: false,
        message:
            'Server unreachable at $base. App will run in Offline Demo mode until XAMPP/PHP server is started.',
      );
    }
  }

  static String _normalizeUrl(String url) {
    var trimmed = url.trim();
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }
}
