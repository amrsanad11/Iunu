# 🔧 READY-TO-USE FIX IMPLEMENTATIONS

## 1. ENVIRONMENT-BASED API CONFIGURATION

**File: `lib/core/config/api_config.dart`** (NEW)

```dart
import 'package:flutter/foundation.dart';

class ApiConfig {
  // Get API base URL from environment
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: kDebugMode 
      ? 'http://10.0.2.2:8000/api/v1'  // Debug
      : 'https://api.myplaza.com/api/v1',  // Production
  );

  // Request timeouts
  static const Duration getTimeout = Duration(seconds: 10);
  static const Duration postTimeout = Duration(seconds: 12);
  static const Duration uploadTimeout = Duration(seconds: 30);
  static const Duration downloadTimeout = Duration(seconds: 60);

  // Retry configuration
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  // Image cache configuration
  static const Duration imageCacheDuration = Duration(days: 30);
  static const int maxCacheImages = 200;
  static const int cacheSizeMB = 256;

  // Security
  static const bool useHttps = !kDebugMode;
  static const bool enableCertificatePinning = !kDebugMode;
}
```

---

## 2. IMPROVED CRUD CLASS WITH BETTER ERROR HANDLING

**File: `lib/core/class/crud.dart`** (UPDATED)

```dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:adiunu/core/config/api_config.dart';
import 'package:adiunu/core/services/services.dart';
import 'package:adiunu/core/class/StatusRequest.dart';
import 'package:adiunu/core/functions/checkinternet.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class Crud {
  MyServices myServices = Get.find();
  final List<http.Client> _activeClients = [];
  static final _tokenRefreshLock = _Mutex();
  String? _lastRefreshToken;

  Map<String, String> get _headers {
    final token = myServices.sharedPreferences.getString("token");
    final csrfToken = myServices.sharedPreferences.getString("csrf_token");
    final headers = {
      "Accept": "application/json",
      "Content-Type": "application/json",
    };
    if (token != null && token.isNotEmpty) {
      headers["Authorization"] = "Bearer $token";
    }
    if (csrfToken != null && csrfToken.isNotEmpty) {
      headers["X-CSRF-Token"] = csrfToken;
    }
    return headers;
  }

  // ------------------- RESPONSE HANDLING -------------------
  Either<StatusRequest, Map<String, dynamic>> _handleResponse(
    http.Response response,
  ) {
    try {
      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.body.isEmpty) {
          return Left(StatusRequest.serverfailure);
        }

        final body = jsonDecode(response.body);
        if (body is! Map<String, dynamic>) {
          return Left(StatusRequest.serverfailure);
        }

        return Right(body);
      }

      return Left(_mapStatusCode(response.statusCode));
    } catch (e) {
      if (kDebugMode) {
        _log('Response parsing error: $e, body: ${response.body}');
      }
      return Left(StatusRequest.serverfailure);
    }
  }

  StatusRequest _mapStatusCode(int statusCode) {
    switch (statusCode) {
      case 401:
        return StatusRequest.unauthorized;
      case 403:
        return StatusRequest.forbidden;
      case 404:
        return StatusRequest.notfound;
      case 429:
        return StatusRequest.failure; // Too many requests
      case 500:
      case 502:
      case 503:
      case 504:
        return StatusRequest.serverfailure;
      default:
        return StatusRequest.failure;
    }
  }

  // ------------------- TOKEN REFRESH (WITH LOCKING) -------------------
  Future<bool> _refreshTokenIfNeeded() async {
    return _tokenRefreshLock.protect(() async {
      final refreshToken = myServices.sharedPreferences.getString('refresh_token');
      if (refreshToken == null) {
        _log('No refresh token available');
        await _logout();
        return false;
      }

      // Check if another isolate already refreshed
      if (refreshToken == _lastRefreshToken) {
        final newToken = myServices.sharedPreferences.getString('token');
        return newToken != null && newToken.isNotEmpty;
      }

      try {
        final response = await http
            .post(
              Uri.parse('${ApiConfig.baseUrl}/customer/auth/refresh-token/'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'refresh_token': refreshToken}),
            )
            .timeout(ApiConfig.postTimeout);

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data is Map && data['status'] == 'success') {
            final newAccessToken = data['data']['access_token'];
            final newRefreshToken = data['data']['refresh_token'];

            await myServices.sharedPreferences.setString('token', newAccessToken);
            if (newRefreshToken != null) {
              await myServices.sharedPreferences.setString('refresh_token', newRefreshToken);
              _lastRefreshToken = newRefreshToken;
            }

            _log('Token refreshed successfully');
            return true;
          }
        }

        await _logout();
        return false;
      } on TimeoutException {
        _log('Token refresh timeout');
        return false;
      } catch (e) {
        _log('Token refresh error: $e');
        await _logout();
        return false;
      }
    });
  }

  Future<void> _logout() async {
    // Clear all stored data
    await myServices.sharedPreferences.clear();
    // Optionally: Get.offAllNamed(AppRoutes.login);
  }

  Future<Either<StatusRequest, Map<String, dynamic>>> _retryIfUnauthorized(
    Future<Either<StatusRequest, Map<String, dynamic>>> Function() request,
  ) async {
    var result = await request();

    if (result.isLeft()) {
      final error = result.swap().getOrElse(() => StatusRequest.failure);
      if (error == StatusRequest.unauthorized) {
        bool refreshed = await _refreshTokenIfNeeded();
        if (refreshed) {
          result = await request();
        }
      }
    }

    return result;
  }

  // ------------------- POST -------------------
  Future<Either<StatusRequest, Map<String, dynamic>>> postData(
    String url,
    Map<String, dynamic> data,
  ) async {
    return _retryIfUnauthorized(() async {
      try {
        if (!await checkInternet()) {
          return Left(StatusRequest.offlinefailure);
        }

        final client = http.Client();
        _activeClients.add(client);

        try {
          final response = await client
              .post(
                Uri.parse(url),
                headers: _headers,
                body: jsonEncode(data),
              )
              .timeout(ApiConfig.postTimeout);

          return _handleResponse(response);
        } finally {
          _activeClients.remove(client);
          client.close();
        }
      } on TimeoutException {
        return Left(StatusRequest.timeout);
      } on SocketException {
        return Left(StatusRequest.offlinefailure);
      } on FormatException {
        return Left(StatusRequest.serverfailure);
      } catch (e) {
        if (kDebugMode) _log('POST error: $e');
        return Left(StatusRequest.failure);
      }
    });
  }

  // ------------------- GET -------------------
  Future<Either<StatusRequest, Map<String, dynamic>>> getData(
    String url,
  ) async {
    return _retryIfUnauthorized(() async {
      try {
        if (!await checkInternet()) {
          return Left(StatusRequest.offlinefailure);
        }

        final client = http.Client();
        _activeClients.add(client);

        try {
          final response = await client
              .get(Uri.parse(url), headers: _headers)
              .timeout(ApiConfig.getTimeout);

          return _handleResponse(response);
        } finally {
          _activeClients.remove(client);
          client.close();
        }
      } on TimeoutException {
        return Left(StatusRequest.timeout);
      } on SocketException {
        return Left(StatusRequest.offlinefailure);
      } catch (e) {
        if (kDebugMode) _log('GET error: $e');
        return Left(StatusRequest.failure);
      }
    });
  }

  // ------------------- PUT -------------------
  Future<Either<StatusRequest, Map<String, dynamic>>> putData(
    String url,
    Map<String, dynamic> data,
  ) async {
    return _retryIfUnauthorized(() async {
      try {
        if (!await checkInternet()) {
          return Left(StatusRequest.offlinefailure);
        }

        final client = http.Client();
        _activeClients.add(client);

        try {
          final response = await client
              .put(
                Uri.parse(url),
                headers: _headers,
                body: jsonEncode(data),
              )
              .timeout(ApiConfig.postTimeout);

          return _handleResponse(response);
        } finally {
          _activeClients.remove(client);
          client.close();
        }
      } on TimeoutException {
        return Left(StatusRequest.timeout);
      } on SocketException {
        return Left(StatusRequest.offlinefailure);
      } catch (e) {
        if (kDebugMode) _log('PUT error: $e');
        return Left(StatusRequest.failure);
      }
    });
  }

  // ------------------- DELETE -------------------
  Future<Either<StatusRequest, Map<String, dynamic>>> deleteData(
    String url,
  ) async {
    return _retryIfUnauthorized(() async {
      try {
        if (!await checkInternet()) {
          return Left(StatusRequest.offlinefailure);
        }

        final client = http.Client();
        _activeClients.add(client);

        try {
          final response = await client
              .delete(Uri.parse(url), headers: _headers)
              .timeout(ApiConfig.getTimeout);

          return _handleResponse(response);
        } finally {
          _activeClients.remove(client);
          client.close();
        }
      } on TimeoutException {
        return Left(StatusRequest.timeout);
      } on SocketException {
        return Left(StatusRequest.offlinefailure);
      } catch (e) {
        if (kDebugMode) _log('DELETE error: $e');
        return Left(StatusRequest.failure);
      }
    });
  }

  // ------------------- MULTIPART -------------------
  Future<Either<StatusRequest, Map<String, dynamic>>> postMultipart(
    String url,
    Map<String, String> fields,
    Map<String, File> files,
  ) async {
    return _retryIfUnauthorized(() async {
      try {
        if (!await checkInternet()) {
          return Left(StatusRequest.offlinefailure);
        }

        var request = http.MultipartRequest("POST", Uri.parse(url));
        request.headers.addAll(_headers);
        request.fields.addAll(fields);

        for (var entry in files.entries) {
          if (await entry.value.exists()) {
            request.files.add(
              await http.MultipartFile.fromPath(entry.key, entry.value.path),
            );
          }
        }

        final streamed = await request.send().timeout(ApiConfig.uploadTimeout);
        final response = await http.Response.fromStream(streamed);

        return _handleResponse(response);
      } on TimeoutException {
        return Left(StatusRequest.timeout);
      } on SocketException {
        return Left(StatusRequest.offlinefailure);
      } catch (e) {
        if (kDebugMode) _log('Multipart error: $e');
        return Left(StatusRequest.failure);
      }
    });
  }

  // ------------------- MULTIPART WITH SINGLE FILE -------------------
  Future<Either<StatusRequest, Map<String, dynamic>>> postWithOneFilePart(
    String url, {
    required Map<String, String> fields,
    required XFile? file,
  }) async {
    return _retryIfUnauthorized(() async {
      try {
        if (!await checkInternet()) {
          return Left(StatusRequest.offlinefailure);
        }

        var request = http.MultipartRequest("POST", Uri.parse(url));
        request.headers.addAll(_headers);
        request.fields.addAll(fields);

        if (file != null) {
          request.files.add(
            await http.MultipartFile.fromPath("file", file.path),
          );
        }

        final streamed = await request.send().timeout(ApiConfig.uploadTimeout);
        final response = await http.Response.fromStream(streamed);

        return _handleResponse(response);
      } on TimeoutException {
        return Left(StatusRequest.timeout);
      } on SocketException {
        return Left(StatusRequest.offlinefailure);
      } catch (e) {
        if (kDebugMode) _log('Multipart error: $e');
        return Left(StatusRequest.failure);
      }
    });
  }

  // ------------------- CLEANUP -------------------
  void cancelAllRequests() {
    for (var client in _activeClients) {
      client.close();
    }
    _activeClients.clear();
  }

  void _log(String message) {
    if (kDebugMode) {
      print('[CRUD] $message');
    }
    // TODO: Send to logging service (Sentry, Crashlytics, etc.)
  }
}

// Simple Mutex implementation for token refresh locking
class _Mutex {
  bool _isLocked = false;
  final List<Completer<void>> _waitQueue = [];

  Future<T> protect<T>(Future<T> Function() callback) async {
    while (_isLocked) {
      final completer = Completer<void>();
      _waitQueue.add(completer);
      await completer.future;
    }

    _isLocked = true;
    try {
      return await callback();
    } finally {
      _isLocked = false;
      if (_waitQueue.isNotEmpty) {
        _waitQueue.removeAt(0).complete();
      }
    }
  }
}
```

