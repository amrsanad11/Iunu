// Utilities and extensions for safe async operations
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iunudash/core/services/error_handler.dart';

/// Safe async operation wrapper
class AsyncSafeExecutor {
  /// Execute an async operation safely
  static Future<T?> execute<T>(
    Future<T> Function() operation, {
    String? operationName,
    String? errorTitle,
    String? errorMessage,
    T? defaultValue,
    bool showErrorDialog = false,
    Function(dynamic error, StackTrace stackTrace)? onError,
  }) async {
    try {
      debugPrint('⏳ Executing: ${operationName ?? 'async operation'}');
      final result = await operation();
      debugPrint('✅ Completed: ${operationName ?? 'async operation'}');
      return result;
    } catch (error, stackTrace) {
      debugPrint('❌ Error in $operationName: $error');
      debugPrint('$stackTrace');

      // Call custom error handler if provided
      onError?.call(error, stackTrace);

      // Log error globally
      try {
        final errorHandler = Get.find<ErrorHandler>();
        errorHandler.handleError(
          error: error,
          stackTrace: stackTrace,
          title: errorTitle,
          message: errorMessage,
          showDialog: showErrorDialog,
        );
      } catch (_) {
        // ErrorHandler not available
      }

      return defaultValue;
    }
  }

  /// Execute multiple async operations sequentially
  static Future<List<T?>> executeSequential<T>(
    List<Future<T> Function()> operations, {
    String? operationName,
    bool continueOnError = true,
  }) async {
    final results = <T?>[];

    for (int i = 0; i < operations.length; i++) {
      try {
        final result = await operations[i]();
        results.add(result);
      } catch (error, stackTrace) {
        debugPrint('❌ Error in sequential operation $i: $error');
        debugPrint('$stackTrace');

        if (!continueOnError) {
          rethrow;
        }
        results.add(null);
      }
    }

    return results;
  }

  /// Execute multiple async operations in parallel
  static Future<List<T?>> executeParallel<T>(
    List<Future<T> Function()> operations, {
    String? operationName,
    bool continueOnError = true,
  }) async {
    final futures = operations.map((op) {
      return op().then(
        (result) => result,
        onError: (error, stackTrace) {
          debugPrint('❌ Error in parallel operation: $error');
          debugPrint('$stackTrace');

          if (!continueOnError) {
            throw error;
          }
          return null as T;
        },
      );
    });

    return await Future.wait(futures, eagerError: !continueOnError);
  }

  /// Execute operation with retry logic
  static Future<T?> executeWithRetry<T>(
    Future<T> Function() operation, {
    int maxRetries = 3,
    Duration delayBetweenRetries = const Duration(seconds: 1),
    String? operationName,
    Function(int attemptNumber, dynamic error)? onRetry,
  }) async {
    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        debugPrint(
          '⏳ Attempt $attempt/$maxRetries: ${operationName ?? 'async operation'}',
        );
        final result = await operation();
        debugPrint('✅ Succeeded on attempt $attempt');
        return result;
      } catch (error, stackTrace) {
        debugPrint('❌ Attempt $attempt failed: $error');

        onRetry?.call(attempt, error);

        if (attempt < maxRetries) {
          debugPrint(
            '⏳ Retrying in ${delayBetweenRetries.inSeconds}s...',
          );
          await Future.delayed(delayBetweenRetries);
        } else {
          debugPrint('❌ All $maxRetries attempts failed');
          debugPrint('$stackTrace');
          return null;
        }
      }
    }

    return null;
  }

  /// Execute operation with timeout
  static Future<T?> executeWithTimeout<T>(
    Future<T> Function() operation, {
    Duration timeout = const Duration(seconds: 30),
    String? operationName,
    T? timeoutValue,
  }) async {
    try {
      debugPrint(
        '⏳ Executing with timeout (${timeout.inSeconds}s): ${operationName ?? 'async operation'}',
      );
      final result = await operation().timeout(
        timeout,
        onTimeout: () {
          debugPrint('⏱️ Timeout reached for ${operationName ?? 'async operation'}');
          return timeoutValue as T;
        },
      );
      debugPrint('✅ Completed: ${operationName ?? 'async operation'}');
      return result;
    } catch (error, stackTrace) {
      debugPrint('❌ Error with timeout: $error');
      debugPrint('$stackTrace');
      return timeoutValue;
    }
  }
}

/// Extension for Future to add safe operation methods
extension SafeFutureExtension<T> on Future<T> {
  /// Wrap with error handling
  Future<T?> safeExecute({
    String? operationName,
    T? defaultValue,
  }) async {
    try {
      return await this;
    } catch (error, stackTrace) {
      debugPrint('❌ Error in $operationName: $error');
      debugPrint('$stackTrace');
      return defaultValue;
    }
  }

  /// Execute with timeout
  Future<T?> withTimeout({
    Duration timeout = const Duration(seconds: 30),
    T? timeoutValue,
  }) async {
    try {
      return await this.timeout(timeout, onTimeout: () => timeoutValue as T);
    } catch (error) {
      debugPrint('❌ Timeout or error: $error');
      return timeoutValue;
    }
  }

  /// Log operation
  Future<T?> withLogging({String? label}) async {
    try {
      debugPrint('⏳ Starting: $label');
      final result = await this;
      debugPrint('✅ Completed: $label');
      return result;
    } catch (error, stackTrace) {
      debugPrint('❌ Error in $label: $error');
      debugPrint('$stackTrace');
      return null;
    }
  }
}

/// Mixin for widgets that need error handling
mixin ErrorHandlingMixin {
  /// Build error UI
  Widget buildErrorUI({
    required String message,
    VoidCallback? onRetry,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Error',
              style: Get.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Get.textTheme.bodyMedium,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: onRetry,
                child: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Build loading UI
  Widget buildLoadingUI({String? message}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message,
              style: Get.textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }
}
