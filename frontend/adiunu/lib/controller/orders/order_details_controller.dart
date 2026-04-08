import 'package:adiunu/core/class/StatusRequest.dart';
import 'package:adiunu/core/functions/handlingdata.dart';
import 'package:adiunu/data/datasource/remote/orders/orders_data.dart';
import 'package:get/get.dart';

class OrderDetailsController extends GetxController {
  OrdersData ordersData = OrdersData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;

  Map<String, dynamic>? order;

  @override
  void onInit() {
    super.onInit();

    if (Get.arguments != null && Get.arguments['orderId'] != null) {
      loadOrderDetails(Get.arguments['orderId']);
    }
  }

  Future<void> loadOrderDetails(String orderId) async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await ordersData.getOrderDetails(orderId);
    statusRequest = handlingData(response);

    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        order = response['data'];
        print(order);
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  Future<void> cancelOrder() async {
    if (order == null) return;

    Get.defaultDialog(
      title: 'Cancel Order',
      middleText: 'Are you sure you want to cancel this order?',
      textCancel: 'No',
      textConfirm: 'Yes, Cancel',
      onConfirm: () async {
        Get.back();

        statusRequest = StatusRequest.loading;
        update();

        var response = await ordersData.cancelOrder(order!['id']);
        var status = handlingData(response);

        if (status == StatusRequest.success) {
          if (response['status'] == 'success') {
            Get.snackbar('Success', 'Order cancelled successfully');
            await loadOrderDetails(order!['id']);
          } else {
            Get.snackbar(
              'Error',
              response['message'] ?? 'Failed to cancel order',
            );
          }
        }

        statusRequest = StatusRequest.success;
        update();
      },
    );
  }

  Future<void> confirmDelivery() async {
    if (order == null) return;

    statusRequest = StatusRequest.loading;
    update();

    var response = await ordersData.confirmDelivery(order!['id']);
    var status = handlingData(response);

    if (status == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Delivery confirmed');
        await loadOrderDetails(order!['id']);
      } else {
        Get.snackbar(
          'Error',
          response['message'] ?? 'Failed to confirm delivery',
        );
      }
    }

    statusRequest = StatusRequest.success;
    update();
  }

  void goToTrackOrder() {
    if (order != null) {
      Get.toNamed('/track-order', arguments: {'orderId': order!['id']});
    }
  }
}
