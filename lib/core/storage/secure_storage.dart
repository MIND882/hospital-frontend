import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SecureStorage {
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _userIdKey = 'user_id';
  static const _doctorTokenKey = 'doctor_token';
  static const _doctorIdKey = 'doctor_id';

  final FlutterSecureStorage _storage;

  SecureStorage()
      : _storage = const FlutterSecureStorage(
          aOptions: AndroidOptions(encryptedSharedPreferences: true),
          iOptions:
              IOSOptions(accessibility: KeychainAccessibility.first_unlock),
        );

  static bool get _usePrefs =>
      kIsWeb || defaultTargetPlatform == TargetPlatform.windows;

  // ── Patient tokens ─────────────────────────────────────────────────────────

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    if (_usePrefs) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_accessTokenKey, accessToken);
      await prefs.setString(_refreshTokenKey, refreshToken);
    } else {
      await Future.wait([
        _storage.write(key: _accessTokenKey, value: accessToken),
        _storage.write(key: _refreshTokenKey, value: refreshToken),
      ]);
    }
  }

  Future<String?> getAccessToken() async {
    if (_usePrefs) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_accessTokenKey);
    }
    return _storage.read(key: _accessTokenKey);
  }

  Future<String?> getRefreshToken() async {
    if (_usePrefs) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_refreshTokenKey);
    }
    return _storage.read(key: _refreshTokenKey);
  }

  Future<void> clearTokens() async {
    if (_usePrefs) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_accessTokenKey);
      await prefs.remove(_refreshTokenKey);
    } else {
      await Future.wait([
        _storage.delete(key: _accessTokenKey),
        _storage.delete(key: _refreshTokenKey),
      ]);
    }
  }

  Future<void> clearAll() async {
    await clearTokens();
    await clearUserId();
    await clearDoctorSession();
  }

  Future<bool> hasValidSession() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  // ── Patient user ID ────────────────────────────────────────────────────────

  Future<void> saveUserId(int userId) async {
    if (_usePrefs) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_userIdKey, userId);
    } else {
      await _storage.write(key: _userIdKey, value: userId.toString());
    }
  }

  Future<int?> getUserId() async {
    if (_usePrefs) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_userIdKey);
    }
    final val = await _storage.read(key: _userIdKey);
    return val != null ? int.tryParse(val) : null;
  }

  Future<void> clearUserId() async {
    if (_usePrefs) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userIdKey);
    } else {
      await _storage.delete(key: _userIdKey);
    }
  }

  // ── Doctor tokens ──────────────────────────────────────────────────────────

  Future<void> saveDoctorToken(String token) =>
      _storage.write(key: _doctorTokenKey, value: token);

  Future<String?> getDoctorToken() => _storage.read(key: _doctorTokenKey);

  Future<void> saveDoctorId(String id) =>
      _storage.write(key: _doctorIdKey, value: id);

  Future<String?> getDoctorId() => _storage.read(key: _doctorIdKey);

  Future<void> clearDoctorSession() async {
    await Future.wait([
      _storage.delete(key: _doctorTokenKey),
      _storage.delete(key: _doctorIdKey),
    ]);
  }

  Future<bool> hasDoctorSession() async {
    final token = await getDoctorToken();
    return token != null && token.isNotEmpty;
  }
}
