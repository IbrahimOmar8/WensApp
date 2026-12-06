import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// What we keep on the device after login.
class StoredSession {
  const StoredSession({required this.token, required this.user});

  final String token;

  /// The user object exactly as the API returned it.
  final Map<String, dynamic> user;
}

abstract interface class SessionStorage {
  Future<StoredSession?> read();
  Future<String?> readToken();
  Future<void> save(StoredSession session);
  Future<void> clear();
}

/// Stores the session in the Android Keystore through flutter_secure_storage.
class SecureSessionStorage implements SessionStorage {
  SecureSessionStorage([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user';

  final FlutterSecureStorage _storage;

  @override
  Future<StoredSession?> read() async {
    final token = await _storage.read(key: _tokenKey);
    final userJson = await _storage.read(key: _userKey);
    if (token == null || userJson == null) return null;
    try {
      return StoredSession(token: token, user: jsonDecode(userJson) as Map<String, dynamic>);
    } on FormatException {
      await clear();
      return null;
    }
  }

  @override
  Future<String?> readToken() => _storage.read(key: _tokenKey);

  @override
  Future<void> save(StoredSession session) async {
    await _storage.write(key: _tokenKey, value: session.token);
    await _storage.write(key: _userKey, value: jsonEncode(session.user));
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userKey);
  }
}

/// Used in tests.
class InMemorySessionStorage implements SessionStorage {
  StoredSession? _session;

  @override
  Future<StoredSession?> read() async => _session;

  @override
  Future<String?> readToken() async => _session?.token;

  @override
  Future<void> save(StoredSession session) async => _session = session;

  @override
  Future<void> clear() async => _session = null;
}
