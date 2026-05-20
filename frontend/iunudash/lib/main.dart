import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iunudash/controller/settings/theme_controller.dart';
import 'package:iunudash/core/services/analytics_service.dart';
import 'package:iunudash/core/services/services.dart';
import 'package:iunudash/core/services/error_handler.dart';
import 'package:iunudash/core/theme/app_theme.dart';
import 'package:iunudash/routes/routes.dart';
import 'package:iunudash/core/constant/routes.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Setup global error handlers
    GlobalErrorHandler.setupErrorHandlers();

    try {
      await initialServices(); // Initialize services before running the app
      
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);

      // Set system UI overlay style
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('❌ Error during app initialization: $e');
      debugPrint('$stackTrace');
      // Continue running app even if initialization fails
    }

    runApp(const MyApp());
  }, (error, stackTrace) {
    debugPrint('❌ Uncaught error in runZonedGuarded: $error');
    debugPrint('$stackTrace');
    
    final errorHandler = ErrorHandler();
    errorHandler.handleError(
      error: error,
      stackTrace: stackTrace,
      title: 'Critical Error',
      message: 'A critical error occurred, but the app will continue running.',
    );
  });
}

Future<void> initialServices() async {
  try {
    // Initialize shared preferences
    await Get.putAsync(() => MyServices().init());
  } catch (e, stackTrace) {
    debugPrint('❌ Error initializing MyServices: $e');
    debugPrint('$stackTrace');
    // Continue anyway - app can work without some services
  }

  try {
    // Initialize analytics
    await Get.putAsync(() => AnalyticsService().init());
  } catch (e, stackTrace) {
    debugPrint('❌ Error initializing AnalyticsService: $e');
    debugPrint('$stackTrace');
    // Continue anyway - analytics is not critical
  }

  // Initialize error handler as GetX service
  try {
    Get.put(ErrorHandler());
  } catch (e, stackTrace) {
    debugPrint('❌ Error initializing ErrorHandler: $e');
    debugPrint('$stackTrace');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    try {
      final MyServices myServices = Get.find();
      final AnalyticsService analyticsService = Get.find();
      final ThemeController themeController = Get.put(ThemeController());

      String initialRoute = _getInitialRoute(myServices);

      return ScreenUtilInit(
        designSize: const Size(360, 690),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return GetMaterialApp(
            title: 'IUNU Dashboard',
            debugShowCheckedModeBanner: false,

            // Theme Configuration
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeController.themeMode.value,

            // Localization
            translations: null, // Add your translation class here if needed
            locale: const Locale('en', 'US'),
            fallbackLocale: const Locale('en', 'US'),

            // Routing
            initialRoute: initialRoute,
            getPages: AppPages,

            // Error handling with custom error widget
            builder: (context, widget) {
              ErrorWidget.builder = (FlutterErrorDetails errorDetails) {
                return _buildErrorWidget(errorDetails);
              };
              return widget ?? const SizedBox();
            },

            // Global settings
            defaultTransition: Transition.cupertino,
            transitionDuration: const Duration(milliseconds: 300),
          );
        },
      );
    } catch (e, stackTrace) {
      debugPrint('❌ Error building MyApp: $e');
      debugPrint('$stackTrace');
      
      // Return a minimal app that won't crash
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text('Application Error'),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    'An error occurred during app initialization:\n$e',
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  String _getInitialRoute(MyServices myServices) {
    try {
      // Check if onboarding is completed
      bool onboardingCompleted =
          myServices.sharedPreferences.getBool('onboarding_completed') ?? false;

      if (!onboardingCompleted) {
        return AppRoutes.onboarding;
      }

      // Check if user is logged in
      String? token = myServices.sharedPreferences.getString('token');

      if (token != null && token.isNotEmpty) {
        return AppRoutes.home;
      }

      return AppRoutes.login;
    } catch (e, stackTrace) {
      debugPrint('❌ Error getting initial route: $e');
      debugPrint('$stackTrace');
      // Default to login screen on error
      return AppRoutes.login;
    }
  }

  /// Build custom error widget for Flutter errors
  static Widget _buildErrorWidget(FlutterErrorDetails errorDetails) {
    try {
      final errorHandler = Get.find<ErrorHandler>();
      errorHandler.handleError(
        error: errorDetails.exception,
        stackTrace: errorDetails.stack,
        title: 'Flutter Error',
        message: 'An unexpected UI error occurred.',
        showDialog: false,
      );
    } catch (_) {
      // ErrorHandler not available
    }

    return Material(
      child: Container(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              const SizedBox(height: 24),
              Text(
                'Oops! Something Went Wrong',
                style: Theme.of(Get.context!).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'The app encountered an error. Please try restarting the app.',
                style: Theme.of(Get.context!).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  // Try to navigate to home or login
                  try {
                    Get.offAllNamed(AppRoutes.home);
                  } catch (_) {
                    try {
                      Get.offAllNamed(AppRoutes.login);
                    } catch (_) {
                      // If navigation fails, just rebuild
                    }
                  }
                },
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Light Theme
ThemeData _buildLightTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF6366F1),
      brightness: Brightness.light,
    ),

    // AppBar Theme
    appBarTheme: AppBarTheme(
      backgroundColor: const Color(0xFF6366F1),
      foregroundColor: Colors.white,
      elevation: 2,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 20.sp,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    ),

    // Text Themes
    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontSize: 32.sp,
        fontWeight: FontWeight.bold,
        color: const Color(0xFF1F2937),
      ),
      displayMedium: TextStyle(
        fontSize: 28.sp,
        fontWeight: FontWeight.bold,
        color: const Color(0xFF1F2937),
      ),
      headlineLarge: TextStyle(
        fontSize: 24.sp,
        fontWeight: FontWeight.bold,
        color: const Color(0xFF1F2937),
      ),
      headlineMedium: TextStyle(
        fontSize: 20.sp,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF1F2937),
      ),
      headlineSmall: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF374151),
      ),
      bodyLarge: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF374151),
      ),
      bodyMedium: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF6B7280),
      ),
      bodySmall: TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF9CA3AF),
      ),
    ),

    // Button Themes
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF6366F1),
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
        elevation: 2,
      ),
    ),

    // Input Decoration Theme
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF3F4F6),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      hintStyle: TextStyle(fontSize: 14.sp, color: const Color(0xFF9CA3AF)),
    ),

    // Card Theme
    cardTheme: CardThemeData(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      color: Colors.white,
    ),
  );
}

// Dark Theme
ThemeData _buildDarkTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF6366F1),
      brightness: Brightness.dark,
    ),

    appBarTheme: AppBarTheme(
      backgroundColor: const Color(0xFF1F2937),
      foregroundColor: Colors.white,
      elevation: 2,
      centerTitle: true,
    ),

    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontSize: 32.sp,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
      headlineMedium: TextStyle(
        fontSize: 20.sp,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      bodyMedium: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
        color: const Color(0xFFD1D5DB),
      ),
    ),
  );
}

// 404 Not Found Screen
class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Page Not Found'),
        backgroundColor: const Color(0xFF6366F1),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 80.sp, color: Colors.red),
            SizedBox(height: 16.h),
            Text(
              '404 - Page Not Found',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            SizedBox(height: 8.h),
            Text(
              'The page you are looking for does not exist.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: () => Get.offAllNamed(AppRoutes.dashboards),
              child: const Text('Go to Home'),
            ),
          ],
        ),
      ),
    );
  }
}