---

## 3. IMPROVED LOGIN CONTROLLER WITH INPUT VALIDATION

**File: `lib/controller/auth/login_controller.dart`** (UPDATED Key Parts)

```dart
import 'dart:io';
import 'package:adiunu/core/class/StatusRequest.dart';
import 'package:adiunu/core/class/crud.dart';
import 'package:adiunu/core/constant/routes.dart';
import 'package:adiunu/core/functions/handlingdata.dart';
import 'package:adiunu/core/services/services.dart';
import 'package:adiunu/core/theme/app_colors.dart';
import 'package:adiunu/data/datasource/remote/auth/auth_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class LoginController extends GetxController {
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late TextEditingController email;
  late TextEditingController password;
  late TextEditingController provider;
  late TextEditingController provider_id;
  late TextEditingController provider_token;
  late TextEditingController full_name;

  bool isShowPassword = true;
  StatusRequest statusRequest = StatusRequest.none;
  late XFile? avatar;

  AuthData authData = AuthData(Get.find());
  MyServices myServices = Get.find();

  @override
  void onInit() {
    email = TextEditingController();
    password = TextEditingController();
    provider = TextEditingController();
    provider_id = TextEditingController();
    provider_token = TextEditingController();
    full_name = TextEditingController();
    avatar = null;
    super.onInit();
  }

  void showPassword() {
    isShowPassword = !isShowPassword;
    update();
  }

  // ✓ Input validation
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
    );
    return emailRegex.hasMatch(email);
  }

  bool _isValidPassword(String password) {
    return password.length >= 6 && password.length <= 128;
  }

  String? _validateInputs() {
    final emailInput = email.text.trim().toLowerCase();

    if (emailInput.isEmpty) {
      return 'Email is required';
    }

    if (!_isValidEmail(emailInput)) {
      return 'Invalid email format';
    }

    final passInput = password.text;
    if (passInput.isEmpty) {
      return 'Password is required';
    }

    if (!_isValidPassword(passInput)) {
      return 'Password must be 6-128 characters';
    }

    return null;
  }

  Future<void> login() async {
    if (formKey.currentState!.validate()) {
      // ✓ Additional validation
      final validationError = _validateInputs();
      if (validationError != null) {
        Get.snackbar(
          'Validation Error',
          validationError,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.error,
          colorText: Colors.white,
        );
        return;
      }

      statusRequest = StatusRequest.loading;
      update();

      try {
        final emailInput = email.text.trim().toLowerCase();
        final passwordInput = password.text;

        var response = await authData.login(emailInput, passwordInput);
        statusRequest = handlingData(response);

        if (statusRequest == StatusRequest.success) {
          if (response['status'] == 'success' && response['data'] != null) {
            final userData = response['data'];

            // ✓ Store only non-sensitive data in SharedPreferences
            await myServices.sharedPreferences.setString(
              'id',
              userData['user_id']?.toString() ?? '',
            );
            await myServices.sharedPreferences.setString(
              'name',
              userData['full_name']?.toString() ?? '',
            );
            await myServices.sharedPreferences.setString(
              'email',
              userData['email']?.toString() ?? '',
            );
            await myServices.sharedPreferences.setString(
              'phone',
              userData['phone']?.toString() ?? '',
            );
            await myServices.sharedPreferences.setString(
              'avatar_url',
              userData['avatar_url']?.toString() ?? '',
            );
            await myServices.sharedPreferences.setString('step', '2');

            // ✓ Tokens stored in SecureStorage (implement this)
            // final secureStorage = Get.find<SecureStorage>();
            // await secureStorage.saveAccessToken(userData['access_token']);
            // await secureStorage.saveRefreshToken(userData['refresh_token']);

            // For now, still using SharedPreferences (TEMPORARY)
            await myServices.sharedPreferences.setString(
              'token',
              userData['access_token']?.toString() ?? '',
            );
            await myServices.sharedPreferences.setString(
              'refresh_token',
              userData['refresh_token']?.toString() ?? '',
            );

            Get.offAllNamed('/admin/home');
          } else {
            Get.snackbar(
              'Login Failed',
              response['message'] ?? 'An error occurred during login',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: AppColors.error,
              colorText: Colors.white,
            );
            statusRequest = StatusRequest.failure;
          }
        } else {
          // statusRequest already set by handlingData
          String errorMessage = 'Login failed. Please try again.';

          if (statusRequest == StatusRequest.offlinefailure) {
            errorMessage = 'No internet connection';
          } else if (statusRequest == StatusRequest.timeout) {
            errorMessage = 'Request timeout. Please check your connection';
          } else if (statusRequest == StatusRequest.serverfailure) {
            errorMessage = 'Server error. Please try again later';
          }

          Get.snackbar(
            'Error',
            errorMessage,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppColors.error,
            colorText: Colors.white,
          );
        }
      } catch (e) {
        if (kDebugMode) {
          print('Login error: $e');
        }
        statusRequest = StatusRequest.failure;
        Get.snackbar(
          'Error',
          'An unexpected error occurred',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.error,
          colorText: Colors.white,
        );
      } finally {
        update();
      }
    }
  }

  void goToSignUp() {
    Get.toNamed(AppRoutes.register);
  }

  void goToForgetPassword() {
    Get.toNamed(AppRoutes.resetpassword);
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    provider.dispose();
    provider_id.dispose();
    provider_token.dispose();
    full_name.dispose();
    super.dispose();
  }
}
```

