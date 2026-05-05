import 'dart:io';

import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/class/crud.dart';
import 'package:iunudash/core/constant/routes.dart';
import 'package:iunudash/core/functions/handlingdata.dart';
import 'package:iunudash/core/services/services.dart';
import 'package:iunudash/core/theme/app_colors.dart';
import 'package:iunudash/data/datasource/remote/auth/auth_data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class LoginController extends GetxController {
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late TextEditingController email;
  late TextEditingController password;

  bool isShowPassword = true;
  StatusRequest statusRequest = StatusRequest.none;

  AuthData authData = AuthData(Get.find());
  MyServices myServices = Get.find();

  late TextEditingController provider;
  late TextEditingController provider_id;
  late TextEditingController provider_token;
  // late TextEditingController email;
  late TextEditingController full_name;
  late XFile avatar;

  // Crud crud = Get.put(Crud());

  @override
  void onInit() {
    email = TextEditingController();
    password = TextEditingController();
    provider = TextEditingController();
    provider_id = TextEditingController();
    provider_token = TextEditingController();
    full_name = TextEditingController();
    super.onInit();
  }

  void showPassword() {
    isShowPassword = !isShowPassword;
    update();
  }

  Future<void> login() async {
    if (formKey.currentState!.validate()) {
      statusRequest = StatusRequest.loading;
      update();

      var response = await authData.login(email.text, password.text);

      statusRequest = handlingData(response);

      if (StatusRequest.success == statusRequest) {
        if (response['status'] == 'success') {
          // Save user data
          myServices.sharedPreferences.setString(
            'id',
            response['data']['user_id'],
          );
          myServices.sharedPreferences.setString(
            'name',
            response['data']['full_name'],
          );
          myServices.sharedPreferences.setString(
            'email',
            response['data']['email'],
          );
          myServices.sharedPreferences.setString(
            'phone',
            response['data']['phone'],
          );
          myServices.sharedPreferences.setString(
            'token',
            response['data']['access_token'],
          );
          myServices.sharedPreferences.setString(
            'refresh_token',
            response['data']['refresh_token'],
          );
          myServices.sharedPreferences.setString(
            'avatar_url',
            response['data']['avatar_url'] ?? '',
          );
          myServices.sharedPreferences.setString('step', '2');

          Get.offAllNamed(AppRoutes.mainNavigation);
        } else {
          Get.snackbar(
            'Warning',
            response['message'] ?? 'Login failed',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppColors.error,
            colorText: AppColors.secondaryDark,
          );
          statusRequest = StatusRequest.failure;
        }
      }
      update();
    }
  }

  socialLogin() async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await authData.socialLogin(
      provider.text,
      provider_id.text,
      provider_token.text,
      email.text,
      full_name.text,
      avatar,
    );

    statusRequest = handlingData(response);

    if (StatusRequest.success == statusRequest) {
      if (response['status'] == 'success') {
        // Save user data
        myServices.sharedPreferences.setString(
          'id',
          response['data']['user_id'],
        );
        myServices.sharedPreferences.setString(
          'name',
          response['data']['full_name'],
        );
        myServices.sharedPreferences.setString(
          'email',
          response['data']['email'],
        );
        myServices.sharedPreferences.setString(
          'phone',
          response['data']['phone'],
        );
        myServices.sharedPreferences.setString(
          'token',
          response['data']['access_token'],
        );
        myServices.sharedPreferences.setString(
          'refresh_token',
          response['data']['refresh_token'],
        );
        myServices.sharedPreferences.setString('step', '2');

        Get.offAllNamed(AppRoutes.mainNavigation);
      } else {
        Get.snackbar(
          'Warning',
          response['message'] ?? 'Login failed',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.error,
          colorText: AppColors.secondaryDark,
        );
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  void goToSignUp() {
    Get.toNamed(AppRoutes.register);
  }

  void goToForgetPassword() {
    Get.toNamed(AppRoutes.resetpassword);
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }
}
