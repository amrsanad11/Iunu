import 'package:get/get.dart';
import 'package:iunudash/core/class/crud.dart';
import 'package:iunudash/controller/users/users_controller.dart';

class UsersBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(Crud());
    Get.lazyPut<UsersController>(() => UsersController());
  }
}