---

## 4. IMPROVED CACHED IMAGE WITH OPTIMIZATIONS

**File: `lib/view/widget/common/cached_image.dart`** (UPDATED)

```dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:adiunu/core/config/api_config.dart';
import 'package:adiunu/core/theme/app_colors.dart';
import 'package:adiunu/view/widget/common/shimmer_loading.dart';
import 'package:flutter/material.dart';

class CachedImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const CachedImage({
    Key? key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Validate URL
    if (imageUrl.isEmpty || !_isValidUrl(imageUrl)) {
      return _buildErrorWidget();
    }

    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        width: width,
        height: height,
        fit: fit,
        fadeInDuration: const Duration(milliseconds: 200),
        fadeOutDuration: const Duration(milliseconds: 200),
        httpHeaders: {
          'Accept': 'image/*,*/*',
          'Accept-Encoding': 'gzip, deflate, br',
        },
        placeholder: (context, url) => Container(
          width: width,
          height: height,
          color: AppColors.background,
          child: ShimmerLoading(
            width: width ?? double.infinity,
            height: height ?? 100,
            borderRadius: borderRadius,
          ),
        ),
        errorWidget: (context, url, error) => _buildErrorWidget(),
        cacheManager: null, // ✓ Could implement custom cache here
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      width: width,
      height: height,
      color: AppColors.background,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.broken_image_outlined,
            color: AppColors.textSecondary,
            size: 40,
          ),
          const SizedBox(height: 8),
          Text(
            'Failed to load image',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  bool _isValidUrl(String url) {
    try {
      Uri.parse(url);
      return url.startsWith('http://') || url.startsWith('https://');
    } catch (_) {
      return false;
    }
  }
}

class CachedCircleAvatar extends StatelessWidget {
  final String imageUrl;
  final double radius;

  const CachedCircleAvatar({
    Key? key,
    required this.imageUrl,
    this.radius = 40,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.background,
        child: Icon(
          Icons.person,
          color: AppColors.textSecondary,
          size: radius,
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      imageBuilder: (context, imageProvider) => CircleAvatar(
        radius: radius,
        backgroundImage: imageProvider,
      ),
      placeholder: (context, url) => CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.background,
        child: ShimmerLoading(
          width: radius * 2,
          height: radius * 2,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
      errorWidget: (context, url, error) => CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.background,
        child: Icon(
          Icons.person,
          color: AppColors.textSecondary,
          size: radius,
        ),
      ),
    );
  }
}
```

