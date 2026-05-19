import 'package:iunu/controller/address/address_controller.dart';
import 'package:iunu/controller/checkout/checkout_controller.dart';
import 'package:iunu/core/class/StatusRequest.dart';
import 'package:iunu/core/class/handlingdataview.dart';
import 'package:iunu/core/constant/routes.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:iunu/view/widget/cart/cart_summary.dart';
import 'package:iunu/view/widget/common/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final addressController = Get.find<AddressController>();
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.background
          : AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          'Checkout',
          style: AppTextStyles.h3.copyWith(color: Theme.of(context).brightness == Brightness.dark
          ? AppColors.background
          : AppColors.backgroundLight),
        ),
      ),
      body: GetBuilder<CheckoutController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Delivery Address Section
                Text('Delivery Address', style: AppTextStyles.h3),
                const SizedBox(height: 12),
                _buildAddressSection(context, controller, addressController),
                const SizedBox(height: 24),

                // Payment Method Section
                Text('Payment Method', style: AppTextStyles.h3),
                const SizedBox(height: 12),
                _buildPaymentMethods(context, controller),
                const SizedBox(height: 24),

                // Order Summary
                Text('Order Summary', style: AppTextStyles.h3),
                const SizedBox(height: 12),
                CartSummary(
                  subtotal: controller.subtotal.toString(),
                  tax: controller.tax.toString(),
                  shipping: controller.shipping.toString(),
                  total: controller.total.toString(),
                ),
                const SizedBox(height: 24),

                // Place Order Button
                CustomButton(
                  text: 'Place Order',
                  onPressed: controller.placeOrder,
                  isLoading: controller.statusRequest.isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddressSection(
    BuildContext context,
    CheckoutController controller,
    AddressController addressController,
  ) {
    if (controller.selectedAddress == null) {
      return InkWell(
        onTap: () {
          Get.defaultDialog(
            title: 'Select Address',
            titleStyle: TextStyle(
              color:  AppColors.primary
            ),
            backgroundColor: Theme.of(context).brightness == Brightness.dark
                ? AppColors.background
                : AppColors.backgroundLight,
            
            content: Container(
              width: Get.width * 0.8, // ← مهم جدًا
              height: 200,
              child: ListView.builder(
                itemCount: addressController.addresses.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(
                      addressController.addresses[index]['full_name'],
                      style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.textPrimary
                            : AppColors.textPrimaryLight,
                        fontWeight: FontWeight.w600,
                      ),
                      
                    ),
                    subtitle: Text(
                      '${addressController.addresses[index]['street']},'
                      '${addressController.addresses[index]['city']}, '
                      '${addressController.addresses[index]['state']} '
                      '${addressController.addresses[index]['phone']} '
                      '${addressController.addresses[index]['country']}',
                      style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.textSecondary
                          : AppColors.textSecondaryLight,
                    ),
                    ),
                    
                    trailing: const Icon(Icons.arrow_forward_ios , color: AppColors.primary,),
                    onTap: () {
                      controller.selectAddress(
                        addressController.addresses[index],
                      );
                      Get.back();
                    },
                  );
                },
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.surface
                : AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.border
                  : AppColors.borderLight,
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.add_location_alt, color: AppColors.primary),
              const SizedBox(width: 12),
              Text('Select Delivery Address', style: TextStyle (
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.textPrimary
                    : AppColors.textPrimaryLight,
                // fontWeight: FontWeight.w600,
              )),
              const Spacer(),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.surface
            : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                controller.selectedAddress!['full_name'] ?? '',
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.textPrimary
                      : AppColors.textPrimaryLight,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextButton(
                onPressed: () {
                  Get.defaultDialog(
                    title: 'Select Address',
                    content: Container(
                      width: Get.width * 0.8, // ← مهم جدًا
                      height: 200,
                      child: ListView.builder(
                        itemCount: addressController.addresses.length,
                        itemBuilder: (context, index) {
                          return ListTile(
                            title: Text(
                              addressController.addresses[index]['full_name'],
                              style: TextStyle(
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? AppColors.textPrimary
                                    : AppColors.textPrimaryLight,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${addressController.addresses[index]['street']},'
                              '${addressController.addresses[index]['city']}, '
                              '${addressController.addresses[index]['state']} '
                              '${addressController.addresses[index]['phone']} '
                              '${addressController.addresses[index]['country']}',
                              style: TextStyle(
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? AppColors.textSecondary
                                    : AppColors.textSecondaryLight,
                              ),
                            ),

                            trailing: const Icon(Icons.arrow_forward_ios , color: AppColors.primary,),
                            onTap: () {
                              controller.selectAddress(
                                addressController.addresses[index],
                              );
                              Get.back();
                            },
                          );
                        },
                      ),
                    ),
                  );
                },
                child: const Text('Change' , style: TextStyle(color: AppColors.primary),),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${controller.selectedAddress!['street']}, ${controller.selectedAddress!['city']}',
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.textSecondary
                  : AppColors.textSecondaryLight,
            ),
          ),
          Text(
            '${controller.selectedAddress!['state']} ${controller.selectedAddress!['country']}',
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.textSecondary
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            controller.selectedAddress!['phone'] ?? '',
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.textSecondary
                  : AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethods(BuildContext context, CheckoutController controller) {
    final methods = [
      {'id': 'instapay', 'name': 'InstaPay', 'icon': Icons.credit_card},
      {'id': 'wallet', 'name': 'Wallet', 'icon': Icons.account_balance_wallet},
      {
        'id': 'cash_on_delivery',
        'name': 'Cash on Delivery / With Deposit',
        'icon': Icons.money,
      },
    ];

    return Column(
      children: methods.map((method) {
        bool isSelected = controller.selectedPaymentMethod == method['id'];
        return InkWell(
          onTap: () => controller.selectPaymentMethod(method['id'] as String),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.surface
                  : AppColors.surfaceLight,
                  
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? AppColors.primary
                    : (Theme.of(context).brightness == Brightness.dark
                        ? AppColors.border
                        : AppColors.borderLight),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  method['icon'] as IconData,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
                const SizedBox(width: 12),
                Text(
                  method['name'] as String,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
                const Spacer(),
                if (isSelected)
                  Icon(Icons.check_circle, color: AppColors.primary),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
