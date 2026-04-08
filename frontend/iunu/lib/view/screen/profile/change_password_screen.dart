import 'package:iunu/controller/profile/change_password_controller.dart';
import 'package:iunu/core/functions/validinput.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:iunu/view/widget/common/custom_button.dart';
import 'package:iunu/view/widget/common/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iunu/core/class/StatusRequest.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.background
          : AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          'Change Password',
          style: AppTextStyles.h3.copyWith(color: Colors.white),
        ),
      ),
      body: GetBuilder<ChangePasswordController>(
        builder: (controller) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),

                // Current Password
                CustomTextField(
                  controller: controller.currentPasswordController,
                  labelText: 'Current Password',
                  hintText: 'Enter current password',
                  prefixIcon: const Icon(Icons.lock),
                  obscureText: !controller.isCurrentPasswordVisible,
                  suffixIcon: IconButton(
                    icon: Icon(
                      controller.isCurrentPasswordVisible
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: controller.toggleCurrentPasswordVisibility,
                  ),
                  validator: (value) => validInput(value!, 6, 30, 'password'),
                ),
                const SizedBox(height: 16),

                // New Password
                CustomTextField(
                  controller: controller.newPasswordController,
                  labelText: 'New Password',
                  hintText: 'Enter new password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  obscureText: !controller.isNewPasswordVisible,
                  suffixIcon: IconButton(
                    icon: Icon(
                      controller.isNewPasswordVisible
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: controller.toggleNewPasswordVisibility,
                  ),
                  validator: (value) => validInput(value!, 6, 30, 'password'),
                ),
                const SizedBox(height: 16),

                // Confirm Password
                CustomTextField(
                  controller: controller.confirmPasswordController,
                  labelText: 'Confirm New Password',
                  hintText: 'Re-enter new password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  obscureText: !controller.isConfirmPasswordVisible,
                  suffixIcon: IconButton(
                    icon: Icon(
                      controller.isConfirmPasswordVisible
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: controller.toggleConfirmPasswordVisibility,
                  ),
                  validator: (value) => validInput(value!, 6, 30, 'password'),
                ),
                const SizedBox(height: 32),

                // Change Password Button
                CustomButton(
                  text: 'Change Password',
                  onPressed: controller.changePassword,
                  isLoading: controller.statusRequest.isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
