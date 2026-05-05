import 'package:get/get.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/functions/handlingdata.dart';
import 'package:iunudash/data/datasource/remote/dashboards/dashboards_data.dart';

class HomeController extends GetxController {
  DashboardsData dashboardsData = DashboardsData(Get.find());
  StatusRequest statusRequest = StatusRequest.none;

  dynamic dashboardData;
  late RxInt selectedMenuIndex = 0.obs;

  @override
  void onInit() {
    getDashboardData();
    super.onInit();
  }

  getDashboardData() async {
    statusRequest = StatusRequest.loading;
    var response = await dashboardsData.getDashboard();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        dashboardData = response['data'] ?? response;
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  void selectMenu(int index) {
    selectedMenuIndex.value = index;
    update();
  }

  void refreshData() {
    getDashboardData();
  }
}
