class ApiLinks {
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
  // ADMIN Banner APIs (7 endpoints)
  // ============================================
  static const String bannerurl = '$baseUrl/admin/banners';
  static const String banners = '$bannerurl/list';
  static const String createBanner = '$bannerurl/create';
  static String deleteBanner(String bannerId) => '$bannerurl/delete/$bannerId';
  static String updateBanner(String bannerId) => '$bannerurl/update/$bannerId';
  static String bannerDetails(String bannerId) =>
      '$bannerurl/details/$bannerId';
  static String bannerActivate(String bannerType) =>
      '$bannerurl/activate/$bannerType';
  static String bannerDeactivate(String bannerType) =>
      '$bannerurl/deactivate/$bannerType';

  // ============================================
  // ADMIN CATEGORY APIs (5 endpoints)
  // ============================================
  static const String categorieurl = '$baseUrl/admin/categories';
  static const String categories = '$categorieurl/list';
  static const String createCategory = '$categorieurl/create';
  static String updateCategory(String categoryId) =>
      '$categorieurl/update/$categoryId';
  static String deleteCategory(String categoryId) =>
      '$categorieurl/delete/$categoryId';
  static String categoryDetails(String categoryId) =>
      '$categorieurl/details/$categoryId';

  // ============================================
  // ADMIN DASHBOARD APIs (6 endpoints)
  // ============================================
  static const String dashboard = '$baseUrl/admin/dashboard';
  static const String admindashboard = '$dashboard/admin';
  static const String deliverydashboard = '$dashboard/delivery';
  static const String globaldashboard = '$dashboard/global';
  static const String revenuedashboard = '$dashboard/analytics/revenue';
  static const String growthdashboard = '$dashboard/analytics/growth';
  static const String topStoresdashboard = '$dashboard/analytics/top-stores';

  // ============================================
  // CUSTOMER ORDER APIs (11 endpoints)
  // ============================================
  static const String ordersurl = '$baseUrl/admin/orders';
  static const String orders = '$ordersurl/list';
  static String orderDetails(String orderId) => '$ordersurl/details/$orderId';
  static String orderDetail(String orderId) => '$ordersurl/detail/$orderId';
  static String orderStatus(String orderId) => '$ordersurl/status/$orderId';
  static String orderDelete(String orderId) => '$ordersurl/delete/$orderId';
  static const String ordersellerlist = '$ordersurl/list/seller';
  static const String orderstats = '$ordersurl/stats';
  static String orderConfirm(String orderId) => '$ordersurl/confirm/$orderId';
  static String orderCancel(String orderId) => '$ordersurl/cancel/$orderId';
  static String orderShip(String orderId) => '$ordersurl/ship/$orderId';

  // ============================================
  // ADMIN PAYOUT APIs (4 endpoints)
  // ============================================
  static const String payoutsurl = '$baseUrl/admin/payouts';
  static const String balance = '$payoutsurl/balance';
  static const String payoutstats = '$payoutsurl/stats';
  static const String payouthistory = '$payoutsurl/history';
  static const String payoutrequest = '$payoutsurl/request';

  // ============================================
  // ADMIN Product APIs (13 endpoints)
  // ============================================
  static const String product = '$baseUrl/admin/products';
  static const String products = '$product/list';
  static const String productslistall = '$product/list/all';
  static const String productstats = '$product/stats';
  static const String productcreate = '$product/create';
  static const String productbulk = '$product/bulk-update-status';
  static String productupdate(String productId) => '$product/update/$productId';
  static String productApprove(String productId) =>
      '$product/approve/$productId';
  static String productReject(String productId) => '$product/reject/$productId';
  static String productDelete(String productId) => '$product/delete/$productId';
  static String productFeature(String productId) =>
      '$product/feature/$productId';
  static String productDetails(String productId) =>
      '$product/details/$productId';
  static String productActivate(String productId) =>
      '$product/activate/$productId';
  static String productDeactivate(String productId) =>
      '$product/deactivate/$productId';

  // ============================================
  // ADMIN REVIEW APIs (4 endpoints)
  // ============================================
  static const String reviewsurl = '$baseUrl/admin/reviews';
  static const String reviews = '$reviewsurl/list';

  static String approveReview(String reviewId) => '$reviews/approve/$reviewId';
  static String rejectReview(String reviewId) => '$reviews/reject/$reviewId';
  static String deleteReview(String reviewId) => '$reviews/delete/$reviewId';

  // ============================================
  // ADMIN USER APIs (5 endpoints)
  // ============================================
  static const String usersurl = '$baseUrl/admin/users';
  static const String users = '$usersurl/list';
  static const String usercreate = '$usersurl/create';
  static const String userstats = '$usersurl/stats';
  static String userDelete(String userId) => '$usersurl/delete/$userId';
  static String userUpdate(String userId) => '$usersurl/update/$userId';
  static String userActivate(String userId) => '$usersurl/activate/$userId';
  static String userDeactivate(String userId) => '$usersurl/deactivate/$userId';
  static String userVerify(String userId) => '$usersurl/verify/$userId';

  // ============================================
  // COMMON SEARCH APIs (3 endpoints)
  // ============================================
  static const String search = '$baseUrl/search';
  static const String searchProduct = '$search/products';
  static const String searchSuggestions = '$search/suggestions';
  static const String popularSearches = '$search/trending';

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

    return withParams(orders, params);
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
