import 'package:get/get.dart';
import '../../controller/auth/login_controller.dart';
import '../../controller/auth/verify_code_controller.dart';
import '../../controller/auth/forget_password_controller.dart';
import '../../controller/auth/reset_password_controller.dart';
import 'package:adiunu/core/class/crud.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(Crud());
    Get.lazyPut<LoginController>(() => LoginController());
  }
}

class VerifyCodeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(Crud());
    Get.lazyPut<VerifyCodeController>(() => VerifyCodeController());
  }
}

class ForgetPasswordBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(Crud());
    Get.lazyPut<ForgetPasswordController>(() => ForgetPasswordController());
  }
}

class ResetPasswordBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(Crud());
    Get.lazyPut<ResetPasswordController>(() => ResetPasswordController());
  }
}
