import 'dart:io';

import 'package:iunudash/controller/auth/register_controller.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/class/handlingdataview.dart';
import 'package:iunudash/core/functions/validinput.dart';
import 'package:iunudash/view/widget/common/custom_button.dart';
import 'package:iunudash/view/widget/common/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iunudash/core/theme/app_colors.dart';
import 'package:iunudash/core/theme/app_text_styles.dart';
import 'package:image_picker/image_picker.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.background
          : AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: GetBuilder<RegisterController>(
          builder: (controller) => HandlingDataView(
            statusRequest: controller.statusRequest,
            widget: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: controller.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text('Create Account', style: AppTextStyles.headlineLarge),
                    const SizedBox(height: 8),
                    Text(
                      'Sign up to get started',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Username Field
                    CustomTextField(
                      hintText: 'Full Name',
                      controller: controller.username,
                      prefixIcon: Icon(
                        Icons.person_outlined,
                        color: AppColors.textSecondary,
                      ),
                      validator: (val) => validInput(val!, 3, 50, 'username'),
                    ),
                    const SizedBox(height: 16),
                    // Email Field
                    CustomTextField(
                      hintText: 'Email',
                      controller: controller.email,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Icon(
                        Icons.email_outlined,
                        color: AppColors.textSecondary,
                      ),
                      validator: (val) => validInput(val!, 5, 100, 'email'),
                    ),
                    const SizedBox(height: 16),
                    // Phone Field
                    CustomTextField(
                      hintText: 'Phone Number',
                      controller: controller.phone,
                      keyboardType: TextInputType.phone,
                      prefixIcon: Icon(
                        Icons.phone_outlined,
                        color: AppColors.textSecondary,
                      ),
                      validator: (val) => validInput(val!, 10, 15, 'phone'),
                    ),
                    const SizedBox(height: 16),
                    // Password Field
                    CustomTextField(
                      hintText: 'Password',
                      controller: controller.password,
                      obscureText: controller.isShowPassword,
                      prefixIcon: Icon(
                        Icons.lock_outlined,
                        color: AppColors.textSecondary,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          controller.isShowPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.textSecondary,
                        ),
                        onPressed: controller.showPassword,
                      ),
                      validator: (val) => validInput(val!, 6, 30, 'password'),
                    ),
                    const SizedBox(height: 16),
                    // Confirm Password Field
                    CustomTextField(
                      hintText: 'Confirm Password',
                      controller: controller.confirmPassword,
                      obscureText: controller.isShowConfirmPassword,
                      prefixIcon: Icon(
                        Icons.lock_outlined,
                        color: AppColors.textSecondary,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          controller.isShowConfirmPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.textSecondary,
                        ),
                        onPressed: controller.showConfirmPassword,
                      ),
                      validator: (val) {
                        if (val!.isEmpty) return 'Please confirm your password';
                        if (val != controller.password.text) {
                          return 'Passwords do not match';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),
                    // Register Button
                    CustomButton(
                      text: 'Sign Up',
                      onPressed: () async {
                        var image = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                        );
                        await controller.signUp(image);
                      },
                      isLoading: controller.statusRequest.isLoading,
                    ),
                    const SizedBox(height: 24),
                    // Sign In Link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style: AppTextStyles.bodyMedium,
                        ),
                        TextButton(
                          onPressed: controller.goToLogin,
                          child: Text(
                            'Sign In',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
