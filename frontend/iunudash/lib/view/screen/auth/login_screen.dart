import 'package:iunudash/controller/auth/login_controller.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/class/handlingdataview.dart';
import 'package:iunudash/core/functions/validinput.dart';
import 'package:iunudash/view/widget/common/custom_button.dart';
import 'package:iunudash/view/widget/common/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iunudash/core/theme/app_colors.dart';
import 'package:iunudash/core/theme/app_text_styles.dart';
import 'package:iconsax/iconsax.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.background
          : AppColors.backgroundLight,
      body: SafeArea(
        child: GetBuilder<LoginController>(
          builder: (controller) => HandlingDataView(
            statusRequest: controller.statusRequest,
            widget: 
            SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: controller.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),
                    // Logo or App Name
                    Center(
                      child: Icon(
                        Icons.shopping_bag_outlined,
                        size: 80,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Welcome Text
                    Center(
                      child: Text(
                        'Welcome Back!',
                        style: AppTextStyles.headlineLarge,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        'Sign in to continue shopping',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.secondaryDark,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    // Email Field
                    CustomTextField(
                      hintText: 'Email',
                      controller: controller.email,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Icon(
                        Icons.email_outlined,
                        color: AppColors.secondaryDark,
                      ),
                      validator: (val) => validInput(val!, 5, 100, 'email'),
                    ),
                    const SizedBox(height: 16),
                    // Password Field
                    CustomTextField(
                      hintText: 'Password',
                      controller: controller.password,
                      obscureText: controller.isShowPassword,
                      prefixIcon: Icon(
                        Icons.lock_outlined,
                        color: AppColors.secondaryDark,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          controller.isShowPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.secondaryDark,
                        ),
                        onPressed: controller.showPassword,
                      ),
                      validator: (val) => validInput(val!, 6, 30, 'password'),
                    ),
                    const SizedBox(height: 8),
                    // Forget Password
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: controller.goToForgetPassword,
                        child: Text(
                          'Forgot Password?',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Login Button
                    CustomButton(
                      text: 'Sign In',
                      onPressed: () {
                        if (controller.formKey.currentState!.validate()) {
                          controller.login();
                        } else {
                          Get.snackbar(
                            'Error',
                            'Please fill in all the fields',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: AppColors.error,
                            colorText: AppColors.secondaryDark,
                          );
                        }
                      },
                      isLoading: controller.statusRequest.isLoading,
                    ),
                    const SizedBox(height: 24),
                    // Divider
                    Row(
                      children: [
                        Expanded(child: Divider(color: AppColors.accent)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'OR',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.secondaryDark,
                            ),
                          ),
                        ),
                        Expanded(child: Divider(color: AppColors.accent)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Sign Up Link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Don\'t have an account? ',
                          style: AppTextStyles.bodyMedium,
                        ),
                        TextButton(
                          onPressed: controller.goToSignUp,
                          child: Text(
                            'Sign Up',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Google Sign In Button
                    CustomButton(
                      text: 'Sign In with Google',
                      onPressed: () {},
                      // onPressed: controller.loginWithGoogle,
                      isLoading: controller.statusRequest.isLoading,
                      // icon: IconData(

                      //   // color: AppColors.textSecondary,
                      // ),
                    ),
                    const SizedBox(height: 24),
                    // Facebook Sign In Button
                    CustomButton(
                      text: 'Sign In with Facebook',
                      onPressed: () {},
                      // onPressed: controller.loginWithFacebook,
                      isLoading: controller.statusRequest.isLoading,
                      // icon: IconData(
                      //   Iconsax.add_circle5,
                      //   // color: AppColors.textSecondary,
                      // ),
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
