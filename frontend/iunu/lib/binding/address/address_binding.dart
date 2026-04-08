import 'package:iunu/core/class/crud.dart';
import 'package:get/get.dart';
import '../../controller/address/address_controller.dart';

class AddressBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<Crud>(() => Crud(), fenix: true);
    Get.lazyPut<AddressController>(() => AddressController());
  }
}
