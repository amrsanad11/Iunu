import 'package:get/get.dart';
import 'package:iunudash/core/class/crud.dart';
import 'package:iunudash/controller/banners/banners_controller.dart';

class BannersBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(Crud());
    Get.lazyPut<BannersController>(() => BannersController());
  }
}
