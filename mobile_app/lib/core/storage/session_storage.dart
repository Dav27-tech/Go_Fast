import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class SessionStorage {
  Future<String?> readAccessToken();
  Future<String?> readRefreshToken();
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  });
  Future<void> clear();
}

class SecureSessionStorage implements SessionStorage {
  SecureSessionStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _sessionKey = 'session.credentials';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> readAccessToken() async => (await _read())['accessToken'];

  @override
  Future<String?> readRefreshToken() async => (await _read())['refreshToken'];

  Future<Map<String, String?>> _read() async {
    final encoded = await _storage.read(key: _sessionKey);
    if (encoded == null) return const {};
    try {
      final decoded = jsonDecode(encoded);
      if (decoded is Map<String, dynamic>) {
        return {
          'accessToken': decoded['accessToken'] as String?,
          'refreshToken': decoded['refreshToken'] as String?,
        };
      }
    } on FormatException {
      await clear();
    }
    return const {};
  }

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) => _storage.write(
    key: _sessionKey,
    value: jsonEncode({
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    }),
  );

  @override
  Future<void> clear() async {
    await _storage.delete(key: _sessionKey);
  }
}
