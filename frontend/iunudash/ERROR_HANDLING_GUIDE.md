# Error Handling Guide - IUNU Dashboard

## Overview

This guide explains the comprehensive error handling system implemented in the IUNU Dashboard app. The system ensures the app continues running even when errors occur, preventing unexpected crashes while providing proper error logging and user feedback.

## Architecture

### 1. **Global Error Handler** (`error_handler.dart`)

The `ErrorHandler` service is a singleton that manages all app errors:

```dart
final errorHandler = ErrorHandler();
errorHandler.handleError(
  error: exception,
  stackTrace: stackTrace,
  title: 'Error Title',
  message: 'User-friendly message',
  showDialog: true,
);
```

#### Features:
- Error logging with timestamps
- Error dialog display
- Error snackbar display
- Error log history (max 100 logs)
- Log export functionality

### 2. **Global Error Setup** (in `main.dart`)

The app uses `runZonedGuarded()` to catch all uncaught errors:

```dart
void main() {
  runZonedGuarded(() async {
    // App initialization
    GlobalErrorHandler.setupErrorHandlers();
    runApp(const MyApp());
  }, (error, stackTrace) {
    // Handle uncaught errors
  });
}
```

This catches:
- Flutter framework errors
- Platform/native errors
- Unhandled async errors

### 3. **Service-Level Error Handling**

All services have try-catch blocks and proper initialization checks:

#### MyServices (services.dart)
```dart
class MyServices extends GetxService {
  bool _initialized = false;

  Future<MyServices> init() async {
    try {
      sharedPreferences = await SharedPreferences.getInstance();
      _initialized = true;
    } catch (e, stackTrace) {
      // Log and continue
      _initialized = false;
    }
    return this;
  }

  SharedPreferences get safeSharedPreferences {
    if (_initialized) return sharedPreferences;
    throw Exception('Not initialized');
  }
}
```

#### TokenManager (token_manager.dart)
```dart
Future<String?> getAccessToken() async {
  try {
    // Auto-refresh if needed
    if (_accessToken != null && _tokenExpiresAt != null) {
      // Check expiration...
    }
    return _accessToken;
  } catch (e) {
    // Handle safely
    return null;
  }
}
```

#### AnalyticsService (analytics_service.dart)
```dart
Future<void> logEvent(String eventName) async {
  await _executeAnalyticsCall(
    () => _analytics.logEvent(name: eventName),
    errorLabel: 'logEvent($eventName)',
  );
}

// All methods use _executeAnalyticsCall wrapper
Future<void> _executeAnalyticsCall(
  Future<void> Function() call, {
  String? errorLabel,
}) async {
  try {
    if (!_initialized) return;
    await call();
  } catch (e) {
    // Log and continue - analytics shouldn't crash app
  }
}
```

### 4. **Widget-Level Error Handling**

#### MyApp Error Widget Builder
```dart
builder: (context, widget) {
  ErrorWidget.builder = (FlutterErrorDetails errorDetails) {
    return _buildErrorWidget(errorDetails);
  };
  return widget ?? const SizedBox();
}
```

#### Error Recovery UI
If errors occur during build, the app shows a user-friendly error screen instead of crashing.

## Usage Patterns

### Pattern 1: Basic Async Operations

```dart
final result = await AsyncSafeExecutor.execute<String>(
  () => fetchData(),
  operationName: 'Fetch Data',
  errorTitle: 'Fetch Failed',
  errorMessage: 'Could not fetch data. Please try again.',
  defaultValue: '',
  showErrorDialog: false,
);
```

### Pattern 2: Operations with Retry Logic

```dart
final result = await AsyncSafeExecutor.executeWithRetry(
  () => apiCall(),
  maxRetries: 3,
  delayBetweenRetries: const Duration(seconds: 1),
  operationName: 'API Call',
);
```

### Pattern 3: Operations with Timeout

```dart
final result = await AsyncSafeExecutor.executeWithTimeout(
  () => longRunningOperation(),
  timeout: const Duration(seconds: 30),
  operationName: 'Long Operation',
);
```

### Pattern 4: Sequential Async Operations

```dart
final results = await AsyncSafeExecutor.executeSequential<String>(
  [
    () => operation1(),
    () => operation2(),
    () => operation3(),
  ],
  continueOnError: true,
);
```

### Pattern 5: Parallel Async Operations

```dart
final results = await AsyncSafeExecutor.executeParallel<String>(
  [
    () => operation1(),
    () => operation2(),
    () => operation3(),
  ],
  continueOnError: true,
);
```

### Pattern 6: Extension Methods

```dart
// Simple wrapping
final result = await fetchData().safeExecute(
  operationName: 'Fetch Data',
  defaultValue: [],
);

// With timeout
final result = await fetchData().withTimeout(
  timeout: const Duration(seconds: 10),
);

// With logging
final result = await fetchData().withLogging(label: 'Fetch User Data');
```

