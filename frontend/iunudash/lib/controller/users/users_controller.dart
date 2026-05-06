import 'package:get/get.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/functions/handlingdata.dart';
import 'package:iunudash/data/datasource/remote/users/users_data.dart';

class UsersController extends GetxController {
  Users usersData = Users(Get.find());
  StatusRequest statusRequest = StatusRequest.none;
  List users = [];
  dynamic userStats;

  @override
  void onInit() {
    getUsers();
    super.onInit();
  }

  getUsers() async {
    statusRequest = StatusRequest.loading;
    var response = await usersData.getUsers();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        users = response['data']['users'] ?? [];
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  createUser(Map<String, dynamic> userData) async {
    statusRequest = StatusRequest.loading;
    var response = await usersData.createUser(
      userData['full_name'],
      userData['email'],
      userData['phone'],
      userData['password'],
      userData['role'],
    );
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'User created successfully');
        getUsers();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  updateUser(String id, Map<String, dynamic> userData) async {
    statusRequest = StatusRequest.loading;
    var response = await usersData.updateUser(
      id,
      userData['full_name'],
      userData['email'],
      userData['phone'],
      userData['password'],
      userData['role'],
    );
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'User updated successfully');
        getUsers();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  deleteUser(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await usersData.deleteUser(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'User deleted successfully');
        getUsers();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  getUserStats() async {
    statusRequest = StatusRequest.loading;
    var response = await usersData.getUserStats();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        userStats = response['stats'] ?? response;
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  activateUser(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await usersData.activateUser(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'User activated successfully');
        getUsers();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  deactivateUser(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await usersData.deactivateUser(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'User deactivated successfully');
        getUsers();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  verifyUser(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await usersData.verifyUser(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'User verified successfully');
        getUsers();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }
}
