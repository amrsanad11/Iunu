import 'package:iunudash/routes/apilinks.dart';
import 'package:iunudash/core/class/crud.dart';

class Users {
  Crud crud;
  Users(this.crud);

  Future<dynamic> getUsers() async {
    var response = await crud.getData(ApiLinks.users);
    return response.fold(
      (l) => throw Exception('Failed to load users: $l'),
      (r) => r,
    );
  }

  Future<dynamic> getUserWithParameters(
    String id,
    int? page,
    int? limit,
  ) async {
    var response = await crud.getDataparam(
      ApiLinks.users,
      params: {'page': page, 'limit': limit},
    );
    return response.fold(
      (l) => throw Exception('Failed to load user: $l'),
      (r) => r,
    );
  }

  // create user
  Future<dynamic> createUser(
    String? full_name , 
    String? email ,
    String? phone,
    String? password,
    String? role,
  ) async {
    var userData = {
      'full_name': full_name,
      'email': email,
      'phone': phone,
      'password': password,
      'role': role,
    };
    var response = await crud.postData(ApiLinks.usercreate, userData);
    return response.fold(
      (l) => throw Exception('Failed to create user: $l'),
      (r) => r,
    );
  }

  Future<dynamic> updateUser(
    String id,
    String? full_name,
    String? email,
    String? phone,
    String? password,
    String? role,
  ) async {
    var userData = {
      'full_name': full_name,
      'email': email,
      'phone': phone,
      'password': password,
      'role': role,
    };
    var response = await crud.putData(ApiLinks.userUpdate(id), userData);
    return response.fold(
      (l) => throw Exception('Failed to update user: $l'),
      (r) => r,
    );
  }

  Future<dynamic> deleteUser(String id) async {
    var response = await crud.deleteData(ApiLinks.userDelete(id));
    return response.fold(
      (l) => throw Exception('Failed to delete user: $l'),
      (r) => r,
    );
  }

  // stats for users
  Future<dynamic> getUserStats() async {
    var response = await crud.getData(ApiLinks.userstats);
    return response.fold(
      (l) => throw Exception('Failed to load user stats: $l'),
      (r) => r,
    );
  }

  // activate user
  Future<dynamic> activateUser(String id) async {
    var response = await crud.postData(ApiLinks.userActivate(id), {});
    return response.fold(
      (l) => throw Exception('Failed to activate user: $l'),
      (r) => r,
    );
  }

  // deactivate user
  Future<dynamic> deactivateUser(String id) async {
    var response = await crud.postData(ApiLinks.userDeactivate(id), {});
    return response.fold(
      (l) => throw Exception('Failed to deactivate user: $l'),
      (r) => r,
    );
  }

  // verify user
  Future<dynamic> verifyUser(String id) async {
    var response = await crud.postData(ApiLinks.userVerify(id), {});
    return response.fold(
      (l) => throw Exception('Failed to verify user: $l'),
      (r) => r,
    );
  }
}
