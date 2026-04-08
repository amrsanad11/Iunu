import 'dart:io';

import 'package:adiunu/apilinks.dart';
import 'package:adiunu/core/class/crud.dart';

class ProfileData {
  Crud crud;
  ProfileData(this.crud);

  Future<dynamic> getProfile() async {
    var response = await crud.getData(AppLink.profileDetails);
    return response.fold((l) => l, (r) => r);
  }

  Future<dynamic> updateProfile(Map<String, dynamic> data) async {
    var response = await crud.putData(AppLink.updateProfile, data);
    return response.fold((l) => l, (r) => r);
  }

  Future<dynamic> uploadAvatar(File avatar) async {
    var response = await crud.postData(AppLink.uploadAvatar, {'avatar': avatar});
    return response.fold((l) => l, (r) => r);
  }

  Future<dynamic> changePassword(String oldPassword, String newPassword) async {
    var response = await crud.postData(AppLink.changePassword, {
      'old_password': oldPassword,
      'new_password': newPassword,
    });
    return response.fold((l) => l, (r) => r);
  }
}
