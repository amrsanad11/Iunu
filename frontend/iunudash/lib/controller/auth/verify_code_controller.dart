import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/functions/handlingdata.dart';
import 'package:iunudash/core/services/services.dart';
import 'package:iunudash/data/datasource/remote/auth/auth_data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class VerifyCodeController extends GetxController {
  late TextEditingController verifyCode;

  String? email;
  StatusRequest statusRequest = StatusRequest.none;

  AuthData authData = AuthData(Get.find());
  MyServices myServices = Get.find();

  @override
  void onInit() {
    email =
        Get.arguments?['email'] ??
        myServices.sharedPreferences.getString('email');
    verifyCode = TextEditingController();
    super.onInit();
  }

  Future<void> checkCode() async {
    if (verifyCode.text.isEmpty) {
      Get.defaultDialog(
        title: 'Warning',
        middleText: 'Please enter verification code',
      );
      return;
    }

    statusRequest = StatusRequest.loading;
    update();

    var response = await authData.verifyCode(email!, verifyCode.text);

    statusRequest = handlingData(response);

    if (StatusRequest.success == statusRequest) {
      if (response['status'] == 'success') {
        // For signup verification
        if (Get.currentRoute == '/verifycodesignup') {
          Get.offAllNamed('/successsignup');
        }
        // For password reset verification
        else {
          myServices.sharedPreferences.setString('verified_email', email!);
          Get.offNamed('/resetpassword');
        }
      } else {
        Get.defaultDialog(
          title: 'Warning',
          middleText: response['message'] ?? 'Invalid verification code',
        );
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  Future<void> resendCode() async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await authData.resetReuest(email!);

    statusRequest = handlingData(response);

    if (StatusRequest.success == statusRequest) {
      if (response['status'] == 'success') {
        Get.snackbar(
          'Success',
          'Verification code sent to your email',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.defaultDialog(
          title: 'Warning',
          middleText: response['message'] ?? 'Failed to resend code',
        );
      }
    }
    update();
  }

  @override
  void dispose() {
    verifyCode.dispose();
    super.dispose();
  }
}
