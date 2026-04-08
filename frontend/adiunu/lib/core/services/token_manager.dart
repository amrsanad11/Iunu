import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:adiunu/core/services/secure_storage.dart';
import 'package:adiunu/data/datasource/remote/auth/auth_data.dart';

/// Token manager for JWT token handling and auto-refresh
class TokenManager extends GetxService {
  final SecureStorage _secureStorage = Get.find();

  // Lazy getter for Auth to avoid initialization order issues
  AuthData get _authData => Get.find<AuthData>();

  String? _accessToken;
  String? _refreshToken;
  DateTime? _tokenExpiresAt;

  Future<TokenManager> init() async {
    await _loadTokens();
    return this;
  }

  /// Load tokens from secure storage
  Future<void> _loadTokens() async {
    _accessToken = await _secureStorage.getAccessToken();
    _refreshToken = await _secureStorage.getRefreshToken();

    if (_accessToken != null) {
      try {
        _tokenExpiresAt = JwtDecoder.getExpirationDate(_accessToken!);
      } catch (e) {
        if (kDebugMode) {
          print('[TokenManager] Error decoding token: $e');
        }
        _tokenExpiresAt = null;
      }
    }
  }

  /// Get current access token
  Future<String?> getAccessToken() async {
    // Check if token is expired or about to expire (within 5 minutes)
    if (_accessToken != null && _tokenExpiresAt != null) {
      final now = DateTime.now();
      final expiresIn = _tokenExpiresAt!.difference(now);

      if (expiresIn.inMinutes < 5) {
        // Token expired or about to expire, refresh it
        await refreshAccessToken();
      }
    }

    return _accessToken;
  }

  /// Get refresh token
  String? getRefreshToken() {
    return _refreshToken;
  }

  /// Save tokens
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken ?? _refreshToken;

    await _secureStorage.saveAccessToken(accessToken);
    if (refreshToken != null) {
      await _secureStorage.saveRefreshToken(refreshToken);
    }

    try {
      _tokenExpiresAt = JwtDecoder.getExpirationDate(accessToken);
    } catch (e) {
      if (kDebugMode) {
        print('[TokenManager] Error decoding token: $e');
      }
      _tokenExpiresAt = null;
    }
  }

  /// Refresh access token using refresh token
  Future<bool> refreshAccessToken() async {
    if (_refreshToken == null) {
      if (kDebugMode) {
        print('[TokenManager] No refresh token available');
      }
      return false;
    }

    try {
      // Call refresh token endpoint
      final response = await _authData.refreshToken(_refreshToken!);

      if (response['status'] == 'success') {
        final newAccessToken = response['data']['access_token'];
        final newRefreshToken = response['data']['refresh_token'];

        await saveTokens(
          accessToken: newAccessToken,
          refreshToken: newRefreshToken,
        );

        if (kDebugMode) {
          print('[TokenManager] Token refreshed successfully');
        }
        return true;
      } else {
        if (kDebugMode) {
          print('[TokenManager] Token refresh failed: ${response['message']}');
        }
        await clearTokens();
        return false;
      }
    } catch (e, stackTrace) {
      if (kDebugMode) {
        print('[TokenManager] Token refresh error: $e\n$stackTrace');
      }
      await clearTokens();
      return false;
    }
  }

  /// Clear all tokens (logout)
  Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
    _tokenExpiresAt = null;
    await _secureStorage.clearAuthData();
  }

  /// Check if token is valid
  bool isTokenValid() {
    if (_accessToken == null || _tokenExpiresAt == null) {
      return false;
    }

    return DateTime.now().isBefore(_tokenExpiresAt!);
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    await _loadTokens();
    return _accessToken != null && isTokenValid();
  }

  /// Get token expiration time
  DateTime? getTokenExpiration() {
    return _tokenExpiresAt;
  }

  /// Get time until token expires
  Duration? getTimeUntilExpiration() {
    if (_tokenExpiresAt == null) return null;
    return _tokenExpiresAt!.difference(DateTime.now());
  }
}
