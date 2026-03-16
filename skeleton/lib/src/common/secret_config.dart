import 'dart:convert';

import 'package:flutter/services.dart';

/// Loads sensitive credentials from assets/config/secret.json at startup.
/// Call [SecretConfig.load()] before reading any values.
class SecretConfig {
  SecretConfig._();

  static String _apiKey = '';
  static String _readAccessToken = '';
  static String _accountId = '';

  static String get apiKey => _apiKey;
  static String get readAccessToken => _readAccessToken;
  static String get accountId => _accountId;

  static Future<void> load() async {
    try {
      final raw = await rootBundle.loadString('assets/config/secret.json');
      final Map<String, dynamic> json =
          jsonDecode(raw) as Map<String, dynamic>;
      _apiKey = json['tmdb_api_key'] as String? ?? '';
      _readAccessToken = json['tmdb_read_access_token'] as String? ?? '';
      _accountId = json['tmdb_account_id'] as String? ?? '';
    } catch (_) {
      // Secret file missing — values remain empty; API calls will fail gracefully.
    }
  }
}
