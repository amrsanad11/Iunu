import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:adiunu/core/class/cache_manager.dart';
import 'package:adiunu/core/services/secure_storage.dart';
import 'package:adiunu/core/services/token_manager.dart';
// import 'package:iunu/data/datasource/remote/auth.dart';

class MyServices extends GetxService {
  late SharedPreferences sharedPreferences;
  late CacheManager cacheManager;

  Future<MyServices> init() async {
    // await Firebase.initializeApp();
    sharedPreferences = await SharedPreferences.getInstance();
    cacheManager = CacheManager(sharedPreferences);
    return this;
  }
}

initialServices() async {
  await Get.putAsync(() => MyServices().init());
  await Get.putAsync(() => SecureStorage().init());
  // await Get.putAsync(() => Auth().init());
  await Get.putAsync(() => TokenManager().init());
}
