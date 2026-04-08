import 'package:iunu/controller/address/address_controller.dart';
import 'package:iunu/core/class/StatusRequest.dart';
import 'package:iunu/core/functions/validinput.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:iunu/view/widget/common/custom_button.dart';
import 'package:iunu/view/widget/common/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddAddressScreen extends StatelessWidget {
  const AddAddressScreen({Key? key}) : super(key: key);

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
          'Add Address',
          style: AppTextStyles.h3.copyWith(color: Colors.white),
        ),
      ),
      body: GetBuilder<AddressController>(
        builder: (controller) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomTextField(
                  controller: controller.nameController,
                  labelText: 'Full Name',
                  hintText: 'Enter your full name',
                  prefixIcon: const Icon(Icons.person),
                  validator: (value) => validInput(value!, 3, 50, 'name'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: controller.phoneController,
                  labelText: 'Phone Number',
                  hintText: 'Enter phone number',
                  prefixIcon: const Icon(Icons.phone),
                  keyboardType: TextInputType.phone,
                  validator: (value) => validInput(value!, 10, 15, 'phone'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: controller.streetController,
                  labelText: 'Street Address',
                  hintText: 'Enter street address',
                  prefixIcon: const Icon(Icons.home),
                  validator: (value) => validInput(value!, 5, 100, 'address'),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: controller.cityController,
                        labelText: 'City',
                        hintText: 'Enter city',
                        validator: (value) => validInput(value!, 2, 50, 'city'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        controller: controller.stateController,
                        labelText: 'State',
                        hintText: 'Enter state',
                        validator: (value) =>
                            validInput(value!, 2, 50, 'state'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    // Expanded(
                    //   child: CustomTextField(
                    //     controller: controller.zipController,
                    //     labelText: 'ZIP Code',
                    //     hintText: 'Enter ZIP',
                    //     keyboardType: TextInputType.number,
                    //     validator: (value) => validInput(value!, 4, 10, 'zip'),
                    //   ),
                    // ),
                    // const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        controller: controller.countryController,
                        labelText: 'Country',
                        hintText: 'Enter country',
                        validator: (value) =>
                            validInput(value!, 2, 50, 'country'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                CustomButton(
                  text: 'Save Address',
                  onPressed: controller.addAddress,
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
