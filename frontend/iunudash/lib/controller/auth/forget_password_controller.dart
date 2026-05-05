import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/functions/handlingdata.dart';
import 'package:iunudash/core/services/services.dart';
import 'package:iunudash/data/datasource/remote/auth/auth_data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgetPasswordController extends GetxController {
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late TextEditingController email;

  StatusRequest statusRequest = StatusRequest.none;

  AuthData authData = AuthData(Get.find());
  MyServices myServices = Get.find();

  @override
  void onInit() {
    email = TextEditingController();
    super.onInit();
  }

  Future<void> sendResetCode() async {
    if (formKey.currentState!.validate()) {
      statusRequest = StatusRequest.loading;
      update();

      var response = await authData.resetReuest(email.text);

      statusRequest = handlingData(response);

      if (StatusRequest.success == statusRequest) {
        if (response['status'] == 'success') {
          myServices.sharedPreferences.setString('email', email.text);
          Get.offNamed('/verifycode', arguments: {'email': email.text});
        } else {
          Get.defaultDialog(
            title: 'Warning',
            middleText: response['message'] ?? 'Email not found',
          );
          statusRequest = StatusRequest.failure;
        }
      }
      update();
    }
  }

  void goToLogin() {
    Get.back();
  }

  @override
  void dispose() {
    email.dispose();
    super.dispose();
  }
}
