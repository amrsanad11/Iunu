import 'package:flutter/foundation.dart';
import 'package:adiunu/core/class/StatusRequest.dart';
import 'package:adiunu/core/functions/handlingdata.dart';
import 'package:adiunu/data/datasource/remote/users/users_data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminUsersController extends GetxController {
  final UsersData usersData = UsersData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;
  List users = [];
  String selectedRole = 'all';
  int currentPage = 1;
  bool hasMore = true;

  late ScrollController scrollController;
  late TextEditingController searchController;

  final List<String> roles = ['all', 'admin', 'seller', 'customer', 'delivery'];

  // Protection against duplicate calls
  bool _isLoading = false;
  bool _isLoadingMore = false;

  StatusRequest actionStatus = StatusRequest.none;
  String? actionUserId;

  @override
  void onInit() {
    super.onInit();
    scrollController = ScrollController();
    searchController = TextEditingController();
    scrollController.addListener(_scrollListener);
    loadUsers();                    // Initial load
  }

  void _scrollListener() {
    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 100) {
      if (hasMore && !_isLoadingMore && !_isLoading) {
        loadMore();
      }
    }
  }

  Future<void> loadUsers({bool refresh = false}) async {
    if (_isLoading) return;   // ← Prevent multiple simultaneous calls

    _isLoading = true;
    if (refresh) {
      currentPage = 1;
      users.clear();
    }

    statusRequest = StatusRequest.loading;
    update();

    try {
      final response = await usersData.getUsers(
        page: currentPage,
        limit: 20,
        // role: selectedRole == 'all' ? null : selectedRole,   // Important: pass role filter
      );

      statusRequest = handlingData(response);

      if (statusRequest == StatusRequest.success &&
          response['status'] == 'success') {
        List newUsers = response['data']['users'] ?? [];
        if (refresh) {
          users = newUsers;
        } else {
          users.addAll(newUsers);
        }

        final totalPages = response['data']['total_pages'] ?? 1;
        hasMore = currentPage < totalPages;

        if (users.isEmpty) {
          statusRequest = StatusRequest.empty;
        }
      } else {
        statusRequest = StatusRequest.failure;
      }
    } catch (e, stackTrace) {
      statusRequest = StatusRequest.failure;
      if (kDebugMode) {
        print('[AdminUsersController] Load users error: $e\n$stackTrace');
      }
    } finally {
      _isLoading = false;
      update();
    }
  }

  Future<void> loadMore() async {
    if (!hasMore || _isLoadingMore || _isLoading) return;
    _isLoadingMore = true;
    currentPage++;
    await loadUsers();
    _isLoadingMore = false;
  }

  void onRoleFilterChanged(String role) {
    if (role == selectedRole) return;   // Prevent unnecessary reload
    selectedRole = role;
    currentPage = 1;
    users.clear();
    loadUsers(refresh: true);
  }

  // Action methods (kept similar but cleaner)
  Future<void> activateUser(String userId) async {
    actionUserId = userId;
    actionStatus = StatusRequest.loading;
    update();

    final response = await usersData.activateUser(userId);
    actionStatus = handlingData(response);

    if (actionStatus == StatusRequest.success) {
      Get.snackbar('Success', 'User activated successfully');
      await loadUsers(refresh: true);
    } else {
      Get.snackbar('Error', 'Failed to activate user');
    }
    update();
  }

  Future<void> deactivateUser(String userId) async {
    actionUserId = userId;
    actionStatus = StatusRequest.loading;
    update();

    final response = await usersData.deactivateUser(userId);
    actionStatus = handlingData(response);

    if (actionStatus == StatusRequest.success) {
      Get.snackbar('Success', 'User deactivated successfully');
      await loadUsers(refresh: true);
    } else {
      Get.snackbar('Error', 'Failed to deactivate user');
    }
    update();
  }

  Future<void> verifyUser(String userId) async {
    actionUserId = userId;
    actionStatus = StatusRequest.loading;
    update();

    final response = await usersData.verifyUser(userId);
    actionStatus = handlingData(response);

    if (actionStatus == StatusRequest.success) {
      Get.snackbar('Success', 'User verified successfully');
      await loadUsers(refresh: true);
    } else {
      Get.snackbar('Error', 'Failed to verify user');
    }
    update();
  }

  void goToUserDetails(String userId) {
    Get.toNamed('/admin/user-details', arguments: {'userId': userId});
  }

  Future<void> refresh() async {
    await loadUsers(refresh: true);
  }

  @override
  void onClose() {
    scrollController.dispose();
    searchController.dispose();
    super.onClose();
  }
}
// import 'package:adiunu/core/class/StatusRequest.dart';
// import 'package:adiunu/core/functions/handlingdata.dart';
// import 'package:adiunu/data/datasource/remote/users/users_data.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class AdminUsersController extends GetxController {
//   UsersData usersData = UsersData(Get.find());

