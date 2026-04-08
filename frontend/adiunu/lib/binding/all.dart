import 'package:adiunu/binding/auth/auth_binding.dart';
import 'package:adiunu/binding/profile/change_password_binding.dart';
import 'package:adiunu/core/class/crud.dart';
import 'package:adiunu/core/services/analytics_service.dart';
import 'package:adiunu/core/services/services.dart';
import 'package:adiunu/core/services/token_manager.dart';
import 'package:get/get.dart';

class BindingsAll extends Bindings {
  @override
  void dependencies() {
    Get.put(Crud());
    Get.put(MyServices());
    Get.put(AnalyticsService());
    Get.putAsync(() => TokenManager().init());
    LoginBinding();
    VerifyCodeBinding();
    ForgetPasswordBinding();
    ResetPasswordBinding();
    ChangePasswordBinding();
  }
}