---

## 5. IMPROVED ADMIN PRODUCTS CONTROLLER

**File: `lib/controller/admin/admin_products_controller.dart`** (Key Updates)

```dart
import 'package:adiunu/core/class/StatusRequest.dart';
import 'package:adiunu/core/functions/handlingdata.dart';
import 'package:adiunu/data/datasource/remote/products/products_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminProductsController extends GetxController {
  ProductsData productsData = ProductsData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;
  List products = [];
  String selectedStatus = 'all';
  int currentPage = 1;
  int totalPages = 1;
  bool hasMore = true;

  late ScrollController scrollController;
  final Map<String, StatusRequest> itemActionStatus = {};

  // ✓ Rate limiting
  DateTime? _lastLoadTime;
  static const Duration _loadDebounce = Duration(milliseconds: 500);

  final List<String> statuses = [
    'all',
    'pending',
    'approved',
    'rejected',
    'active',
    'inactive',
  ];

  @override
  void onInit() {
    super.onInit();
    scrollController = ScrollController();
    scrollController.addListener(_scrollListener);
    loadProducts();
  }

  void _scrollListener() {
    if (scrollController.position.pixels >= 
        scrollController.position.maxScrollExtent * 0.8) {
      if (hasMore && statusRequest != StatusRequest.loading) {
        loadMore();
      }
    }
  }

  Future<void> loadProducts({bool refresh = false}) async {
    // ✓ Debounce to prevent rapid requests
    if (_lastLoadTime != null) {
      final timeSinceLastLoad = DateTime.now().difference(_lastLoadTime!);
      if (timeSinceLastLoad < _loadDebounce) {
        return;
      }
    }
    _lastLoadTime = DateTime.now();

    if (refresh) {
      currentPage = 1;
      products.clear();
      itemActionStatus.clear();
    }

    statusRequest = StatusRequest.loading;
    update();

    try {
      var response = await productsData.getProducts(
        page: currentPage,
        limit: 20,
      );

      statusRequest = handlingData(response);
      if (statusRequest == StatusRequest.success) {
        if (response['status'] == 'success' && response['data'] != null) {
          List newProducts = response['data']['products'] ?? [];
          
          if (refresh) {
            products = newProducts;
          } else {
            products.addAll(newProducts);
          }
          
          totalPages = response['data']['total_pages'] ?? 1;
          hasMore = currentPage < totalPages;
          
          if (products.isEmpty) {
            statusRequest = StatusRequest.empty;
          }
        } else {
          statusRequest = StatusRequest.failure;
        }
      }
    } catch (e, stackTrace) {
      if (kDebugMode) {
        print('Load products error: $e\nStackTrace: $stackTrace');
      }
      statusRequest = StatusRequest.failure;
    }

    update();
  }

  Future<void> loadMore() async {
    if (!hasMore || currentPage >= totalPages) return;
    currentPage++;
    await loadProducts();
  }

  void onStatusFilterChanged(String status) {
    selectedStatus = status;
    currentPage = 1;
    products.clear();
    itemActionStatus.clear();
    loadProducts();
  }

  // ✓ Per-item action status
  Future<void> approveProduct(String productId) async {
    if (!_canPerformAction(productId)) return;

    itemActionStatus[productId] = StatusRequest.loading;
    update();

    try {
      var response = await productsData.approveProduct(productId);
      itemActionStatus[productId] = handlingData(response);

      if (itemActionStatus[productId] == StatusRequest.success) {
        Get.snackbar('Success', 'Product approved successfully');
        await loadProducts(refresh: true);
      } else {
        Get.snackbar('Error', 'Failed to approve product');
      }
    } catch (e) {
      if (kDebugMode) print('Approve error: $e');
      itemActionStatus[productId] = StatusRequest.failure;
      Get.snackbar('Error', 'An error occurred');
    }

    update();
  }

  Future<void> rejectProduct(String productId) async {
    if (!_canPerformAction(productId)) return;

    itemActionStatus[productId] = StatusRequest.loading;
    update();

    try {
      var response = await productsData.rejectProduct(productId);
      itemActionStatus[productId] = handlingData(response);

      if (itemActionStatus[productId] == StatusRequest.success) {
        Get.snackbar('Success', 'Product rejected');
        await loadProducts(refresh: true);
      } else {
        Get.snackbar('Error', 'Failed to reject product');
      }
    } catch (e) {
      if (kDebugMode) print('Reject error: $e');
      itemActionStatus[productId] = StatusRequest.failure;
    }

    update();
  }

  bool _canPerformAction(String productId) {
    if (itemActionStatus[productId] == StatusRequest.loading) {
      Get.snackbar('Info', 'Please wait for the previous action to complete');
      return false;
    }
    return true;
  }

  @override
  void onDispose() {
    scrollController.removeListener(_scrollListener);
    scrollController.dispose();
    super.onDispose();
  }
}
```

