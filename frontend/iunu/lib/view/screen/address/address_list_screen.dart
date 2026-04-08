import 'package:iunu/controller/address/address_controller.dart';
import 'package:iunu/core/class/handlingdataview.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:iunu/view/widget/common/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddressListScreen extends StatelessWidget {
  const AddressListScreen({Key? key}) : super(key: key);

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
          'My Addresses',
          style: AppTextStyles.h3.copyWith(color: Colors.white),
        ),
      ),
      body: GetBuilder<AddressController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: controller.addresses.isEmpty
              ? EmptyState(
                  title: 'No addresses saved',
                  message: 'Add a delivery address to get started',
                  icon: Icons.location_on_outlined,
                  actionText: 'Add Address',
                  onAction: controller.goToAddAddress,
                )
              :
                // RefreshIndicator(
                //     onRefresh: controller.refresh,
                //     child:
                ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.addresses.length,
                  itemBuilder: (context, index) {
                    final address = controller.addresses[index];
                    bool isDefault = address['is_default'] ?? false;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.surface
                            : AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDefault
                              ? AppColors.primary
                              : AppColors.accent.withOpacity(0.5),
                          width: isDefault ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  address['full_name'] ?? '',
                                  style: AppTextStyles.bodyLarge.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (isDefault)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'DEFAULT',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${address['street']}, ${address['city']}',
                            style: AppTextStyles.bodyMedium,
                          ),
                          Text(
                            '${address['state']} ${address['zip_code']}, ${address['country']}',
                            style: AppTextStyles.bodyMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            address['phone'] ?? '',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.secondaryDark,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              if (!isDefault)
                                TextButton.icon(
                                  onPressed: () => controller.setDefaultAddress(
                                    address['id'],
                                  ),
                                  icon: const Icon(
                                    Icons.check_circle_outline,
                                    size: 18,
                                  ),
                                  label: const Text('Set as Default'),
                                ),
                              const Spacer(),
                              IconButton(
                                icon: Icon(
                                  Icons.edit,
                                  color: AppColors.primary,
                                ),
                                onPressed: () =>
                                    controller.goToEditAddress(address),
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.delete,
                                  color: AppColors.error,
                                ),
                                onPressed: () =>
                                    controller.deleteAddress(address['id']),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
          // ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.find<AddressController>().goToAddAddress(),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
