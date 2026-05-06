import 'package:get/get.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/functions/handlingdata.dart';
import 'package:iunudash/data/datasource/remote/banners/banners_data.dart';

class BannersController extends GetxController {
  BannersData bannersData = BannersData(Get.find());
  StatusRequest statusRequest = StatusRequest.none;
  List banners = [];
  dynamic bannerDetails;

  @override
  void onInit() {
    getBanners();
    super.onInit();
  }

  getBanners() async {
    statusRequest = StatusRequest.loading;
    var response = await bannersData.getBanners();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        banners = response['banners'] ?? [];
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  getBannerDetails(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await bannersData.getBannerDetails(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        bannerDetails = response['banner'] ?? response;
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  createBanners(Map<String, dynamic> bannerData) async {
    statusRequest = StatusRequest.loading;
    var response = await bannersData.createBanners(
      bannerData['name'],
      bannerData['image'],
      bannerData['link'],
    );
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Banner created successfully');
        getBanners();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  updateBanners(String id, Map<String, dynamic> bannerData) async {
    statusRequest = StatusRequest.loading;
    var response = await bannersData.updateBanners(
      id,
      bannerData['name'],
      bannerData['image'],
      bannerData['link'],
    );
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Banner updated successfully');
        getBanners();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  deleteBanners(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await bannersData.deleteBanners(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Banner deleted successfully');
        getBanners();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  activateBanners(String id, Map<String, dynamic> data) async {
    statusRequest = StatusRequest.loading;
    var response = await bannersData.activateBanners(id, data);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Banner activated successfully');
        getBanners();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  deactivateBanners(String id, Map<String, dynamic> data) async {
    statusRequest = StatusRequest.loading;
    var response = await bannersData.deactivateBanners(id, data);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Banner deactivated successfully');
        getBanners();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }
}
