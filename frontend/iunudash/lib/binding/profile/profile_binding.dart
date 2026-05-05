import 'package:get/get.dart';
import 'package:iunudash/core/class/crud.dart';
import 'package:iunudash/controller/profile/profile_controller.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(Crud());
    Get.lazyPut<ProfileController>(() => ProfileController());
  }
}
