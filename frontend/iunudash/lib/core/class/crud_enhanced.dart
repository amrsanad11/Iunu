import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/class/cache_manager.dart';
import 'package:iunudash/core/class/retry_policy.dart';
import 'package:iunudash/core/functions/checkinternet.dart';
import 'package:iunudash/core/services/services.dart';
import 'package:iunudash/core/services/token_manager.dart';

/// Enhanced CRUD class with caching and retry logic
class CrudEnhanced {
  MyServices services = Get.find();
  final CacheManager? _cacheManager;
  final RetryPolicy _retryPolicy;
  final TokenManager? _tokenManager;

  CrudEnhanced({
    CacheManager? cacheManager,
    RetryPolicy retryPolicy = const RetryPolicy(),
    TokenManager? tokenManager,
  }) : _cacheManager = cacheManager,
       _retryPolicy = retryPolicy,
       _tokenManager = tokenManager;

  Map<String, String> get _headers => {
    "Accept": "application/json",
    "Content-Type": "application/json",
    if (services.sharedPreferences.getString("token") != null)
      "Authorization":
          "Bearer ${services.sharedPreferences.getString("token")}",
  };

  // -------------------  HANDLE RESPONSE  -------------------
  Either<StatusRequest, Map<String, dynamic>> _handleResponse(
    http.Response response,
  ) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      try {
        final body = jsonDecode(response.body);
        return Right(body);
      } catch (_) {
        return Left(StatusRequest.serverfailure);
      }
    }

    switch (response.statusCode) {
      case 401:
        // Token expired, try to refresh
        _handleUnauthorized();
        return Left(StatusRequest.unauthorized);
      case 403:
        return Left(StatusRequest.forbidden);
      case 404:
        return Left(StatusRequest.notfound);
      case 500:
      case 502:
      case 503:
        return Left(StatusRequest.serverfailure);
      default:
        return Left(StatusRequest.failure);
    }
  }

  /// Handle 401 unauthorized by refreshing token
  Future<void> _handleUnauthorized() async {
    if (_tokenManager != null) {
      await _tokenManager?.refreshAccessToken();
      // Update token for next request
      var token = await _tokenManager?.getAccessToken();
      services.sharedPreferences.setString("token", token!);
    }
  }

  // -------------------  GET WITH CACHE -------------------
  Future<Either<StatusRequest, Map>> getData(
    String url, {
    Duration? cacheTTL,
    bool forceRefresh = false,
  }) async {
    // Generate cache key
    final cacheKey = CacheManager.generateKey(url);

    // Try to get from cache first
    if (!forceRefresh && _cacheManager != null && cacheTTL != null) {
      final cached = await _cacheManager?.get(cacheKey);
      if (cached != null) {
        try {
          final data = jsonDecode(cached);
          print('✅ Cache HIT: $url');
          return Right(data);
        } catch (e) {
          print('❌ Cache decode error: $e');
        }
      }
    }

    // Cache miss, fetch from network with retry
    return await _retryPolicy.execute(() async {
      try {
        if (!await checkInternet()) {
          return Left(StatusRequest.offlinefailure);
        }

        final response = await http
            .get(Uri.parse(url), headers: _headers)
            .timeout(const Duration(seconds: 10));

        final result = _handleResponse(response);

        // Cache successful response
        if (result.isRight() && _cacheManager != null && cacheTTL != null) {
          result.fold((l) => null, (r) async {
            await _cacheManager?.set(cacheKey, jsonEncode(r), cacheTTL);
            print('💾 Cached: $url for ${cacheTTL.inMinutes}min');
          });
        }

        return result;
      } catch (e) {
        if (e is SocketException) return Left(StatusRequest.offlinefailure);
        if (e is TimeoutException) return Left(StatusRequest.timeout);
        return Left(StatusRequest.failure);
      }
    });
  }

  // -------------------  GET WITH PARAMS AND CACHE -------------------
  Future<Either<StatusRequest, Map>> getDataparam(
    String baseUrl, {
    Map<String, dynamic>? params,
    Duration? cacheTTL,
    bool forceRefresh = false,
  }) async {
    // Generate cache key including params
    final cacheKey = CacheManager.generateKey(baseUrl, params);

    // Try to get from cache first
    if (!forceRefresh && _cacheManager != null && cacheTTL != null) {
      final cached = await _cacheManager?.get(cacheKey);
      if (cached != null) {
        try {
          final data = jsonDecode(cached);
          print('✅ Cache HIT: $baseUrl');
          return Right(data);
        } catch (e) {
          print('❌ Cache decode error: $e');
        }
      }
    }

    // Cache miss, fetch from network with retry
    return await _retryPolicy.execute(() async {
      try {
        if (!await checkInternet()) {
          return Left(StatusRequest.offlinefailure);
        }

        final uri = Uri.parse(baseUrl).replace(
          queryParameters: params?.map(
            (key, value) => MapEntry(key, value.toString()),
          ),
        );

        print("GET URL: $uri");

        final response = await http
            .get(uri, headers: _headers)
            .timeout(const Duration(seconds: 10));

        final result = _handleResponse(response);

        // Cache successful response
        if (result.isRight() && _cacheManager != null && cacheTTL != null) {
          result.fold((l) => null, (r) async {
            await _cacheManager?.set(cacheKey, jsonEncode(r), cacheTTL);
            print('💾 Cached: $baseUrl for ${cacheTTL.inMinutes}min');
          });
        }

        return result;
      } catch (e) {
        if (e is SocketException) return Left(StatusRequest.offlinefailure);
        if (e is TimeoutException) return Left(StatusRequest.timeout);
        return Left(StatusRequest.failure);
      }
    });
  }

  // -------------------  POST (JSON) WITH RETRY -------------------
  Future<Either<StatusRequest, Map>> postData(
    String url,
    Map<String, dynamic> data,
  ) async {
    return await _retryPolicy.execute(() async {
      try {
        if (!await checkInternet()) {
          return Left(StatusRequest.offlinefailure);
        }

        final response = await http
            .post(Uri.parse(url), headers: _headers, body: jsonEncode(data))
            .timeout(const Duration(seconds: 12));

        final result = _handleResponse(response);

        // Invalidate related cache on successful mutation
        if (result.isRight() && _cacheManager != null) {
          // Clear cache for this endpoint
          await _cacheManager?.delete(CacheManager.generateKey(url));
        }

        return result;
      } catch (e) {
        if (e is SocketException) return Left(StatusRequest.offlinefailure);
        if (e is HttpException) return Left(StatusRequest.serverfailure);
        if (e is TimeoutException) return Left(StatusRequest.timeout);
        return Left(StatusRequest.failure);
      }
    });
  }

  // -------------------  PUT (JSON) WITH RETRY -------------------
  Future<Either<StatusRequest, Map>> putData(
    String url,
    Map<String, dynamic> data,
  ) async {
    return await _retryPolicy.execute(() async {
      try {
        if (!await checkInternet()) {
          return Left(StatusRequest.offlinefailure);
        }

        final response = await http
            .put(Uri.parse(url), headers: _headers, body: jsonEncode(data))
            .timeout(const Duration(seconds: 12));

        final result = _handleResponse(response);

        // Invalidate cache on successful mutation
        if (result.isRight() && _cacheManager != null) {
          await _cacheManager?.delete(CacheManager.generateKey(url));
        }

        return result;
      } catch (_) {
        return Left(StatusRequest.failure);
      }
    });
  }

  // -------------------  DELETE WITH RETRY -------------------
  Future<Either<StatusRequest, Map>> deleteData(String url) async {
    return await _retryPolicy.execute(() async {
      try {
        if (!await checkInternet()) {
          return Left(StatusRequest.offlinefailure);
        }

        final response = await http
            .delete(Uri.parse(url), headers: _headers)
            .timeout(const Duration(seconds: 10));

        final result = _handleResponse(response);

        // Invalidate cache on successful deletion
        if (result.isRight() && _cacheManager != null) {
          await _cacheManager?.delete(CacheManager.generateKey(url));
        }

        return result;
      } catch (_) {
        return Left(StatusRequest.failure);
      }
    });
  }

  // -------------------  MULTIPART WITH RETRY -------------------
  Future<Either<StatusRequest, Map<String, dynamic>>> postMultipart(
    String url,
    Map<String, String> fields,
    Map<String, File> files,
  ) async {
    return await _retryPolicy.execute(() async {
      try {
        if (!await checkInternet()) {
          return Left(StatusRequest.offlinefailure);
        }

        var uri = Uri.parse(url);
        var request = http.MultipartRequest("POST", uri);

        if (services.sharedPreferences.getString("token") != null) {
          request.headers["Authorization"] =
              "Bearer ${services.sharedPreferences.getString("token")}";
        }

        request.fields.addAll(fields);

        for (var entry in files.entries) {
          if (await entry.value.exists()) {
            request.files.add(
              await http.MultipartFile.fromPath(entry.key, entry.value.path),
            );
          }
        }

        final streamed = await request.send();
        final response = await http.Response.fromStream(streamed);

        final result = _handleResponse(response);

        // Invalidate cache on successful upload
        if (result.isRight() && _cacheManager != null) {
          await _cacheManager?.delete(CacheManager.generateKey(url));
        }

        return result;
      } catch (e) {
        return Left(StatusRequest.failure);
      }
    });
  }
}

/// Factory to create CrudEnhanced with dependencies
CrudEnhanced createCrud() {
  try {
    final myServices = Get.find<MyServices>();
    final tokenManager = Get.find<TokenManager>();

    return CrudEnhanced(
      cacheManager: myServices.cacheManager,
      retryPolicy: const RetryPolicy(config: RetryConfig.standard),
      tokenManager: tokenManager,
    );
  } catch (e) {
    // Fallback if services not initialized
    return CrudEnhanced();
  }
}
