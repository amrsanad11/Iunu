import 'package:iunudash/controller/auth/verify_code_controller.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/class/handlingdataview.dart';
import 'package:iunudash/view/widget/common/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iunudash/core/theme/app_colors.dart';
import 'package:iunudash/core/theme/app_text_styles.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class VerifyCodeScreen extends StatelessWidget {
  const VerifyCodeScreen({Key? key}) : super(key: key);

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
        child: GetBuilder<VerifyCodeController>(
          builder: (controller) => HandlingDataView(
            statusRequest: controller.statusRequest,
            widget: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),
                  // Icon
                  Icon(
                    Icons.mark_email_read_outlined,
                    size: 80,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 24),
                  // Title
                  Text(
                    'Verification Code',
                    style: AppTextStyles.headlineLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  // Subtitle
                  Text(
                    'Enter the code sent to\n${controller.email}',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  // PIN Code Field
                  PinCodeTextField(
                    appContext: context,
                    length: 6,
                    controller: controller.verifyCode,
                    keyboardType: TextInputType.number,
                    animationType: AnimationType.fade,
                    pinTheme: PinTheme(
                      shape: PinCodeFieldShape.box,
                      borderRadius: BorderRadius.circular(12),
                      fieldHeight: 56,
                      fieldWidth: 48,
                      activeFillColor: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.surface
                          : AppColors.surfaceLight,
                      inactiveFillColor: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.surface
                          : AppColors.surfaceLight,
                      selectedFillColor: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.surface
                          : AppColors.surfaceLight,
                      activeColor: AppColors.primary,
                      inactiveColor: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.border
                          : AppColors.borderLight,
                      selectedColor: AppColors.primary,
                    ),
                    cursorColor: AppColors.primary,
                    animationDuration: const Duration(milliseconds: 300),
                    enableActiveFill: true,
                    onCompleted: (v) {
                      controller.checkCode();
                    },
                    onChanged: (value) {},
                  ),
                  const SizedBox(height: 32),
                  // Verify Button
                  CustomButton(
                    text: 'Verify',
                    onPressed: controller.checkCode,
                    isLoading: controller.statusRequest.isLoading,
                  ),
                  const SizedBox(height: 24),
                  // Resend Code
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Didn\'t receive code? ',
                        style: AppTextStyles.bodyMedium,
                      ),
                      TextButton(
                        onPressed: controller.resendCode,
                        child: Text(
                          'Resend',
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
    );
  }
}
