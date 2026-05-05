import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iunudash/core/services/services.dart';

class ThemeController extends GetxController {
  late MyServices myServices;
  
  final Rx<ThemeMode> themeMode = ThemeMode.system.obs;
  
  @override
  void onInit() {
    super.onInit();
    myServices = Get.find();
    _loadThemePreference();
  }
  
  void _loadThemePreference() {
    String? savedTheme = myServices.sharedPreferences.getString('theme_mode');
    
    if (savedTheme != null) {
      if (savedTheme == 'dark') {
        themeMode.value = ThemeMode.dark;
      } else if (savedTheme == 'light') {
        themeMode.value = ThemeMode.light;
      } else {
        themeMode.value = ThemeMode.system;
      }
    }
  }
  
  void setThemeMode(ThemeMode mode) {
    themeMode.value = mode;
    
    // Save preference
    if (mode == ThemeMode.dark) {
      myServices.sharedPreferences.setString('theme_mode', 'dark');
    } else if (mode == ThemeMode.light) {
      myServices.sharedPreferences.setString('theme_mode', 'light');
    } else {
      myServices.sharedPreferences.setString('theme_mode', 'system');
    }
  }
  
  void toggleTheme() {
    if (themeMode.value == ThemeMode.dark) {
      setThemeMode(ThemeMode.light);
    } else if (themeMode.value == ThemeMode.light) {
      setThemeMode(ThemeMode.system);
    } else {
      setThemeMode(ThemeMode.dark);
    }
  }
  
  bool get isDarkMode => themeMode.value == ThemeMode.dark;
  bool get isLightMode => themeMode.value == ThemeMode.light;
}
