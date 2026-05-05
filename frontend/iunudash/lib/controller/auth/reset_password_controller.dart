import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/functions/handlingdata.dart';
import 'package:iunudash/core/services/services.dart';
import 'package:iunudash/data/datasource/remote/auth/auth_data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ResetPasswordController extends GetxController {
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late TextEditingController password;
  late TextEditingController confirmPassword;

  bool isShowPassword = true;
  bool isShowConfirmPassword = true;
  String? email;
  StatusRequest statusRequest = StatusRequest.none;

  AuthData authData = AuthData(Get.find());
  MyServices myServices = Get.find();

  @override
  void onInit() {
    email = myServices.sharedPreferences.getString('verified_email');
    password = TextEditingController();
    confirmPassword = TextEditingController();
    super.onInit();
  }

  void showPassword() {
    isShowPassword = !isShowPassword;
    update();
  }

  void showConfirmPassword() {
    isShowConfirmPassword = !isShowConfirmPassword;
    update();
  }

  Future<void> resetPassword() async {
    if (formKey.currentState!.validate()) {
      if (password.text != confirmPassword.text) {
        Get.defaultDialog(
          title: 'Warning',
          middleText: 'Passwords do not match',
        );
        return;
      }

      statusRequest = StatusRequest.loading;
      update();

      // Note: Backend expects user_id, but we only have email from verification
      // This might need adjustment based on actual backend implementation
      var response = await authData.resetPassword(email!, password.text);

      statusRequest = handlingData(response);

      if (StatusRequest.success == statusRequest) {
        if (response['status'] == 'success') {
          myServices.sharedPreferences.remove('verified_email');
          Get.offAllNamed('/successreserpass');
        } else {
          Get.defaultDialog(
            title: 'Warning',
            middleText: response['message'] ?? 'Password reset failed',
          );
          statusRequest = StatusRequest.failure;
        }
      }
      update();
    }
  }

  @override
  void dispose() {
    password.dispose();
    confirmPassword.dispose();
    super.dispose();
  }
}
