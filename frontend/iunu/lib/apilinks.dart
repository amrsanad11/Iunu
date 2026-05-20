class AppLink {
  // ============================================
  // BASE URL CONFIGURATION
  // ============================================
  static const String baseUrl = 'http://10.0.2.2:8000/api/v1';

  // For production, use:
  // static const String baseUrl = 'https://api.myplaza.com/api/v1';

  // ============================================
  // CUSTOMER AUTH APIs (8 endpoints)
  // ============================================
  static const String signUp = '$baseUrl/customer/auth/register/';
  static const String login = '$baseUrl/customer/auth/login/';
  static const String socialLogin = '$baseUrl/customer/auth/social-login/';
  static const String verifyOtp = '$baseUrl/customer/auth/verify-otp/';
  static const String sendOtp = '$baseUrl/customer/auth/send-otp/';
  static const String refreshToken = '$baseUrl/customer/auth/refresh-token/';
  static const String resetPassword = '$baseUrl/customer/auth/password/reset/';
  static const String changePassword =
      '$baseUrl/customer/auth/change-password/';

  // ============================================
  // CUSTOMER CART APIs (4 endpoints)
  // ============================================
  static const String cart = '$baseUrl/customer/cart';
  static const String carts = '$cart/list';
  static const String addToCart = '$cart/items/add';
  static String updateCartItem(String productId) =>
      '$cart/items/update/$productId';
  static String deleteCartItem(String productId) =>
      '$cart/items/delete/$productId';
  static const String clearCart = '$cart/clear';

  // ============================================
  // CUSTOMER ORDER APIs (6 endpoints)
  // ============================================
  static const String orders = '$baseUrl/customer/orders';
  static const String createOrder = '$orders/create';
  static const String allOrders = '$orders/list';
  static String orderDetails(String orderId) => '$orders/details/$orderId';
  static String cancelOrder(String orderId) => '$orders/cancel/$orderId';
  static String trackOrder(String orderId) => '$orders/track/$orderId';
  static String confirmDelivery(String orderId) =>
      '$orders/confirm-delivery/$orderId';

  // ============================================
  // CUSTOMER PROFILE APIs (3 endpoints)
  // ============================================
  static const String profile = '$baseUrl/customer/profile';
  static const String profileDetails = '$profile/alldata';
  static const String updateProfile = '$profile/update';
  static const String uploadAvatar = '$profile/avatar';

  // ============================================
  // CUSTOMER ADDRESS APIs (4 endpoints)
  // ============================================
  static const String address = '$baseUrl/customer/addresses';
  static const String addresses = '$address/list';
  static const String createAddress = '$address/create';
  static String updateAddress(String addressId) => '$address/update/$addressId';
  static String deleteAddress(String addressId) => '$address/delete/$addressId';
  static String setDefaultAddress(String addressId) =>
      '$address/set-default/$addressId';

  // ============================================
  // CUSTOMER WISHLIST APIs (5 endpoints)
  // ============================================
  static const String wishlist = '$baseUrl/customer/wishlist';
  static const String wishlists = '$wishlist/list';
  static const String addToWishlist = '$wishlist/add';
  static String removeFromWishlist(String productId) =>
      '$wishlist/delete/$productId';
  static String getWishlistCount() => '$wishlist/count';
  static String toggleWishlist(String productId) =>
      '$wishlist/toggle/$productId';

  // ============================================
  // CUSTOMER REVIEW APIs (5 endpoints)
  // ============================================
  static const String reviews = '$baseUrl/customer/reviews';
  static const String createReview = '$reviews/create';
  static String updateReview(String reviewId) => '$reviews/update/$reviewId';
  static String deleteReview(String reviewId) => '$reviews/delete/$reviewId';
  static String productReviews(String productId) =>
      '$reviews/product/$productId';
  static String markReviewHelpful(String reviewId) =>
      '$reviews/helpful/$reviewId';

  // ============================================
  // CUSTOMER WALLET APIs (3 endpoints)
  // ============================================
  static const String wallet = '$baseUrl/customer/wallet';
  static const String walletBalance = '$wallet/get';
  static const String addFunds = '$wallet/add-funds';
  static const String walletTransactions = '$wallet/transactions';

  // ============================================
  // PAYMENT WEBHOOK APIs (4 endpoints)
  // ============================================
  static const String webhooks = '$baseUrl/webhooks';
  static const String paymobWebhook = '$webhooks/paymob';
  static const String stripeWebhook = '$webhooks/stripe';
  static const String tabbyWebhook = '$webhooks/tabby';
  static const String tamaraWebhook = '$webhooks/tamara';

  // ============================================
  // CUSTOMER CHECKOUT APIs (4 endpoints)
  // ============================================
  static const String checkout = '$baseUrl/customer/checkout';
  static const String checkoutCreate = '$checkout/create';
  static String verifyPayment(String checkoutId) =>
      '$checkout/verify/$checkoutId';
  static const String paymentMethods = '$checkout/methods';

  // ============================================
  // CUSTOMER NOTIFICATION APIs (4 endpoints)
  // ============================================
  static const String notification = '$baseUrl/customer/notifications';
  static const String notifications = '$notification/list';
  static String markNotificationRead(String notificationId) =>
      '$notification/read/$notificationId';
  static const String markAllNotificationsRead = '$notification/mark-read-all';
  static String deleteNotification(String notificationId) =>
      '$notification/delete/$notificationId';

  // ============================================
  // CUSTOMER Product APIs (5 endpoints)
  // ============================================
  static const String product = '$baseUrl/customer/product';
  static const String products = '$product/list';
  static String productDetails(String productId) =>
      '$product/details/$productId';
  static String productReview(String productId) =>
      '$product/reviews/$productId';
  static String productByCategory(String categoryId) =>
      '$product/category/$categoryId';

  // ============================================
  // CUSTOMER Banner APIs (5 endpoints)
  // ============================================
  static const String banner = '$baseUrl/banners';
  static const String banners = '$banner/list';
  static String bannerDetails(String bannerId) => '$banner/details/$bannerId';
  static String bannerByType(String bannerType) => '$banner/type/$bannerType';

  // ============================================
  // COMMON SEARCH APIs (3 endpoints)
  // ============================================
  static const String search = '$baseUrl/search';
  static const String searchProduct = '$search/products';
  static const String searchSuggestions = '$search/suggestions';
  static const String popularSearches = '$search/trending';

  // ============================================
  // COMMON CATEGORY APIs (5 endpoints)
  // // ============================================
  static const String categorie = '$baseUrl/categories';
  static const String categories = '$categorie/list';
  static String categoryDetails(String categoryId) =>
      '$categorie/details/$categoryId';

  static String categoryProducts(String categoryId) =>
      '$categorie/products/$categoryId';
  static const String categoryTree = '$categorie/tree';

  // ============================================
  // COMMON CATEGORY APIs (5 endpoints)
  // ============================================
  static const String mainImage = '$baseUrl/customer/images/';

  // ====================================================
  // ====================================================
  // ====================================================

  /// Build URL with query parameters
  static String withParams(String url, Map<String, dynamic> params) {
    if (params.isEmpty) return url;

    final query = params.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value.toString())}')
        .join('&');

    return '$url?$query';
  }

  /// Build search URL with filters
  static String searchProducts({
    String? query,
    String? categoryId,
    double? minPrice,
    double? maxPrice,
    int? page,
    int? limit,
  }) {
    final params = <String, dynamic>{};
    if (query != null) params['q'] = query;
    if (categoryId != null) params['category'] = categoryId;
    if (minPrice != null) params['min_price'] = minPrice;
    if (maxPrice != null) params['max_price'] = maxPrice;
    if (page != null) params['page'] = page;
    if (limit != null) params['limit'] = limit;

    return withParams(searchProduct, params);
  }

  /// Build orders list URL with filters
  static String ordersWithFilters({String? status, int? page, int? limit}) {
    final params = <String, dynamic>{};
    if (status != null) params['status'] = status;
    if (page != null) params['page'] = page;
    if (limit != null) params['limit'] = limit;

    return withParams(allOrders, params);
  }

  /// Build products list URL with filters
  static String productsWithFilters({
    String? status,
    String? categoryId,
    int? page,
    int? limit,
  }) {
    final params = <String, dynamic>{};
    if (status != null) params['status'] = status;
    if (categoryId != null) params['category_id'] = categoryId;
    if (page != null) params['page'] = page;
    if (limit != null) params['limit'] = limit;

    return withParams(products, params);
  }
}
