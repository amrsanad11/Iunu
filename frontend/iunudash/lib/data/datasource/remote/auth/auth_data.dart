import 'dart:io';

import 'package:iunudash/routes/apilinks.dart';
import 'package:iunudash/core/class/crud.dart';
import 'package:image_picker/image_picker.dart';

class AuthData {
  Crud crud;
  AuthData(this.crud);

  signUp(
    String username,
    String email,
    String password,
    String phone,
    XFile? avatar,
  ) async {
    var response = await crud.postWithOneFilePart(
      ApiLinks.signUp,
      fields: {
        "full_name": username,
        "email": email,
        "phone": phone,
        "password": password,
        "role": "customer",
      },
      file: avatar,
    );
    return response.fold((l) => l, (r) => r);
  }

  login(String email, String password) async {
    var response = await crud.postData(ApiLinks.login, {
      "email": email,
      "password": password,
    });
    return response.fold((l) => l, (r) => r);
  }

  socialLogin(
    String provider,
    String provider_id,
    String provider_token,
    String provider_email,
    String provider_full_name,
    XFile? avatar,
  ) async {
    var response = await crud.postWithOneFilePart(
      ApiLinks.socialLogin,
      fields: {
        "provider": provider,
        "provider_id": provider_id,
        "provider_token": provider_token,
        "email": provider_email,
        "full_name": provider_full_name,
      },
      file: avatar,
    );
    return response.fold((l) => l, (r) => r);
  }

  changePassword(String userid, String oldpassword, String newpassword) async {
    var response = await crud.postData(ApiLinks.changePassword, {
      "userid": userid,
      "old_password": oldpassword,
      "new_password": newpassword,
    });
    return response.fold((l) => l, (r) => r);
  }

  profile(String userid) async {
    var response = await crud.postData(ApiLinks.users, {"user_id": userid});
    return response.fold((l) => l, (r) => r);
  }

  resetPassword(String userid, String password) async {
    var response = await crud.postData(ApiLinks.resetPassword, {
      "user_id": userid,
      "new_password": password,
    });
    return response.fold((l) => l, (r) => r);
  }

  resetReuest(String email) async {
    var response = await crud.postData(ApiLinks.sendOtp, {"email": email});
    return response.fold((l) => l, (r) => r);
  }

  // updateProfile(
  //   String userid,
  //   String name,
  //   String email,
  //   String phone,
  //   String bio,
  //   File? avatar, // ← nullable
  // ) async {
  //   var fields = {
  //     "user_id": userid,
  //     "name": name,
  //     "email": email,
  //     "phone": phone,
  //     "bio": bio,
  //   };

  //   Map<String, File> files = {};
  //   if (avatar != null) {
  //     files['avatar'] = avatar;
  //   }

  //   var response = await crud.postMultipart(ApiLinks.updateProfile, fields, files);

  //   return response.fold((l) => l, (r) => r);
  // }

  verifyCode(String email, String verifycode) async {
    var response = await crud.postData(ApiLinks.verifyOtp, {
      "email": email,
      "code": verifycode,
    });
    return response.fold((l) => l, (r) => r);
  }

  refreshToken(String refreshToken) async {
    var response = await crud.postData(ApiLinks.refreshToken, {
      "refresh_token": refreshToken,
    });
    return response.fold((l) => l, (r) => r);
  }
}
