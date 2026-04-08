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
  // ADMIN APIs
  // ============================================
  static const String admin = '$baseUrl/admin';

  // Admin dashboard endpoints
  static const String dashboards = '$baseUrl/admin/dashboard';
  static const String admindashboard = '$baseUrl/admin/dashboard/admin';
  static const String deliverydashboard = '$baseUrl/admin/dashboard/delivery';
  static const String globaldashboard = '$baseUrl/admin/dashboard/global';
  static const String revenuedashboard =
      '$baseUrl/admin/dashboard/analytics/revenue';
  static const String growthdashboard =
      '$baseUrl/admin/dashboard/analytics/growth';
  static const String topstoresdashboard =
      '$baseUrl/admin/dashboard/analytics/top-stores';

  // admin category management endpoints
  static const String adminCategories = '$baseUrl/admin/categories';
  static const String adminCategoryList = '$adminCategories/list';
  static const String adminCreateCategory = '$adminCategories/create';
  static String adminUpdateCategory(String categoryid) =>
      '$adminCategories/update/$categoryid';
  static String adminDeleteCategory(String categoryid) =>
      '$adminCategories/delete/$categoryid';
  static String adminCategoryDetails(String categoryid) =>
      '$adminCategories/details/$categoryid';

  // admin orders management endpoints
  static const String adminOrders = '$baseUrl/admin/orders';
  static const String adminOrdersList = '$adminOrders/list';
  static String adminOrderDetails(String orderid) =>
      '$adminOrders/details/$orderid';
  static String adminUpdateOrderStatus(String orderid) =>
      '$adminOrders/status/$orderid';
  static String adminCancelOrder(String orderid) =>
      '$adminOrders/delete/$orderid';
  static const String adminorderstats = '$adminOrders/stats';
  static String adminorderconfirm(String orderid) =>
      '$adminOrders/confirm-delivery/$orderid';
  static String adminordership(String orderid) => '$adminOrders/ship/$orderid';

  // admin product management endpoints
  static const String adminProducts = '$baseUrl/admin/products';
  static const String adminProductsList = '$adminProducts/list';
  static String adminProductsApprove(String orderid) =>
      '$adminProducts/approve/$orderid';
  static String adminProductsReject(String orderid) =>
      '$adminProducts/reject/$orderid';
  static String adminProductsDelete(String orderid) =>
      '$adminProducts/delete/$orderid';
  static String adminProductsFeature(String orderid) =>
      '$adminProducts/feature/$orderid';
  static const String adminProductStats = '$adminProducts/stats';
  static String adminProductDetails(String productid) =>
      '$adminProducts/details/$productid';
  static const String adminCreateProduct = '$adminProducts/create';
  static String adminUpdateProduct(String productid) =>
      '$adminProducts/update/$productid';
  static String adminActivateProduct(String productid) =>
      '$adminProducts/activate/$productid';
  static String adminDeactivateProduct(String productid) =>
      '$adminProducts/deactivate/$productid';
  static String adminBulkupdatestatusProduct(String productid) =>
      '$adminProducts/bulk-update-status/$productid';

  // admin users management endpoints
  static const String adminUsers = '$baseUrl/admin/users';
  static const String adminUsersList = '$adminUsers/list';
  static String adminUsercreate = '$adminUsers/create';
  static String adminUpdateUser(String userid) => '$adminUsers/update/$userid';
  static String adminActivateUser(String userid) =>
      '$adminUsers/activate/$userid';
  static String adminDeactivateUser(String userid) =>
      '$adminUsers/deactivate/$userid';
  static String adminVerifyUser(String userid) => '$adminUsers/verify/$userid';

  // admin banner management endpoints
  static const String adminBanners = '$baseUrl/admin/banners';
  static const String adminBannersList = '$adminBanners/list';
  static String adminCreateBanner = '$adminBanners/create';
  static String adminUpdateBanner(String bannerid) =>
      '$adminBanners/update/$bannerid';
  static String adminActivateBanner(String bannerid) =>
      '$adminBanners/activate/$bannerid';
  static String adminDeactivateBanner(String bannerid) =>
      '$adminBanners/deactivate/$bannerid';
  static String adminDeleteBanner(String bannerid) =>
      '$adminBanners/delete/$bannerid';
  static String adminBulkupdatestatusBanner(String bannerid) =>
      '$adminBanners/bulk-update-status/$bannerid';
  static String adminBannerDetails(String bannerid) =>
      '$adminBanners/details/$bannerid';

  // ============================================
  // Admin PROFILE APIs (3 endpoints)
  // ============================================
  static const String profile = '$baseUrl/customer/profile';
  static const String profileDetails = '$profile/alldata';
  static const String updateProfile = '$profile/update';
  static const String uploadAvatar = '$profile/avatar';

  // ============================================
  // Admin REVIEW APIs (5 endpoints)
  // ============================================
  static const String reviews = '$baseUrl/admin/reviews';
  static const String reviewsList = '$reviews/list';
  static String reviewDetails(String reviewId) => '$reviews/details/$reviewId';
  static const String reviewStats = '$reviews/stats';
  static String reviewApprove(String reviewId) => '$reviews/approve/$reviewId';
  static String reviewReject(String reviewId) => '$reviews/reject/$reviewId';
  static String reviewDelete(String reviewId) => '$reviews/delete/$reviewId';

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

    return withParams(adminOrdersList, params);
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

    return withParams(adminProductsList, params);
  }
}
