import 'package:get/get.dart';
import 'package:iunudash/core/class/crud.dart';
import 'package:iunudash/controller/dashboards/dashboards_controller.dart';

class DashboardsBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(Crud());
    Get.lazyPut<DashboardsController>(() => DashboardsController());
  }
}
