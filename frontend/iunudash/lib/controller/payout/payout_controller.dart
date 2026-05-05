import 'package:get/get.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/functions/handlingdata.dart';
import 'package:iunudash/data/datasource/remote/payout/payout_data.dart';

class PayoutController extends GetxController {
  PayoutData payoutData = PayoutData(Get.find());
  StatusRequest statusRequest = StatusRequest.none;
  
  dynamic payoutBalance;
  dynamic payoutStats;
  List payoutHistory = [];

  @override
  void onInit() {
    getPayoutBalance();
    super.onInit();
  }

  getPayoutBalance() async {
    statusRequest = StatusRequest.loading;
    var response = await payoutData.getPayoutBalance();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        payoutBalance = response['balance'] ?? response;
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  getPayoutStats() async {
    statusRequest = StatusRequest.loading;
    var response = await payoutData.getPayoutStats();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        payoutStats = response['stats'] ?? response;
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  requestPayout(Map<String, dynamic> payoutRequestData) async {
    statusRequest = StatusRequest.loading;
    var response = await payoutData.requestPayout(payoutRequestData);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Payout request submitted successfully');
        getPayoutHistory();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  getPayoutHistory() async {
    statusRequest = StatusRequest.loading;
    var response = await payoutData.getPayoutHistory();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        payoutHistory = response['history'] ?? [];
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }
}
