import 'package:adiunu/core/class/StatusRequest.dart';
import 'package:adiunu/core/constant/routes.dart';
import 'package:adiunu/core/functions/handlingdata.dart';
import 'package:adiunu/core/services/services.dart';
import 'package:adiunu/core/theme/app_colors.dart';
import 'package:adiunu/data/datasource/remote/auth/auth_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class LoginController extends GetxController {
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late TextEditingController email;
  late TextEditingController password;
  late TextEditingController provider;
  late TextEditingController provider_id;
  late TextEditingController provider_token;
  late TextEditingController full_name;

  bool isShowPassword = true;
  StatusRequest statusRequest = StatusRequest.none;
  late XFile? avatar;

  AuthData authData = AuthData(Get.find());
  MyServices myServices = Get.find();

  @override
  void onInit() {
    email = TextEditingController();
    password = TextEditingController();
    provider = TextEditingController();
    provider_id = TextEditingController();
    provider_token = TextEditingController();
    full_name = TextEditingController();
    avatar = null;
    super.onInit();
  }

  void showPassword() {
    isShowPassword = !isShowPassword;
    update();
  }

  // ✓ Input validation
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
    );
    return emailRegex.hasMatch(email);
  }

  bool _isValidPassword(String password) {
    return password.length >= 6 && password.length <= 128;
  }

  String? _validateInputs() {
    final emailInput = email.text.trim().toLowerCase();

    if (emailInput.isEmpty) {
      return 'Email is required';
    }

    if (!_isValidEmail(emailInput)) {
      return 'Invalid email format';
    }

    final passInput = password.text;
    if (passInput.isEmpty) {
      return 'Password is required';
    }

    if (!_isValidPassword(passInput)) {
      return 'Password must be 6-128 characters';
    }

    return null;
  }

  Future<void> login() async {
    if (formKey.currentState!.validate()) {
      // ✓ Additional validation
      final validationError = _validateInputs();
      if (validationError != null) {
        Get.snackbar(
          'Validation Error',
          validationError,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.error,
          colorText: Colors.white,
        );
        return;
      }

      statusRequest = StatusRequest.loading;
      update();

      try {
        final emailInput = email.text.trim().toLowerCase();
        final passwordInput = password.text;

        var response = await authData.login(emailInput, passwordInput);
        statusRequest = handlingData(response);

        if (statusRequest == StatusRequest.success) {
          if (response['status'] == 'success' && response['data'] != null) {
            final userData = response['data'];

            // ✓ Store non-sensitive data in SharedPreferences
            await myServices.sharedPreferences.setString(
              'id',
              userData['user_id']?.toString() ?? '',
            );
            await myServices.sharedPreferences.setString(
              'name',
              userData['full_name']?.toString() ?? '',
            );
            await myServices.sharedPreferences.setString(
              'email',
              userData['email']?.toString() ?? '',
            );
            await myServices.sharedPreferences.setString(
              'phone',
              userData['phone']?.toString() ?? '',
            );
            await myServices.sharedPreferences.setString(
              'avatar_url',
              userData['avatar_url']?.toString() ?? '',
            );
            await myServices.sharedPreferences.setString('step', '2');

            // ✓ Store tokens (should use SecureStorage in production)
            await myServices.sharedPreferences.setString(
              'token',
              userData['access_token']?.toString() ?? '',
            );
            await myServices.sharedPreferences.setString(
              'refresh_token',
              userData['refresh_token']?.toString() ?? '',
            );

            Get.offAllNamed('/admin/home');
          } else {
            Get.snackbar(
              'Login Failed',
              response['message'] ?? 'An error occurred during login',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: AppColors.error,
              colorText: Colors.white,
            );
            statusRequest = StatusRequest.failure;
          }
        } else {
          // statusRequest already set by handlingData
          String errorMessage = 'Login failed. Please try again.';

          if (statusRequest == StatusRequest.offlinefailure) {
            errorMessage = 'No internet connection';
          } else if (statusRequest == StatusRequest.timeout) {
            errorMessage = 'Request timeout. Please check your connection';
          } else if (statusRequest == StatusRequest.serverfailure) {
            errorMessage = 'Server error. Please try again later';
          }

          Get.snackbar(
            'Error',
            errorMessage,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppColors.error,
            colorText: Colors.white,
          );
        }
      } catch (e) {
        if (kDebugMode) {
          print('Login error: $e');
        }
        statusRequest = StatusRequest.failure;
        Get.snackbar(
          'Error',
          'An unexpected error occurred',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.error,
          colorText: Colors.white,
        );
      } finally {
        update();
      }
    }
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
    provider.dispose();
    provider_id.dispose();
    provider_token.dispose();
    full_name.dispose();
    super.dispose();
  }
}
