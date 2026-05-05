import 'package:get/get.dart';
import 'package:iunudash/core/class/crud.dart';
import 'package:iunudash/controller/payout/payout_controller.dart';

class PayoutBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(Crud());
    Get.lazyPut<PayoutController>(() => PayoutController());
  }
}
