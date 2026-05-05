import 'package:get/get.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/functions/handlingdata.dart';

class ProfileController extends GetxController {
  StatusRequest statusRequest = StatusRequest.none;
  
  dynamic userProfile;
  dynamic profileSettings;

  @override
  void onInit() {
    // Initialize profile data if needed
    super.onInit();
  }

  // Update user profile
  updateProfile(Map<String, dynamic> profileData) async {
    statusRequest = StatusRequest.loading;
    try {
      // This would call the profile data service
      // For now, a placeholder implementation
      userProfile = profileData;
      statusRequest = StatusRequest.success;
      Get.snackbar('Success', 'Profile updated successfully');
    } catch (e) {
      statusRequest = StatusRequest.failure;
      Get.snackbar('Error', 'Failed to update profile');
    }
    update();
  }

  // Update profile settings
  updateSettings(Map<String, dynamic> settings) async {
    statusRequest = StatusRequest.loading;
    try {
      profileSettings = settings;
      statusRequest = StatusRequest.success;
      Get.snackbar('Success', 'Settings updated successfully');
    } catch (e) {
      statusRequest = StatusRequest.failure;
      Get.snackbar('Error', 'Failed to update settings');
    }
    update();
  }

  // Change password
  changePassword(String oldPassword, String newPassword) async {
    statusRequest = StatusRequest.loading;
    try {
      // This would call the API to change password
      statusRequest = StatusRequest.success;
      Get.snackbar('Success', 'Password changed successfully');
    } catch (e) {
      statusRequest = StatusRequest.failure;
      Get.snackbar('Error', 'Failed to change password');
    }
    update();
  }
}
