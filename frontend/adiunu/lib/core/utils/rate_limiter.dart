class RateLimiter {
  // Key -> (timestamp, count)
  static final Map<String, _RateLimitData> _requestLogs = {};

  /// Check if request is allowed based on rate limit
  static bool canMakeRequest(
    String key, {
    int maxRequests = 5,
    Duration windowDuration = const Duration(seconds: 10),
  }) {
    final now = DateTime.now();
    final data = _requestLogs[key];

    if (data == null) {
      _requestLogs[key] = _RateLimitData(
        lastRequest: now,
        requestCount: 1,
      );
      return true;
    }

    final timeSinceFirstRequest = now.difference(data.lastRequest);

    if (timeSinceFirstRequest > windowDuration) {
      // Reset window
      _requestLogs[key] = _RateLimitData(
        lastRequest: now,
        requestCount: 1,
      );
      return true;
    }

    if (data.requestCount < maxRequests) {
      data.requestCount++;
      return true;
    }

    return false;
  }

  /// Clear rate limit for a specific key
  static void reset(String key) {
    _requestLogs.remove(key);
  }

  /// Clear all rate limits
  static void resetAll() {
    _requestLogs.clear();
  }

  /// Get remaining time before rate limit resets
  static Duration? getResetTime(
    String key, {
    Duration windowDuration = const Duration(seconds: 10),
  }) {
    final data = _requestLogs[key];
    if (data == null) return null;

    final timeSinceFirstRequest = DateTime.now().difference(data.lastRequest);
    final remaining = windowDuration.inMilliseconds - timeSinceFirstRequest.inMilliseconds;

    if (remaining <= 0) return null;
    return Duration(milliseconds: remaining);
  }
}

class _RateLimitData {
  final DateTime lastRequest;
  int requestCount;

  _RateLimitData({
    required this.lastRequest,
    required this.requestCount,
  });
}
