import 'package:get/get.dart';
import 'package:iunudash/controller/home/home_controller.dart';
import 'package:iunudash/core/class/crud.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(Crud());
    Get.lazyPut<HomeController>(() => HomeController());
  }
}
