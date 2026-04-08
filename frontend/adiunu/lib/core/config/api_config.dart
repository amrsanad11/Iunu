import 'package:flutter/foundation.dart';

class ApiConfig {
  // Get API base URL from environment or use defaults
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: kDebugMode 
      ? 'http://10.0.2.2:8000/api/v1'  // Android emulator debug
      : 'https://api.myplaza.com/api/v1',  // Production - HTTPS required
  );

  // Request timeout configurations
  static const Duration getTimeout = Duration(seconds: 10);
  static const Duration postTimeout = Duration(seconds: 12);
  static const Duration uploadTimeout = Duration(seconds: 30);
  static const Duration downloadTimeout = Duration(seconds: 60);

  // Retry configuration
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  // Image cache configuration
  static const Duration imageCacheDuration = Duration(days: 30);
  static const int maxCacheImages = 200;
  static const int cacheSizeMB = 256;

  // Rate limiting
  static const int maxRequestsPerWindow = 5;
  static const Duration rateLimitWindow = Duration(seconds: 10);

  // Security settings
  static const bool useHttps = !kDebugMode;
  static const bool enableCertificatePinning = !kDebugMode;

  // Logging
  static const bool enableDetailedLogging = kDebugMode;
}
