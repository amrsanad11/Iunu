import 'package:iunu/binding/all.dart';
import 'package:iunu/binding/home/home_binding.dart';
import 'package:iunu/core/constant/routes.dart';
import 'package:iunu/core/services/analytics_service.dart';
import 'package:iunu/core/services/services.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:iunu/core/theme/app_theme.dart';
import 'package:iunu/controller/settings/theme_controller.dart';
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
    final ThemeController themeController = Get.put(ThemeController());

    // Determine initial route
    String initialRoute = _getInitialRoute(myServices);

    return GetMaterialApp(
      title: 'MYPLAZA',
      debugShowCheckedModeBanner: false,

      // Theme with reactive updates
      themeMode: themeController.themeMode.value,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,

      // Navigation
      initialRoute: initialRoute,
      getPages: AppPages,
      initialBinding: BindingsAll(),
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
