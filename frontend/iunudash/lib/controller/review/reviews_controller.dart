import 'package:get/get.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/functions/handlingdata.dart';
import 'package:iunudash/data/datasource/remote/review/review_data.dart';

class ReviewsController extends GetxController {
  Reviews reviewsData = Reviews(Get.find());
  StatusRequest statusRequest = StatusRequest.none;
  List reviews = [];

  @override
  void onInit() {
    getReviews();
    super.onInit();
  }

  getReviews() async {
    statusRequest = StatusRequest.loading;
    var response = await reviewsData.getReviews();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        reviews = response['reviews'] ?? [];
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  approveReview(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await reviewsData.approveReview(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Review approved successfully');
        getReviews();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  rejectReview(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await reviewsData.rejectReview(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Review rejected successfully');
        getReviews();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  deleteReview(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await reviewsData.deleteReview(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Review deleted successfully');
        getReviews();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }
}
