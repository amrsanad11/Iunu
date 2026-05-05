import 'package:get/get.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/functions/handlingdata.dart';
import 'package:iunudash/data/datasource/remote/dashboards/dashboards_data.dart';

class DashboardsController extends GetxController {
  DashboardsData dashboardsData = DashboardsData(Get.find());
  StatusRequest statusRequest = StatusRequest.none;
  
  dynamic dashboard;
  dynamic adminDashboard;
  dynamic deliveryDashboard;
  dynamic globalDashboard;
  dynamic revenueDashboard;
  dynamic growthDashboard;
  dynamic topStoresDashboard;

  @override
  void onInit() {
    getDashboard();
    super.onInit();
  }

  getDashboard() async {
    statusRequest = StatusRequest.loading;
    var response = await dashboardsData.getDashboard();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        dashboard = response['dashboard'] ?? response;
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  getAdminDashboard() async {
    statusRequest = StatusRequest.loading;
    var response = await dashboardsData.getAdminDashboard();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        adminDashboard = response['dashboard'] ?? response;
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  getDeliveryDashboard() async {
    statusRequest = StatusRequest.loading;
    var response = await dashboardsData.getDeliveryDashboard();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        deliveryDashboard = response['dashboard'] ?? response;
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  getGlobalDashboard() async {
    statusRequest = StatusRequest.loading;
    var response = await dashboardsData.getGlobalDashboard();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        globalDashboard = response['dashboard'] ?? response;
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  getRevenueDashboard() async {
    statusRequest = StatusRequest.loading;
    var response = await dashboardsData.getRevenueDashboard();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        revenueDashboard = response['dashboard'] ?? response;
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  getGrowthDashboard() async {
    statusRequest = StatusRequest.loading;
    var response = await dashboardsData.getGrowthDashboard();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        growthDashboard = response['dashboard'] ?? response;
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  getTopStoresDashboard() async {
    statusRequest = StatusRequest.loading;
    var response = await dashboardsData.getTopStoresDashboard();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        topStoresDashboard = response['dashboard'] ?? response;
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }
}
