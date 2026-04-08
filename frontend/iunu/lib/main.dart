import 'package:iunu/binding/all.dart';
import 'package:iunu/binding/home/home_binding.dart';
import 'package:iunu/core/constant/routes.dart';
import 'package:iunu/core/services/analytics_service.dart';
import 'package:iunu/core/services/services.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:iunu/routes.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  // await Firebase.initializeApp();

  // Initialize services
  await initialServices();

  // Set preferred orientations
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

  runApp(const IunuApp());
}

Future<void> initialServices() async {
  // Initialize shared preferences
  await Get.putAsync(() => MyServices().init());

  // Initialize analytics
  await Get.putAsync(() => AnalyticsService().init());
}

class IunuApp extends StatelessWidget {
  const IunuApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final MyServices myServices = Get.find();
    final AnalyticsService analyticsService = Get.find();

    // Determine initial route
    String initialRoute = _getInitialRoute(myServices);

    return GetMaterialApp(
      title: 'MYPLAZA',
      debugShowCheckedModeBanner: false,

      // Theme
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: AppColors.surface,
          background: AppColors.background,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.primary,
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
          titleTextStyle: AppTextStyles.h3.copyWith(color: Colors.white),
        ),
        textTheme: TextTheme(
          displayLarge: AppTextStyles.h1,
          displayMedium: AppTextStyles.h2,
          displaySmall: AppTextStyles.h3,
          bodyLarge: AppTextStyles.bodyLarge,
          bodyMedium: AppTextStyles.bodyMedium,
          bodySmall: AppTextStyles.bodySmall,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.accent),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.accent, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.primary, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.error),
          ),
        ),
      ),

      // Navigation
      initialRoute: initialRoute,
      getPages: AppPages,
      initialBinding: BindingsAll(),
      // Analytics observer
      // navigatorObservers: [analyticsService.observer],

      // Translations (if needed)
      // locale: Get.deviceLocale,
      // fallbackLocale: const Locale('en', 'US'),
      // translations: AppTranslations(),
    );
  }

  String _getInitialRoute(MyServices myServices) {
    // Check if onboarding is completed
    bool onboardingCompleted =
        myServices.sharedPreferences.getBool('onboarding_completed') ?? false;

    if (!onboardingCompleted) {
      return AppRoutes.onboarding;
    }

    // Check if user is logged in
    String? token = myServices.sharedPreferences.getString('token');

    if (token != null && token.isNotEmpty) {
      return AppRoutes.mainNavigation;
    }

    return AppRoutes.login;
  }
}
