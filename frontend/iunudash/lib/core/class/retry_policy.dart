import 'dart:async';
import 'package:iunudash/core/class/StatusRequest.dart';

/// Retry policy configuration
class RetryConfig {
  final int maxAttempts;
  final Duration initialDelay;
  final double backoffMultiplier;
  final Duration maxDelay;
  final bool retryOnTimeout;
  final bool retryOnNetworkError;
  final bool retryOn5xx;

  const RetryConfig({
    this.maxAttempts = 3,
    this.initialDelay = const Duration(seconds: 1),
    this.backoffMultiplier = 2.0,
    this.maxDelay = const Duration(seconds: 10),
    this.retryOnTimeout = true,
    this.retryOnNetworkError = true,
    this.retryOn5xx = true,
  });

  /// Default retry policy for most requests
  static const standard = RetryConfig();

  /// Aggressive retry for critical operations
  static const aggressive = RetryConfig(
    maxAttempts: 5,
    initialDelay: Duration(milliseconds: 500),
  );

  /// No retry for non-idempotent operations
  static const none = RetryConfig(maxAttempts: 1);

  /// Quick retry for real-time operations
  static const quick = RetryConfig(
    maxAttempts: 2,
    initialDelay: Duration(milliseconds: 300),
  );
}

/// Retry policy with exponential backoff
class RetryPolicy {
  final RetryConfig config;

  const RetryPolicy({this.config = RetryConfig.standard});

  /// Execute function with retry logic
  Future<T> execute<T>(Future<T> Function() fn) async {
    int attempt = 0;
    Duration delay = config.initialDelay;

    while (true) {
      attempt++;

      try {
        return await fn();
      } catch (e) {
        // Check if we should retry
        if (!_shouldRetry(e, attempt)) {
          rethrow;
        }

        // Log retry attempt
        print(
          'Retry attempt $attempt/${config.maxAttempts} after ${delay.inMilliseconds}ms',
        );

        // Wait before retrying
        await Future.delayed(delay);

        // Calculate next delay with exponential backoff
        delay = Duration(
          milliseconds: (delay.inMilliseconds * config.backoffMultiplier)
              .toInt(),
        );

        // Cap delay at maxDelay
        if (delay > config.maxDelay) {
          delay = config.maxDelay;
        }
      }
    }
  }

  /// Determine if error should trigger a retry
  bool _shouldRetry(dynamic error, int attempt) {
    // Don't retry if max attempts reached
    if (attempt >= config.maxAttempts) {
      return false;
    }

    // Handle StatusRequest errors
    if (error is StatusRequest) {
      switch (error) {
        case StatusRequest.timeout:
          return config.retryOnTimeout;
        case StatusRequest.offlinefailure:
        case StatusRequest.noInternet:
          return config.retryOnNetworkError;
        case StatusRequest.serverfailure:
          return config.retryOn5xx;
        case StatusRequest.unauthorized:
        case StatusRequest.forbidden:
        case StatusRequest.notfound:
          return false; // Don't retry client errors
        default:
          return false;
      }
    }

    // Handle exception types
    if (error is TimeoutException) {
      return config.retryOnTimeout;
    }

    if (error is SocketException || error is HttpException) {
      return config.retryOnNetworkError;
    }

    // Don't retry unknown errors
    return false;
  }
}

/// Exception types
class SocketException implements Exception {
  final String message;
  SocketException(this.message);
}

class HttpException implements Exception {
  final String message;
  HttpException(this.message);
}
