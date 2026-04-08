import 'package:adiunu/core/class/StatusRequest.dart';
import 'package:adiunu/core/functions/handlingdata.dart';
import 'package:adiunu/data/datasource/remote/orders/orders_data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrdersController extends GetxController with GetTickerProviderStateMixin {
  OrdersData ordersData = OrdersData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;

  List orders = [];
  String? selectedStatus;

  int currentPage = 1;
  bool hasMore = true;

  late TabController tabController;
  late ScrollController scrollController;

  final List<String> statuses = [
    'all',
    'pending',
    'confirmed',
    'shipped',
    'delivered',
    'cancelled',
  ];

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: statuses.length, vsync: this);
    scrollController = ScrollController();
    scrollController.addListener(_scrollListener);
    loadOrders();
  }

  void _scrollListener() {
    if (scrollController.position.pixels ==
        scrollController.position.maxScrollExtent) {
      if (hasMore && statusRequest != StatusRequest.loading) {
        loadMore();
      }
    }
  }

  Future<void> loadOrders({bool refresh = false}) async {
    if (refresh) {
      currentPage = 1;
      orders.clear();
    }

    statusRequest = StatusRequest.loading;
    update();

    var response = await ordersData.getOrders(
      status: selectedStatus == 'all' ? null : selectedStatus,
      page: currentPage,
      limit: 20,
    );

    statusRequest = handlingData(response);

    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        List newOrders = response['data']['orders'] ?? [];
        print('Fetched ${newOrders} orders for status: $selectedStatus');

        if (refresh) {
          orders = newOrders;
        } else {
          orders.addAll(newOrders);
        }

        int totalPages = response['data']['total_pages'] ?? 1;
        hasMore = currentPage < totalPages;

        if (orders.isEmpty) {
          statusRequest = StatusRequest.empty;
        }
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  Future<void> loadMore() async {
    if (hasMore) {
      currentPage++;
      await loadOrders();
    }
  }

  void onTabChanged(int index) {
    selectedStatus = statuses[index];
    loadOrders(refresh: true);
  }

  void goToOrderDetails(String orderId) {
    Get.toNamed('/orderDetails', arguments: {'orderId': orderId});
  }

  // Future<void> refresh() async {
  //   await loadOrders(refresh: true);
  // }

  @override
  void dispose() {
    tabController.dispose();
    scrollController.dispose();
    super.dispose();
  }
}
