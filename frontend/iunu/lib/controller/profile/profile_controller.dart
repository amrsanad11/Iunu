import 'package:iunu/core/class/StatusRequest.dart';
import 'package:iunu/core/functions/handlingdata.dart';
import 'package:iunu/core/services/services.dart';
import 'package:iunu/data/datasource/remote/profile/profile_data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController {
  ProfileData profileData = ProfileData(Get.find());
  MyServices myServices = Get.find();

  StatusRequest statusRequest = StatusRequest.none;

  Map<String, dynamic>? profile;

  // Form controllers for edit profile
  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;

  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void onInit() {
    super.onInit();
    initializeControllers();
    loadProfile();
    print("profile: ${profile}");
  }

  void initializeControllers() {
    nameController = TextEditingController();
    emailController = TextEditingController();
    phoneController = TextEditingController();
  }

  Future<void> loadProfile() async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await profileData.getProfile();
    statusRequest = handlingData(response);

    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        profile = response['data'];

        // Populate form controllers
        nameController.text = profile!['full_name'] ?? '';
        emailController.text = profile!['email'] ?? '';
        phoneController.text = profile!['phone_number'] ?? '';
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  Future<void> updateProfile() async {
    if (!formKey.currentState!.validate()) return;

    statusRequest = StatusRequest.loading;
    update();

    Map<String, dynamic> data = {
      'full_name': nameController.text,
      'email': emailController.text,
      'phone_number': phoneController.text,
    };

    var response = await profileData.updateProfile(data);
    var status = handlingData(response);

    if (status == StatusRequest.success) {
      if (response['status'] == 'success') {
        // Update local storage
        myServices.sharedPreferences.setString('name', nameController.text);
        myServices.sharedPreferences.setString('email', emailController.text);
        myServices.sharedPreferences.setString('phone', phoneController.text);

        Get.snackbar('Success', 'Profile updated successfully');
        await loadProfile();
      } else {
        Get.snackbar(
          'Error',
          response['message'] ?? 'Failed to update profile',
        );
      }
    }

    statusRequest = StatusRequest.success;
    update();
  }

  void goToEditProfile() {
    Get.toNamed('/editprofile');
  }

  void goToChangePassword() {
    Get.toNamed('/changepassword');
  }

  void goToOrders() {
    Get.toNamed('/orders');
  }

  void goToAddresses() {
    Get.toNamed('/address');
  }

  void goToWishlist() {
    Get.toNamed('/wishlist');
  }

  void goToSettings() {
    Get.toNamed('/settings');
  }

  void goToNotifications() {
    Get.toNamed('/notifications');
  }

  void logout() {
    Get.defaultDialog(
      title: 'Logout',
      middleText: 'Are you sure you want to logout?',
      textCancel: 'No',
      textConfirm: 'Yes, Logout',
      onConfirm: () {
        myServices.sharedPreferences.clear();
        Get.offAllNamed('/login');
      },
    );
  }

  // Future<void> refresh() async {
  //   await loadProfile();
  // }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }
}
