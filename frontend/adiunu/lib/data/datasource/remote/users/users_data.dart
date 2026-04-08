import 'package:adiunu/apilinks.dart';
import 'package:adiunu/core/class/crud.dart';

class UsersData {
  Crud crud;
  UsersData(this.crud);

  // Get all users with filters
  Future<dynamic> getUsers({
    int page = 1,
    int limit = 20,
  }) async {
    var response = await crud.getData(
      AppLink.withParams(AppLink.adminUsersList, {
        'page': page,
        'limit': limit,
      }),
    );
    return response.fold((l) => l, (r) => r);
  }

  // Get user details
  Future<dynamic> getUserDetails(String userId) async {
    var response = await crud.getData(AppLink.withParams(AppLink.adminUsers, {'user_id': userId}));
    return response.fold((l) => l, (r) => r);
  }

  // Create user
  Future<dynamic> createUser(Map<String, dynamic> userData) async {
    var response = await crud.postData(AppLink.adminUsercreate, userData);
    return response.fold((l) => l, (r) => r);
  }

  // Update user
  Future<dynamic> updateUser(String userId, Map<String, dynamic> userData) async {
    var response = await crud.putData(AppLink.adminUpdateUser(userId), userData);
    return response.fold((l) => l, (r) => r);
  }

  // Activate user
  Future<dynamic> activateUser(String userId) async {
    var response = await crud.putData(AppLink.adminActivateUser(userId), {});
    return response.fold((l) => l, (r) => r);
  }

  // Deactivate user
  Future<dynamic> deactivateUser(String userId) async {
    var response = await crud.putData(AppLink.adminDeactivateUser(userId), {});
    return response.fold((l) => l, (r) => r);
  }

  // Verify user
  Future<dynamic> verifyUser(String userId) async {
    var response = await crud.putData(AppLink.adminVerifyUser(userId), {});
    return response.fold((l) => l, (r) => r);
  }
}
