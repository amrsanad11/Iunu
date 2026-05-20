import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AnalyticsService extends GetxService {
  late FirebaseAnalytics _analytics;
  bool _initialized = false;
  // late FirebaseAnalyticsObserver _observer;

  // FirebaseAnalytics get analytics => _analytics;
  // FirebaseAnalyticsObserver get observer => _observer;

  bool get isInitialized => _initialized;

  Future<AnalyticsService> init() async {
    try {
      // _analytics = FirebaseAnalytics.instance;
      // _observer = FirebaseAnalyticsObserver(analytics: _analytics);
      _initialized = true;
      debugPrint('✅ AnalyticsService initialized successfully');
    } catch (e, stackTrace) {
      debugPrint('❌ Error initializing AnalyticsService: $e');
      debugPrint('$stackTrace');
      _initialized = false;
      // Continue - analytics is not critical
    }
    return this;
  }

  /// Safe wrapper for async analytics calls
  Future<void> _executeAnalyticsCall(
    Future<void> Function() call, {
    String? errorLabel,
  }) async {
    try {
      if (!_initialized) {
        debugPrint('⚠️ Analytics not initialized, skipping: $errorLabel');
        return;
      }
      await call();
    } catch (e, stackTrace) {
      debugPrint('⚠️ Analytics error ($errorLabel): $e');
      debugPrint('$stackTrace');
      // Don't throw - analytics failures should not crash the app
    }
  }

  // Screen tracking
  Future<void> logScreenView(String screenName) async {
    await _executeAnalyticsCall(
      () => _analytics.logScreenView(screenName: screenName),
      errorLabel: 'logScreenView($screenName)',
    );
  }

  // User events
  Future<void> logLogin(String method) async {
    await _executeAnalyticsCall(
      () async {
        // await _analytics.logLogin(loginMethod: method);
      },
      errorLabel: 'logLogin($method)',
    );
  }

  Future<void> logSignUp(String method) async {
    await _executeAnalyticsCall(
      () async {
        // await _analytics.logSignUp(signUpMethod: method);
      },
      errorLabel: 'logSignUp($method)',
    );
  }

  // E-commerce events
  Future<void> logViewProduct({
    required String productId,
    required String productName,
    required String category,
    required double price,
  }) async {
    await _executeAnalyticsCall(
      () => _analytics.logViewItem(
        items: [
          AnalyticsEventItem(
            itemId: productId,
            itemName: productName,
            itemCategory: category,
            price: price,
          ),
        ],
      ),
      errorLabel: 'logViewProduct($productId)',
    );
  }

  Future<void> logAddToCart({
    required String productId,
    required String productName,
    required String category,
    required double price,
    required int quantity,
  }) async {
    await _executeAnalyticsCall(
      () => _analytics.logAddToCart(
        items: [
          AnalyticsEventItem(
            itemId: productId,
            itemName: productName,
            itemCategory: category,
            price: price,
            quantity: quantity,
          ),
        ],
      ),
      errorLabel: 'logAddToCart($productId)',
    );
  }

  Future<void> logRemoveFromCart({
    required String productId,
    required String productName,
    required double price,
  }) async {
    await _executeAnalyticsCall(
      () => _analytics.logRemoveFromCart(
        items: [
          AnalyticsEventItem(
            itemId: productId,
            itemName: productName,
            price: price,
          ),
        ],
      ),
      errorLabel: 'logRemoveFromCart($productId)',
    );
  }

  Future<void> logBeginCheckout({
    required double value,
    required String currency,
    required List<Map<String, dynamic>> items,
  }) async {
    await _executeAnalyticsCall(
      () {
        try {
          return _analytics.logBeginCheckout(
            value: value,
            currency: currency,
            items: items
                .map(
                  (item) => AnalyticsEventItem(
                    itemId: item['id']?.toString() ?? '',
                    itemName: item['name']?.toString() ?? '',
                    price: (item['price'] as num?)?.toDouble() ?? 0.0,
                    quantity: item['quantity'] as int?,
                  ),
                )
                .toList(),
          );
        } catch (e) {
          debugPrint('⚠️ Error mapping items for logBeginCheckout: $e');
          rethrow;
        }
      },
      errorLabel: 'logBeginCheckout',
    );
  }

  Future<void> logPurchase({
    required String transactionId,
    required double value,
    required String currency,
    required double tax,
    required double shipping,
    required List<Map<String, dynamic>> items,
  }) async {
    await _executeAnalyticsCall(
      () {
        try {
          return _analytics.logPurchase(
            transactionId: transactionId,
            value: value,
            currency: currency,
            tax: tax,
            shipping: shipping,
            items: items
                .map(
                  (item) => AnalyticsEventItem(
                    itemId: item['id']?.toString() ?? '',
                    itemName: item['name']?.toString() ?? '',
                    price: (item['price'] as num?)?.toDouble() ?? 0.0,
                    quantity: item['quantity'] as int?,
                  ),
                )
                .toList(),
          );
        } catch (e) {
          debugPrint('⚠️ Error mapping items for logPurchase: $e');
          rethrow;
        }
      },
      errorLabel: 'logPurchase($transactionId)',
    );
  }

  // Search
  Future<void> logSearch(String searchTerm) async {
    await _executeAnalyticsCall(
      () => _analytics.logSearch(searchTerm: searchTerm),
      errorLabel: 'logSearch($searchTerm)',
    );
  }

  // Wishlist
  Future<void> logAddToWishlist({
    required String productId,
    required String productName,
    required double price,
  }) async {
    await _executeAnalyticsCall(
      () => _analytics.logAddToWishlist(
        items: [
          AnalyticsEventItem(
            itemId: productId,
            itemName: productName,
            price: price,
          ),
        ],
      ),
      errorLabel: 'logAddToWishlist($productId)',
    );
  }

  // Custom events
  Future<void> logCustomEvent(
    String eventName,
    Map<String, Object>? parameters,
  ) async {
    await _executeAnalyticsCall(
      () => _analytics.logEvent(name: eventName, parameters: parameters),
      errorLabel: 'logCustomEvent($eventName)',
    );
  }

  // User properties
  Future<void> setUserId(String userId) async {
    await _executeAnalyticsCall(
      () => _analytics.setUserId(id: userId),
      errorLabel: 'setUserId($userId)',
    );
  }

  Future<void> setUserProperty(String name, String value) async {
    await _executeAnalyticsCall(
      () => _analytics.setUserProperty(name: name, value: value),
      errorLabel: 'setUserProperty($name)',
    );
  }
}
