import 'package:get/get.dart';
import 'package:iunudash/core/class/crud.dart';
import 'package:iunudash/controller/order/orders_controller.dart';

class OrdersBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(Crud());
    Get.lazyPut<OrdersController>(() => OrdersController());
  }
}
