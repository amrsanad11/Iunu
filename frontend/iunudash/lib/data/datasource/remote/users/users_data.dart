import 'package:iunudash/routes/apilinks.dart';
import 'package:iunudash/core/class/crud.dart';

class Users {
  Crud crud;
  Users(this.crud);
  
  Future<dynamic> getUsers() async {
    var response = await crud.getData(ApiLinks.users);
    return response.fold(
      (l) => l,
      (r) => throw Exception('Failed to load users: $r'),
    );
  }

  // create user
  Future<dynamic> createUser(Map<String, dynamic> userData) async {
    var response = await crud.postData(ApiLinks.usercreate,  userData);
    return response.fold(
      (l) => l,
      (r) => throw Exception('Failed to create user: $r'),
    );  
  }

  Future<dynamic> updateUser(String id, Map<String, dynamic> userData) async {
    var response = await crud.putData(ApiLinks.userUpdate(id),  userData);
    return response.fold(
      (l) => l,
      (r) => throw Exception('Failed to update user: $r'),
    );
  }

  Future<dynamic> deleteUser(String id) async {
    var response = await crud.deleteData(ApiLinks.userDelete(id));
    return response.fold(
      (l) => l,
      (r) => throw Exception('Failed to delete user: $r'),
    );
  }

  // stats for users
  Future<dynamic> getUserStats() async {
    var response = await crud.getData(ApiLinks.userstats);
    return response.fold(
      (l) => l,
      (r) => throw Exception('Failed to load user stats: $r'),
    );
  }

  // activate user
  Future<dynamic> activateUser(String id) async {
    var response = await crud.postData(ApiLinks.userActivate(id), {});
    return response.fold(
      (l) => l,
      (r) => throw Exception('Failed to activate user: $r'),
    );
  }

  // deactivate user
  Future<dynamic> deactivateUser(String id) async {
    var response = await crud.postData(ApiLinks.userDeactivate(id), {});
    return response.fold(
      (l) => l,
      (r) => throw Exception('Failed to deactivate user: $r'),
    );
  }

  // verify user
  Future<dynamic> verifyUser(String id) async {
    var response = await crud.postData(ApiLinks.userVerify(id), {});
    return response.fold(
      (l) => l,
      (r) => throw Exception('Failed to verify user: $r'),
    );
  }
}
