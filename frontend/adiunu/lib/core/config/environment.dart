/// Environment configuration for different deployment environments
class Environment {
  static const String _currentEnv = String.fromEnvironment(
    'ENV',
    defaultValue: 'development',
  );

  static bool get isDevelopment => _currentEnv == 'development';
  static bool get isStaging => _currentEnv == 'staging';
  static bool get isProduction => _currentEnv == 'production';

  // ==================== API Configuration ====================

  static String get apiBaseUrl {
    switch (_currentEnv) {
      case 'production':
        return 'https://api.finishinghub.com/api'; // TODO: Replace with actual production URL
      case 'staging':
        return 'https://staging-api.finishinghub.com/api'; // TODO: Replace with actual staging URL
      case 'development':
      default:
        return 'http://10.0.2.2:8000/api'; // Android emulator localhost
    }
  }

  static String get imageBaseUrl {
    switch (_currentEnv) {
      case 'production':
        return 'https://api.finishinghub.com/uploads/';
      case 'staging':
        return 'https://staging-api.finishinghub.com/uploads/';
      case 'development':
      default:
        return 'http://10.0.2.2:8000/uploads/';
    }
  }

  // ==================== Feature Flags ====================

  static bool get enableAnalytics => isProduction || isStaging;
  static bool get enableCrashlytics => isProduction || isStaging;
  static bool get enablePerformanceMonitoring => isProduction || isStaging;
  static bool get enableDebugLogging => isDevelopment || isStaging;
  static bool get enableCaching => true;
  static bool get enableRetry => true;

  // ==================== Timeout Configuration ====================

  static Duration get defaultTimeout => const Duration(seconds: 10);
  static Duration get uploadTimeout => const Duration(seconds: 30);
  static Duration get downloadTimeout => const Duration(seconds: 20);

  // ==================== Cache Configuration ====================

  static Duration get cacheProductsTTL => const Duration(minutes: 5);
  static Duration get cacheCategoriesTTL => const Duration(hours: 1);
  static Duration get cacheHomeTTL => const Duration(minutes: 5);
  static Duration get cacheProfileTTL => const Duration(minutes: 10);
  static Duration get cacheOrdersTTL => const Duration(minutes: 2);
  static Duration get cacheCartTTL => const Duration(seconds: 30);

  // ==================== Payment Configuration ====================

  static String get stripePublishableKey {
    switch (_currentEnv) {
      case 'production':
        return 'pk_live_YOUR_PRODUCTION_KEY'; // TODO: Replace with actual key
      case 'staging':
      case 'development':
      default:
        return 'pk_test_YOUR_TEST_KEY'; // TODO: Replace with actual test key
    }
  }

  // ==================== App Configuration ====================

  static String get appName => 'Finishing Hub';
  static String get appVersion => '1.0.0';
  static String get supportEmail => 'support@finishinghub.com';
  static String get privacyPolicyUrl => 'https://finishinghub.com/privacy';
  static String get termsOfServiceUrl => 'https://finishinghub.com/terms';

  // ==================== Debug Configuration ====================

  static void printConfig() {
    if (enableDebugLogging) {
      print('🔧 Environment: $_currentEnv');
      print('🌐 API Base URL: $apiBaseUrl');
      print('🖼️ Image Base URL: $imageBaseUrl');
      print('📊 Analytics: $enableAnalytics');
      print('💥 Crashlytics: $enableCrashlytics');
      print('⚡ Performance Monitoring: $enablePerformanceMonitoring');
      print('💾 Caching: $enableCaching');
      print('🔄 Retry: $enableRetry');
    }
  }
}
