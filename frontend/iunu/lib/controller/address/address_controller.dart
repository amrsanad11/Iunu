import 'package:iunu/core/class/StatusRequest.dart';
import 'package:iunu/core/functions/handlingdata.dart';
import 'package:iunu/data/datasource/remote/address/address_data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddressController extends GetxController {
  AddressData addressData = AddressData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;

  List addresses = [];
  Map<String, dynamic>? addressesData;
  Map<String, dynamic>? selectedAddress;

  // Form controllers for add/edit
  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController streetController;
  late TextEditingController cityController;
  late TextEditingController stateController;
  // late TextEditingController zipController;
  late TextEditingController countryController;
  late TextEditingController labelController;
  late TextEditingController isDefaultController;
  late TextEditingController latitudeController;
  late TextEditingController longitudeController;
  late TextEditingController postalCodeController;

  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void onInit() {
    super.onInit();
    initializeControllers();
    loadAddresses();
  }

  void initializeControllers() {
    nameController = TextEditingController();
    phoneController = TextEditingController();
    streetController = TextEditingController();
    cityController = TextEditingController();
    stateController = TextEditingController();
    // zipController = TextEditingController();
    countryController = TextEditingController();
    labelController = TextEditingController();
    isDefaultController = TextEditingController(text: '0');
    latitudeController = TextEditingController();
    longitudeController = TextEditingController();
    postalCodeController = TextEditingController();
  }

  Future<void> loadAddresses() async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await addressData.getAddresses();
    statusRequest = handlingData(response);

    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        addresses = response['data']['addresses'] ?? [];
        addressesData = response['data'];

        if (addresses.isEmpty) {
          statusRequest = StatusRequest.empty;
        }
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  Future<void> addAddress() async {
    if (!formKey.currentState!.validate()) return;

    statusRequest = StatusRequest.loading;
    update();

    Map<String, dynamic> addressPayload = {
      'full_name': nameController.text,
      'phone': phoneController.text,
      'street': streetController.text,
      'city': cityController.text,
      'state': stateController.text,
      // 'zip_code': zipController.text,
      'country': countryController.text,
      "label": labelController.text, // home , work , other
      "is_default": isDefaultController.text ?? '0',
      "latitude": latitudeController.text ?? '0',
      "longitude": longitudeController.text ?? '0',
      "postal_code": postalCodeController.text ?? '',
    };

    var response = await addressData.addAddress(addressPayload);
    var status = handlingData(response);

    if (status == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Address added successfully');
        clearForm();
        Get.back();
        await loadAddresses();
      } else {
        Get.snackbar('Error', response['message'] ?? 'Failed to add address');
      }
    }

    statusRequest = StatusRequest.success;
    update();
  }

  Future<void> updateAddress(String addressId) async {
    if (!formKey.currentState!.validate()) return;

    statusRequest = StatusRequest.loading;
    update();

    Map<String, dynamic> addressPayload = {
      'full_name': nameController.text,
      'phone': phoneController.text,
      'street': streetController.text,
      'city': cityController.text,
      'state': stateController.text,
      // 'zip_code': zipController.text,
      'country': countryController.text,
      "label": labelController.text ?? '', // home , work , other
      "is_default": isDefaultController.text ?? '0',
      "latitude": latitudeController.text ?? '0',
      "longitude": longitudeController.text ?? '0',
      "postal_code": postalCodeController.text ?? '',
    };

    var response = await addressData.updateAddress(addressId, addressPayload);
    var status = handlingData(response);

    if (status == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Address updated successfully');
        clearForm();
        Get.back();
        await loadAddresses();
      } else {
        Get.snackbar(
          'Error',
          response['message'] ?? 'Failed to update address',
        );
      }
    }

    statusRequest = StatusRequest.success;
    update();
  }

  Future<void> deleteAddress(String addressId) async {
    Get.defaultDialog(
      title: 'Delete Address',
      middleText: 'Are you sure you want to delete this address?',
      textCancel: 'No',
      textConfirm: 'Yes, Delete',
      onConfirm: () async {
        Get.back();

        statusRequest = StatusRequest.loading;
        update();

        var response = await addressData.deleteAddress(addressId);
        var status = handlingData(response);

        if (status == StatusRequest.success) {
          if (response['status'] == 'success') {
            Get.snackbar('Success', 'Address deleted');
            await loadAddresses();
          } else {
            Get.snackbar(
              'Error',
              response['message'] ?? 'Failed to delete address',
            );
          }
        }

        statusRequest = StatusRequest.success;
        update();
      },
    );
  }

  Future<void> setDefaultAddress(String addressId) async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await addressData.setDefaultAddress(addressId);
    var status = handlingData(response);

    if (status == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Default address updated');
        await loadAddresses();
      } else {
        Get.snackbar(
          'Error',
          response['message'] ?? 'Failed to set default address',
        );
      }
    }

    statusRequest = StatusRequest.success;
    update();
  }

  void loadAddressForEdit(Map<String, dynamic> address) {
    nameController.text = address['full_name'] ?? '';
    phoneController.text = address['phone'] ?? '';
    streetController.text = address['street'] ?? '';
    cityController.text = address['city'] ?? '';
    stateController.text = address['state'] ?? '';
    // zipController.text = address['zip_code'] ?? '';
    countryController.text = address['country'] ?? '';
  }

  void clearForm() {
    nameController.clear();
    phoneController.clear();
    streetController.clear();
    cityController.clear();
    stateController.clear();
    // zipController.clear();
    countryController.clear();
  }

  void goToAddAddress() {
    clearForm();
    Get.toNamed('/addaddress');
  }

  void goToEditAddress(Map<String, dynamic> address) {
    loadAddressForEdit(address);
    Get.toNamed('/editaddress', arguments: {'addressId': address['id']});
  }

  // Future<void> refresh() async {
  //   await loadAddresses();
  // }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    streetController.dispose();
    cityController.dispose();
    stateController.dispose();
    // zipController.dispose();
    countryController.dispose();
    super.dispose();
  }
}
