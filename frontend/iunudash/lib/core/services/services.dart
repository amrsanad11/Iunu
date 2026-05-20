import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:iunudash/core/class/cache_manager.dart';
import 'package:iunudash/core/services/secure_storage.dart';
import 'package:iunudash/core/services/token_manager.dart';
// import 'package:iunudash/data/datasource/remote/auth.dart';

class MyServices extends GetxService {
  late SharedPreferences sharedPreferences;
  late CacheManager cacheManager;
  bool _initialized = false;

  bool get isInitialized => _initialized;

  Future<MyServices> init() async {
    try {
      // await Firebase.initializeApp();
      sharedPreferences = await SharedPreferences.getInstance();
      cacheManager = CacheManager(sharedPreferences);
      _initialized = true;
      debugPrint('✅ MyServices initialized successfully');
    } catch (e, stackTrace) {
      debugPrint('❌ Error initializing MyServices: $e');
      debugPrint('$stackTrace');
      // Initialize with empty/default values to prevent crashes
      try {
        sharedPreferences = await SharedPreferences.getInstance();
        cacheManager = CacheManager(sharedPreferences);
        _initialized = true;
      } catch (retryError) {
        debugPrint('❌ Failed to initialize MyServices even after retry: $retryError');
        // Continue with uninitialized state - app will handle it
        _initialized = false;
      }
    }
    return this;
  }

  /// Safe getter for SharedPreferences
  SharedPreferences get safeSharedPreferences {
    if (_initialized && sharedPreferences != null) {
      return sharedPreferences;
    }
    throw Exception('SharedPreferences not initialized');
  }

  /// Safe getter for CacheManager
  CacheManager get safeCacheManager {
    if (_initialized && cacheManager != null) {
      return cacheManager;
    }
    throw Exception('CacheManager not initialized');
  }
}

initialServices() async {
  try {
    await Get.putAsync(() => MyServices().init());
  } catch (e, stackTrace) {
    debugPrint('❌ Error putting MyServices: $e');
    debugPrint('$stackTrace');
  }

  try {
    await Get.putAsync(() => SecureStorage().init());
  } catch (e, stackTrace) {
    debugPrint('❌ Error putting SecureStorage: $e');
    debugPrint('$stackTrace');
  }

  try {
    // await Get.putAsync(() => Auth().init());
    await Get.putAsync(() => TokenManager().init());
  } catch (e, stackTrace) {
    debugPrint('❌ Error putting TokenManager: $e');
    debugPrint('$stackTrace');
  }
}