//   StatusRequest statusRequest = StatusRequest.none;
//   List users = [];
//   String selectedRole = 'all';
//   int currentPage = 1;
//   bool hasMore = true;

//   late ScrollController scrollController;
//   late TextEditingController searchController;

//   final List<String> roles = [
//     'all',
//     'admin',
//     'seller',
//     'customer',
//     'delivery',
//   ];

//   StatusRequest actionStatus = StatusRequest.none;
//   String? actionUserId;

//   @override
//   void onInit() {
//     super.onInit();
//     scrollController = ScrollController();
//     searchController = TextEditingController();
//     scrollController.addListener(_scrollListener);
//     loadUsers();
//   }

//   void _scrollListener() {
//     if (scrollController.position.pixels ==
//         scrollController.position.maxScrollExtent) {
//       if (hasMore && statusRequest != StatusRequest.loading) {
//         loadMore();
//       }
//     }
//   }

//   Future<void> loadUsers({bool refresh = false}) async {
//     if (refresh) {
//       currentPage = 1;
//       users.clear();
//     }

//     statusRequest = StatusRequest.loading;
//     update();

//     var response = await usersData.getUsers(
//       page: currentPage,
//       limit: 20,
//     );

//     statusRequest = handlingData(response);
//     if (statusRequest == StatusRequest.success) {
//       if (response['status'] == 'success') {
//         List newUsers = response['data']['users'] ?? [];
//         if (refresh) {
//           users = newUsers;
//         } else {
//           users.addAll(newUsers);
//         }
//         int totalPages = response['data']['total_pages'] ?? 1;
//         hasMore = currentPage < totalPages;
//         if (users.isEmpty) {
//           statusRequest = StatusRequest.empty;
//         }
//       } else {
//         statusRequest = StatusRequest.failure;
//       }
//     }
//     update();
//   }

//   Future<void> loadMore() async {
//     if (!hasMore) return;
//     currentPage++;
//     await loadUsers();
//   }

//   void onRoleFilterChanged(String role) {
//     selectedRole = role;
//     currentPage = 1;
//     users.clear();
//     loadUsers();
//   }

//   Future<void> activateUser(String userId) async {
//     actionUserId = userId;
//     actionStatus = StatusRequest.loading;
//     update();

//     var response = await usersData.activateUser(userId);
    
//     actionStatus = handlingData(response);
//     if (actionStatus == StatusRequest.success) {
//       Get.snackbar('Success', 'User activated successfully');
//       await loadUsers(refresh: true);
//     } else {
//       Get.snackbar('Error', 'Failed to activate user');
//     }
//     update();
//   }

//   Future<void> deactivateUser(String userId) async {
//     actionUserId = userId;
//     actionStatus = StatusRequest.loading;
//     update();

//     var response = await usersData.deactivateUser(userId);
    
//     actionStatus = handlingData(response);
//     if (actionStatus == StatusRequest.success) {
//       Get.snackbar('Success', 'User deactivated successfully');
//       await loadUsers(refresh: true);
//     } else {
//       Get.snackbar('Error', 'Failed to deactivate user');
//     }
//     update();
//   }

//   Future<void> verifyUser(String userId) async {
//     actionUserId = userId;
//     actionStatus = StatusRequest.loading;
//     update();

//     var response = await usersData.verifyUser(userId);
    
//     actionStatus = handlingData(response);
//     if (actionStatus == StatusRequest.success) {
//       Get.snackbar('Success', 'User verified successfully');
//       await loadUsers(refresh: true);
//     } else {
//       Get.snackbar('Error', 'Failed to verify user');
//     }
//     update();
//   }

//   void goToUserDetails(String userId) {
//     Get.toNamed('/admin/user-details', arguments: {'userId': userId});
//   }

//   Future<void> refresh() async {
//     await loadUsers(refresh: true);
//   }

//   @override
//   void onClose() {
//     scrollController.dispose();
//     searchController.dispose();
//     super.onClose();
//   }
// }
