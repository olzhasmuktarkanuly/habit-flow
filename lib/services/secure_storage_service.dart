import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Сессия, сохранённая на устройстве.
class StoredSession {
  final String email;
  final String token;

  const StoredSession({required this.email, required this.token});

  bool get isGuest => email == SecureStorageService.guestEmail;
}

/// Шифрованное хранилище (iOS Keychain / Android KeyStore):
/// токен сессии и аккаунты с паролями.
/// В SharedPreferences их не кладём: там данные лежат открытым текстом.
class SecureStorageService {
  static const String _keyToken = 'hf_auth_token';
  static const String _keyEmail = 'hf_auth_email';
  static const String _keyAccounts = 'hf_accounts';
  static const String guestEmail = 'guest';

  final FlutterSecureStorage _storage;

  const SecureStorageService([this._storage = const FlutterSecureStorage()]);

  Future<void> saveSession({required String email, required String token}) async {
    try {
      await _storage.write(key: _keyToken, value: token);
      await _storage.write(key: _keyEmail, value: email);
    } catch (_) {
      // Хранилище недоступно (например, web без https) — просто не сохраняем.
    }
  }

  Future<StoredSession?> readSession() async {
    try {
      final token = await _storage.read(key: _keyToken);
      final email = await _storage.read(key: _keyEmail);
      if (token == null || email == null) return null;
      return StoredSession(email: email, token: token);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSession() async {
    try {
      await _storage.delete(key: _keyToken);
      await _storage.delete(key: _keyEmail);
    } catch (_) {
      // нечего удалять
    }
  }

  /// Аккаунты: { email: { name, password } } в виде JSON-строки.
  Future<Map<String, dynamic>> readAccounts() async {
    try {
      final raw = await _storage.read(key: _keyAccounts);
      if (raw == null) return {};
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return {};
    }
  }

  Future<void> saveAccounts(Map<String, dynamic> accounts) async {
    try {
      await _storage.write(key: _keyAccounts, value: jsonEncode(accounts));
    } catch (_) {
      // Не удалось сохранить — аккаунт будет жить до перезапуска.
    }
  }
}