---

## 6. RATE LIMITER UTILITY

**File: `lib/core/utils/rate_limiter.dart`** (NEW)

```dart
import 'dart:async';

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
```

---

## 7. ENHANCED ADMIN HOME SCREEN

**File: `lib/view/screen/admin/admin_home_screen.dart`** (Key Updates)

```dart
// Add const for menu items
const List<MenuItemData> _adminMenuItems = [
  MenuItemData(
    route: '/admin/dashboard',
    label: 'Dashboard',
    icon: Icons.dashboard,
  ),
  MenuItemData(
    route: '/admin/categories',
    label: 'Categories',
    icon: Icons.category,
  ),
  MenuItemData(
    route: '/admin/products',
    label: 'Products',
    icon: Icons.shopping_bag,
  ),
  MenuItemData(
    route: '/admin/orders',
    label: 'Orders',
    icon: Icons.receipt,
  ),
  MenuItemData(
    route: '/admin/users',
    label: 'Users',
    icon: Icons.people,
  ),
  MenuItemData(
    route: '/admin/banners',
    label: 'Banners',
    icon: Icons.image,
  ),
  MenuItemData(
    route: '/admin/reviews',
    label: 'Reviews',
    icon: Icons.star,
  ),
];

class MenuItemData {
  final String route;
  final String label;
  final IconData icon;

  const MenuItemData({
    required this.route,
    required this.label,
    required this.icon,
  });
}

// In AdminHomeScreen build method
// Use const for menu items and add proper refresh functionality
```

---

## 🚀 IMPLEMENTATION CHECKLIST

### Immediate Actions (Week 1)
- [ ] Copy ApiConfig class to project
- [ ] Update crud.dart with improved error handling
- [ ] Update login_controller.dart with input validation
- [ ] Update cached_image.dart with optimizations
- [ ] Add RateLimiter utility

### Follow-up Actions (Week 2)
- [ ] Update all admin controllers with improved disposal
- [ ] Implement pagination for all list screens
- [ ] Move tokens to SecureStorage
- [ ] Add error logging service
- [ ] Configure certificate pinning

### Testing (Week 3-4)
- [ ] Test all API endpoints with new error handling
- [ ] Test image loading and caching
- [ ] Test rate limiting
- [ ] Performance testing with large datasets

---
