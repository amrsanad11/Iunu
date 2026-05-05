import 'dart:io';

import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/constant/routes.dart';
import 'package:iunudash/core/functions/handlingdata.dart';
import 'package:iunudash/core/services/services.dart';
import 'package:iunudash/data/datasource/remote/auth/auth_data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class RegisterController extends GetxController {
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late TextEditingController username;
  late TextEditingController email;
  late TextEditingController phone;
  late TextEditingController password;
  late TextEditingController confirmPassword;

  bool isShowPassword = true;
  bool isShowConfirmPassword = true;
  StatusRequest statusRequest = StatusRequest.none;

  AuthData authData = AuthData(Get.find());
  MyServices myServices = Get.find();

  @override
  void onInit() {
    username = TextEditingController();
    email = TextEditingController();
    phone = TextEditingController();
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

  Future<void> signUp(XFile? avatar) async {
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

      var response = await authData.signUp(
        username.text,
        email.text,
        password.text,
        phone.text,
        avatar,
      );

      statusRequest = handlingData(response);

      if (StatusRequest.success == statusRequest) {
        if (response['status'] == 'success') {
          // Save email for verification
          myServices.sharedPreferences.setString('email', email.text);

          Get.offNamed(AppRoutes.verifycodesignup);
        } else {
          Get.defaultDialog(
            title: 'Warning',
            middleText: response['message'] ?? 'Registration failed',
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
    username.dispose();
    email.dispose();
    phone.dispose();
    password.dispose();
    confirmPassword.dispose();
    super.dispose();
  }
}
