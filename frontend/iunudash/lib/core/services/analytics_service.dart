import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:get/get.dart';

class AnalyticsService extends GetxService {
  late FirebaseAnalytics _analytics;
  // late FirebaseAnalyticsObserver _observer;

  // FirebaseAnalytics get analytics => _analytics;
  // FirebaseAnalyticsObserver get observer => _observer;

  Future<AnalyticsService> init() async {
    // _analytics = FirebaseAnalytics.instance;
    // _observer = FirebaseAnalyticsObserver(analytics: _analytics);
    return this;
  }

  // Screen tracking
  Future<void> logScreenView(String screenName) async {
    await _analytics.logScreenView(screenName: screenName);
  }

  // User events
  Future<void> logLogin(String method) async {
    // await _analytics.logLogin(loginMethod: method);
  }

  Future<void> logSignUp(String method) async {
    // await _analytics.logSignUp(signUpMethod: method);
  }

  // E-commerce events
  Future<void> logViewProduct({
    required String productId,
    required String productName,
    required String category,
    required double price,
  }) async {
    await _analytics.logViewItem(
      items: [
        AnalyticsEventItem(
          itemId: productId,
          itemName: productName,
          itemCategory: category,
          price: price,
        ),
      ],
    );
  }

  Future<void> logAddToCart({
    required String productId,
    required String productName,
    required String category,
    required double price,
    required int quantity,
  }) async {
    await _analytics.logAddToCart(
      items: [
        AnalyticsEventItem(
          itemId: productId,
          itemName: productName,
          itemCategory: category,
          price: price,
          quantity: quantity,
        ),
      ],
    );
  }

  Future<void> logRemoveFromCart({
    required String productId,
    required String productName,
    required double price,
  }) async {
    await _analytics.logRemoveFromCart(
      items: [
        AnalyticsEventItem(
          itemId: productId,
          itemName: productName,
          price: price,
        ),
      ],
    );
  }

  Future<void> logBeginCheckout({
    required double value,
    required String currency,
    required List<Map<String, dynamic>> items,
  }) async {
    await _analytics.logBeginCheckout(
      value: value,
      currency: currency,
      items: items
          .map(
            (item) => AnalyticsEventItem(
              itemId: item['id'],
              itemName: item['name'],
              price: item['price'],
              quantity: item['quantity'],
            ),
          )
          .toList(),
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
    await _analytics.logPurchase(
      transactionId: transactionId,
      value: value,
      currency: currency,
      tax: tax,
      shipping: shipping,
      items: items
          .map(
            (item) => AnalyticsEventItem(
              itemId: item['id'],
              itemName: item['name'],
              price: item['price'],
              quantity: item['quantity'],
            ),
          )
          .toList(),
    );
  }

  // Search
  Future<void> logSearch(String searchTerm) async {
    await _analytics.logSearch(searchTerm: searchTerm);
  }

  // Wishlist
  Future<void> logAddToWishlist({
    required String productId,
    required String productName,
    required double price,
  }) async {
    await _analytics.logAddToWishlist(
      items: [
        AnalyticsEventItem(
          itemId: productId,
          itemName: productName,
          price: price,
        ),
      ],
    );
  }

  // Custom events
  Future<void> logCustomEvent(
    String eventName,
    Map<String, Object>? parameters,
  ) async {
    await _analytics.logEvent(name: eventName, parameters: parameters);
  }

  // User properties
  Future<void> setUserId(String userId) async {
    await _analytics.setUserId(id: userId);
  }

  Future<void> setUserProperty(String name, String value) async {
    await _analytics.setUserProperty(name: name, value: value);
  }
}
