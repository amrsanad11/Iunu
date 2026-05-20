import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:iunudash/core/services/secure_storage.dart';
import 'package:iunudash/data/datasource/remote/auth/auth_data.dart';

/// Token manager for JWT token handling and auto-refresh
class TokenManager extends GetxService {
  late SecureStorage _secureStorage;

  String? _accessToken;
  String? _refreshToken;
  DateTime? _tokenExpiresAt;
  bool _initialized = false;

  bool get isInitialized => _initialized;

  Future<TokenManager> init() async {
    try {
      _secureStorage = Get.find();
      await _loadTokens();
      _initialized = true;
      debugPrint('✅ TokenManager initialized successfully');
    } catch (e, stackTrace) {
      debugPrint('❌ Error initializing TokenManager: $e');
      debugPrint('$stackTrace');
      _initialized = false;
      // Continue anyway - app can work without token initially
    }
    return this;
  }

  /// Lazy getter for Auth to avoid initialization order issues
  AuthData? get _authData {
    try {
      return Get.find<AuthData>();
    } catch (e) {
      debugPrint('⚠️ AuthData not found: $e');
      return null;
    }
  }

  /// Load tokens from secure storage safely
  Future<void> _loadTokens() async {
    try {
      _accessToken = await _secureStorage.getAccessToken();
      _refreshToken = await _secureStorage.getRefreshToken();

      if (_accessToken != null) {
        try {
          _tokenExpiresAt = JwtDecoder.getExpirationDate(_accessToken!);
        } catch (e) {
          debugPrint('⚠️ Error decoding token: $e');
          _tokenExpiresAt = null;
          _accessToken = null; // Invalid token, clear it
        }
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Error loading tokens: $e');
      debugPrint('$stackTrace');
      _accessToken = null;
      _refreshToken = null;
      _tokenExpiresAt = null;
    }
  }

  /// Get current access token with automatic refresh
  Future<String?> getAccessToken() async {
    try {
      if (!_initialized) {
        debugPrint('⚠️ TokenManager not initialized');
        return null;
      }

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
    } catch (e, stackTrace) {
      debugPrint('❌ Error getting access token: $e');
      debugPrint('$stackTrace');
      return null;
    }
  }

  /// Get refresh token safely
  String? getRefreshToken() {
    try {
      return _refreshToken;
    } catch (e) {
      debugPrint('❌ Error getting refresh token: $e');
      return null;
    }
  }

  /// Save tokens safely
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    try {
      _accessToken = accessToken;
      _refreshToken = refreshToken ?? _refreshToken;

      await _secureStorage.saveAccessToken(accessToken);
      if (refreshToken != null) {
        await _secureStorage.saveRefreshToken(refreshToken);
      }

      try {
        _tokenExpiresAt = JwtDecoder.getExpirationDate(accessToken);
      } catch (e) {
        debugPrint('⚠️ Error decoding token during save: $e');
        _tokenExpiresAt = null;
      }
      debugPrint('✅ Tokens saved successfully');
    } catch (e, stackTrace) {
      debugPrint('❌ Error saving tokens: $e');
      debugPrint('$stackTrace');
    }
  }

  /// Refresh access token using refresh token
  Future<bool> refreshAccessToken() async {
    try {
      if (_refreshToken == null) {
        debugPrint('⚠️ No refresh token available');
        return false;
      }

      final authData = _authData;
      if (authData == null) {
        debugPrint('⚠️ AuthData service not available');
        return false;
      }

      // Call refresh token endpoint
      final response = await authData.refreshToken(_refreshToken!).timeout(
            const Duration(seconds: 10),
            onTimeout: () => {'status': 'error', 'message': 'Request timeout'},
          );

      if (response != null && response['status'] == 'success') {
        try {
          final newAccessToken = response['data']?['access_token'];
          final newRefreshToken = response['data']?['refresh_token'];

          if (newAccessToken != null) {
            await saveTokens(
              accessToken: newAccessToken,
              refreshToken: newRefreshToken,
            );

            debugPrint('✅ Token refreshed successfully');
            return true;
          } else {
            debugPrint('⚠️ No access token in response');
            return false;
          }
        } catch (e) {
          debugPrint('⚠️ Error parsing refresh response: $e');
          return false;
        }
      } else {
        debugPrint('⚠️ Token refresh failed: ${response?['message'] ?? 'Unknown error'}');
        await clearTokens();
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Token refresh error: $e');
      debugPrint('$stackTrace');
      await clearTokens();
      return false;
    }
  }

  /// Clear all tokens (logout) safely
  Future<void> clearTokens() async {
    try {
      _accessToken = null;
      _refreshToken = null;
      _tokenExpiresAt = null;
      await _secureStorage.clearAuthData();
      debugPrint('✅ Tokens cleared');
    } catch (e, stackTrace) {
      debugPrint('❌ Error clearing tokens: $e');
      debugPrint('$stackTrace');
    }
  }

  /// Check if token is valid
  bool isTokenValid() {
    try {
      if (_accessToken == null || _tokenExpiresAt == null) {
        return false;
      }

      return DateTime.now().isBefore(_tokenExpiresAt!);
    } catch (e) {
      debugPrint('❌ Error checking token validity: $e');
      return false;
    }
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    try {
      if (!_initialized) {
        await _loadTokens();
      }
      return _accessToken != null && isTokenValid();
    } catch (e, stackTrace) {
      debugPrint('❌ Error checking authentication: $e');
      debugPrint('$stackTrace');
      return false;
    }
  }

  /// Get token expiration time safely
  DateTime? getTokenExpiration() {
    try {
      return _tokenExpiresAt;
    } catch (e) {
      debugPrint('❌ Error getting token expiration: $e');
      return null;
    }
  }

  /// Get time until token expires safely
  Duration? getTimeUntilExpiration() {
    try {
      if (_tokenExpiresAt == null) return null;
      return _tokenExpiresAt!.difference(DateTime.now());
    } catch (e) {
      debugPrint('❌ Error calculating time until expiration: $e');
      return null;
    }
  }
}
