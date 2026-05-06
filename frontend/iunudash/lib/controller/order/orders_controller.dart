import 'dart:ffi';

import 'package:get/get.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/functions/handlingdata.dart';
import 'package:iunudash/data/datasource/remote/order/orders_data.dart';

class OrdersController extends GetxController {
  OrdersData ordersData = OrdersData(Get.find());
  StatusRequest statusRequest = StatusRequest.none;
  List orders = [];
  dynamic ordertotals;
  List sellerOrders = [];
  dynamic orderDetails;
  dynamic orderStats;

  @override
  void onInit() {
    getOrders();
    super.onInit();
  }

  getOrders() async {
    statusRequest = StatusRequest.loading;
    var response = await ordersData.getOrders();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        orders = response['data']['orders'] ?? [];
        ordertotals = response['data']['total'] ?? response['data'];
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  getOrdersWithParameters(
    String? status_filter,
    String? payment_status,
    String? payment_method,
    String? search,
    String? date_from,
    String? date_to,
    String? sort_by,
    String? sort_order,
    Int? page,
    Int? limit,
  ) async {
    statusRequest = StatusRequest.loading;
    var response = await ordersData.getOrdersWithParamaters(
      status_filter,
      payment_status,
      payment_method,
      search,
      date_from,
      date_to,
      sort_by,
      sort_order,
      page,
      limit,
    );
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        orders = response['data']['orders'] ?? [];
        ordertotals = response['data']['total'] ?? response['data'];
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  getOrderDetails(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await ordersData.getOrderDetails(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        orderDetails = response['order'] ?? response;
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  updateOrderStatus(String id, String status) async {
    statusRequest = StatusRequest.loading;
    var response = await ordersData.updateOrderStatus(id, status);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Order status updated successfully');
        getOrders();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  deleteOrder(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await ordersData.deleteOrder(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Order deleted successfully');
        getOrders();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  getSellerOrders() async {
    statusRequest = StatusRequest.loading;
    var response = await ordersData.getSellerOrders();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        sellerOrders = response['orders'] ?? [];
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  getOrderStats() async {
    statusRequest = StatusRequest.loading;
    var response = await ordersData.getOrderStats();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        orderStats = response['stats'] ?? response;
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  confirmOrder(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await ordersData.confirmOrder(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Order confirmed successfully');
        getOrders();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  cancelOrder(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await ordersData.cancelOrder(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Order cancelled successfully');
        getOrders();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  shipOrder(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await ordersData.shipOrder(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Order shipped successfully');
        getOrders();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }
}
