import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

/// Secure storage service for sensitive data
class SecureStorage extends GetxService {
  late FlutterSecureStorage _storage;

  // Storage keys
  static const String keyAccessToken = 'access_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyUserId = 'user_id';
  static const String keyUserEmail = 'user_email';
  static const String keyUserName = 'user_name';
  static const String keyUserPhone = 'user_phone';
  static const String keyBiometricEnabled = 'biometric_enabled';

  Future<SecureStorage> init() async {
    _storage = const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
      iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
    );
    return this;
  }

  /// Write secure data
  Future<void> write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (e) {
      print('Secure storage write error: $e');
    }
  }

  /// Read secure data
  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (e) {
      print('Secure storage read error: $e');
      return null;
    }
  }

  /// Delete specific key
  Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (e) {
      print('Secure storage delete error: $e');
    }
  }

  /// Delete all secure data
  Future<void> deleteAll() async {
    try {
      await _storage.deleteAll();
    } catch (e) {
      print('Secure storage delete all error: $e');
    }
  }

  /// Check if key exists
  Future<bool> containsKey(String key) async {
    try {
      return await _storage.containsKey(key: key);
    } catch (e) {
      print('Secure storage contains key error: $e');
      return false;
    }
  }

  // ==================== Auth Token Methods ====================

  /// Save access token
  Future<void> saveAccessToken(String token) async {
    await write(keyAccessToken, token);
  }

  /// Get access token
  Future<String?> getAccessToken() async {
    return await read(keyAccessToken);
  }

  /// Save refresh token
  Future<void> saveRefreshToken(String token) async {
    await write(keyRefreshToken, token);
  }

  /// Get refresh token
  Future<String?> getRefreshToken() async {
    return await read(keyRefreshToken);
  }

  /// Save user credentials
  Future<void> saveUserCredentials({
    required String userId,
    required String email,
    required String name,
    String? phone,
  }) async {
    await write(keyUserId, userId);
    await write(keyUserEmail, email);
    await write(keyUserName, name);
    if (phone != null) {
      await write(keyUserPhone, phone);
    }
  }

  /// Get user ID
  Future<String?> getUserId() async {
    return await read(keyUserId);
  }

  /// Get user email
  Future<String?> getUserEmail() async {
    return await read(keyUserEmail);
  }

  /// Get user name
  Future<String?> getUserName() async {
    return await read(keyUserName);
  }

  /// Get user phone
  Future<String?> getUserPhone() async {
    return await read(keyUserPhone);
  }

  /// Enable/disable biometric authentication
  Future<void> setBiometricEnabled(bool enabled) async {
    await write(keyBiometricEnabled, enabled.toString());
  }

  /// Check if biometric is enabled
  Future<bool> isBiometricEnabled() async {
    final value = await read(keyBiometricEnabled);
    return value == 'true';
  }

  /// Clear all auth data (logout)
  Future<void> clearAuthData() async {
    await delete(keyAccessToken);
    await delete(keyRefreshToken);
    await delete(keyUserId);
    await delete(keyUserEmail);
    await delete(keyUserName);
    await delete(keyUserPhone);
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
