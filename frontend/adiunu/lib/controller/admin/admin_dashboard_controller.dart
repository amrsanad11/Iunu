import 'package:adiunu/core/class/StatusRequest.dart';
import 'package:adiunu/core/functions/handlingdata.dart';
import 'package:adiunu/data/datasource/remote/dashboards/dashboards_data.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class AdminDashboardController extends GetxController {
  DashboardsData dashboardsData = DashboardsData(Get.find());
  
  StatusRequest statusRequest = StatusRequest.none;
  Map<String, dynamic>? dashboardData;
  Map<String, dynamic>? adminDashboard;
  Map<String, dynamic>? ordersStats;
  Map<String, dynamic>? productsStats;
  Map<String, dynamic>? revenueData;
  Map<String, dynamic>? growthData;
  Map<String, dynamic>? topStoresData;

  int totalOrders = 0;
  int totalProducts = 0;
  double totalRevenue = 0;
  int totalUsers = 0;

  @override
  void onInit() {
    super.onInit();
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    statusRequest = StatusRequest.loading;
    update();

    try {
      // Load admin dashboard
      var adminResponse = await dashboardsData.getAdminDashboard();
      if (handlingData(adminResponse) == StatusRequest.success) {
        adminDashboard = adminResponse['data'];
        totalOrders = adminDashboard?['total_orders'] ?? 0;
        totalProducts = adminDashboard?['total_products'] ?? 0;
        totalRevenue = (adminDashboard?['total_revenue'] ?? 0).toDouble();
        totalUsers = adminDashboard?['total_users'] ?? 0;
      }

      // Load orders stats
      var ordersResponse = await dashboardsData.getOrdersStats();
      if (handlingData(ordersResponse) == StatusRequest.success) {
        ordersStats = ordersResponse['data'];
      }

      // Load products stats
      var productsResponse = await dashboardsData.getProductsStats();
      if (handlingData(productsResponse) == StatusRequest.success) {
        productsStats = productsResponse['data'];
      }

      // Load revenue analytics
      var revenueResponse = await dashboardsData.getRevenueAnalytics();
      if (handlingData(revenueResponse) == StatusRequest.success) {
        revenueData = revenueResponse['data'];
      }

      statusRequest = StatusRequest.success;
    } catch (e, stackTrace) {
      if (kDebugMode) {
        print('Error loading dashboard: $e\nStackTrace: $stackTrace');
      }
      statusRequest = StatusRequest.failure;
    }

    update();
  }

  // ✓ Uncommented and working refresh
  Future<void> refresh() async {
    await loadDashboardData();
  }

  @override
  void onClose() {
    super.onClose();
  }
}
