import 'package:iunu/core/class/StatusRequest.dart';
import 'package:iunu/core/functions/handlingdata.dart';
import 'package:get/get.dart';
import 'package:iunu/data/datasource/remote/mainimage/main_image.dart';

class MainImageController extends GetxController {
  MainImageData mainImageData = MainImageData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;

  Map<String, dynamic>? mainImageDataMap;

  @override
  void onInit() {
    super.onInit();
    loadMainImage();
  }

  Future<void> loadMainImage() async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await mainImageData.getMainImage();
    statusRequest = handlingData(response);

    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        mainImageDataMap = response['image'];
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

}