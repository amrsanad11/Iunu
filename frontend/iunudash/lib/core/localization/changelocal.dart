import 'package:iunudash/core/constant/apptheme.dart';
import 'package:iunudash/core/services/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LocaleController extends GetxController {
  Locale? language;
  MyServices myServices = Get.find();
  ThemeData theme = themeEnglish;

  @override
  void onInit() {
    Firebase.initializeApp();
    String? prefslang = myServices.sharedPreferences.getString("lang");
    if (prefslang == null) {
      // أول مرة يفتح التطبيق → خد لغة الجهاز
      Locale deviceLocale = Get.deviceLocale ?? const Locale("en");
      theme = deviceLocale.languageCode == "en" ? themeEnglish : themeArabic;
      changeLanguage(deviceLocale.languageCode);
    } else {
      // لو فيه لغة محفوظة
      changeLanguage(prefslang);
    }
    super.onInit();
  }

  void changeLanguage(String lang) {
    language = Locale(lang);
    myServices.sharedPreferences.setString("lang", lang);

    if (lang == "en") {
      theme = themeEnglish;
    } else {
      theme = themeArabic;
    }
    Get.changeTheme(theme);
    Get.updateLocale(language!);
  }
}
