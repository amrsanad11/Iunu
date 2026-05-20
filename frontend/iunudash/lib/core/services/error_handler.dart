import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Global error handler service for logging and handling all app errors
class ErrorHandler extends GetxService {
  static final ErrorHandler _instance = ErrorHandler._internal();

  factory ErrorHandler() {
    return _instance;
  }

  ErrorHandler._internal();

  final List<String> _errorLogs = [];
  final int _maxLogs = 100;

  /// Handle error globally
  void handleError({
    required dynamic error,
    StackTrace? stackTrace,
    String? title,
    String? message,
    bool showDialog = false,
  }) {
    final String errorMessage = _formatError(error, stackTrace, title, message);
    _logError(errorMessage);

    if (showDialog) {
      _showErrorDialog(title ?? 'Error', message ?? errorMessage);
    }
  }

  /// Format error message
  String _formatError(
    dynamic error,
    StackTrace? stackTrace,
    String? title,
    String? message,
  ) {
    final buffer = StringBuffer();

    if (title != null) buffer.writeln('Title: $title');
    if (message != null) buffer.writeln('Message: $message');

    buffer.writeln('Error: $error');

    if (stackTrace != null) {
      buffer.writeln('StackTrace: $stackTrace');
    }

    return buffer.toString();
  }

  /// Log error locally
  void _logError(String errorMessage) {
    _errorLogs.add('[${DateTime.now()}] $errorMessage');

    // Keep only the last N logs
    if (_errorLogs.length > _maxLogs) {
      _errorLogs.removeAt(0);
    }

    // Print to console for debugging
    debugPrint('❌ ERROR LOG:\n$errorMessage');
  }

  /// Show error dialog to user
  void _showErrorDialog(String title, String message) {
    if (Get.isSnackbarOpen) {
      Get.back();
    }

    Get.dialog(
      AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('OK'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  /// Show error snackbar (non-blocking)
  void showErrorSnackbar(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(10),
      borderRadius: 8,
      icon: const Icon(Icons.error, color: Colors.white),
    );
  }

  /// Get all error logs
  List<String> getErrorLogs() => List.from(_errorLogs);

  /// Clear error logs
  void clearLogs() {
    _errorLogs.clear();
  }

  /// Export error logs
  String exportLogs() {
    return _errorLogs.join('\n\n');
  }
}

/// Global error handler for uncaught exceptions
class GlobalErrorHandler {
  static void setupErrorHandlers() {
    // Handle Flutter framework errors
    FlutterError.onError = (FlutterErrorDetails details) {
      debugPrint('❌ FLUTTER ERROR: ${details.exception}');
      debugPrint('${details.stack}');

      final errorHandler = ErrorHandler();
      errorHandler.handleError(
        error: details.exception,
        stackTrace: details.stack,
        title: 'Application Error',
        message: 'An unexpected error occurred. The app will continue normally.',
        showDialog: false,
      );
    };

    // Handle async errors that are not caught
    
    PlatformDispatcher.instance.onError = (error, stack) {
      debugPrint('❌ PLATFORM ERROR: $error');
      debugPrint('$stack');

      final errorHandler = ErrorHandler();
      errorHandler.handleError(
        error: error,
        stackTrace: stack,
        title: 'System Error',
        message: 'A system error occurred. The app will continue normally.',
        showDialog: false,
      );

      return true; // Prevent app crash
    };
  }
}

/// Extension for wrapping futures with error handling
extension FutureErrorHandling<T> on Future<T> {
  /// Wrap future with error handling
  Future<T?> withErrorHandling({
    String? title,
    String? errorMessage,
    bool showDialog = false,
  }) async {
    try {
      return await this;
    } catch (e, stackTrace) {
      final errorHandler = ErrorHandler();
      errorHandler.handleError(
        error: e,
        stackTrace: stackTrace,
        title: title,
        message: errorMessage,
        showDialog: showDialog,
      );
      return null;
    }
  }
}