### Pattern 7: Error Handler Service

```dart
final errorHandler = Get.find<ErrorHandler>();

// Show error dialog
errorHandler.handleError(
  error: exception,
  stackTrace: stackTrace,
  title: 'Operation Failed',
  message: 'An error occurred',
  showDialog: true,
);

// Show error snackbar
errorHandler.showErrorSnackbar(
  'Error',
  'Something went wrong!',
);

// Get error logs
final logs = errorHandler.getErrorLogs();
```

## Error Handling Checklist

When implementing new features, ensure:

- [ ] All API calls use `AsyncSafeExecutor` or try-catch
- [ ] Service initialization has error handling
- [ ] Future operations have try-catch blocks
- [ ] Errors are logged properly (not silent failures)
- [ ] User sees appropriate error messages
- [ ] App continues running after error
- [ ] Critical errors are reported
- [ ] Analytics errors don't crash the app
- [ ] Token refresh failures are handled
- [ ] Network errors don't crash the app

## Error Types & Handling

### 1. **Network Errors**
```dart
try {
  final response = await apiClient.get('/endpoint').timeout(
    const Duration(seconds: 10),
    onTimeout: () => throw TimeoutException('Request timeout'),
  );
} on TimeoutException {
  // Handle timeout
} on SocketException {
  // Handle no internet
} catch (e) {
  // Handle other network errors
}
```

### 2. **Parsing Errors**
```dart
try {
  final data = jsonDecode(response.body);
  final model = MyModel.fromJson(data);
} catch (e) {
  debugPrint('Parse error: $e');
  // Return default or show error
}
```

### 3. **Permission Errors**
```dart
try {
  final result = await requestPermission();
  if (!result.isGranted) {
    // Handle denied permission
  }
} catch (e) {
  // Handle permission request error
}
```

### 4. **Storage Errors**
```dart
try {
  await _secureStorage.write(key: 'data', value: jsonData);
} catch (e) {
  // Handle storage error - continue anyway
  debugPrint('Storage error: $e');
}
```

### 5. **Firebase Errors**
```dart
try {
  await FirebaseAuth.instance.signInWithEmailAndPassword(
    email: email,
    password: password,
  );
} on FirebaseAuthException catch (e) {
  if (e.code == 'user-not-found') {
    // Handle user not found
  } else if (e.code == 'wrong-password') {
    // Handle wrong password
  }
} catch (e) {
  // Handle other errors
}
```

## Logging

All errors are automatically logged with:
- Timestamp
- Error message
- Stack trace
- Error type

### Access Error Logs
```dart
final errorHandler = Get.find<ErrorHandler>();
final logs = errorHandler.getErrorLogs();
String exported = errorHandler.exportLogs();
```

## Best Practices

1. **Always provide context**: Include operation names and meaningful error titles
2. **Use appropriate messaging**: User-friendly messages in dialogs, technical in logs
3. **Default values**: Provide sensible defaults when operations fail
4. **Don't hide errors**: Log all errors even if not shown to user
5. **Graceful degradation**: Continue with reduced functionality instead of crashing
6. **User feedback**: Inform users when something goes wrong
7. **Retry logic**: Implement retries for transient failures
8. **Timeouts**: Always set timeouts for network operations
9. **Resource cleanup**: Ensure resources are cleaned up even on error
10. **Testing**: Test error scenarios, not just happy paths

## Monitoring & Debugging

### Enable Debug Logging
All error handler operations log to console with ✅, ⚠️, ❌ prefixes:
- ✅ Success
- ⚠️ Warning
- ❌ Error
- ⏳ Operation started
- ⏱️ Timeout

### Runtime Error Tracking
```dart
final errorHandler = Get.find<ErrorHandler>();

// Get recent errors
final logs = errorHandler.getErrorLogs();

// Clear logs
errorHandler.clearLogs();

// Export for debugging
final exported = errorHandler.exportLogs();
```

## Common Issues & Solutions

### Issue: App starts without critical service
**Solution**: Services initialize with `_initialized = false`, safe getters return null/default, app continues

### Issue: API fails but UI doesn't show error
**Solution**: Use `showErrorDialog: true` or manually call `errorHandler.showErrorSnackbar()`

### Issue: Token refresh loops
**Solution**: TokenManager checks token validity first, implements exponential backoff

### Issue: Too many error logs
**Solution**: Error handler maintains max 100 logs, oldest entries are removed

## Future Improvements

- [ ] Remote error reporting (Sentry, Firebase Crashlytics)
- [ ] Automatic error recovery strategies
- [ ] User reporting of errors
- [ ] Analytics for error frequency
- [ ] Error correlation across services
- [ ] Offline queue for failed requests
- [ ] Automatic sync when connectivity restored
