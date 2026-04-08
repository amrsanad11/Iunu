import 'package:adiunu/binding/all.dart';
import 'package:adiunu/core/constant/routes.dart';
import 'package:adiunu/core/services/analytics_service.dart';
import 'package:adiunu/core/services/services.dart';
import 'package:adiunu/core/theme/app_theme.dart';
import 'package:adiunu/controller/settings/theme_controller.dart';
import 'package:adiunu/routes.dart';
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

  runApp(const IunuAdApp());
}

Future<void> initialServices() async {
  // Initialize shared preferences
  await Get.putAsync(() => MyServices().init());

  // Initialize analytics
  await Get.putAsync(() => AnalyticsService().init());
}

class IunuAdApp extends StatelessWidget {
  const IunuAdApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final MyServices myServices = Get.find();
    Get.find<AnalyticsService>();
    final ThemeController themeController = Get.put(ThemeController());

    // Determine initial route
    String initialRoute = _getInitialRoute(myServices);

    return GetMaterialApp(
      title: 'IUNU',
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
    // Check if user is logged in
    String? token = myServices.sharedPreferences.getString('token');

    if (token != null && token.isNotEmpty) {
      return AppRoutes.adminHome;
    }

    return AppRoutes.login;
  }
}
