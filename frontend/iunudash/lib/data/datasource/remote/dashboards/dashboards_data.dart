import 'package:iunudash/routes/apilinks.dart';
import 'package:iunudash/core/class/crud.dart';

class DashboardsData {
  Crud crud;
  DashboardsData(this.crud);

  // dashboard
  Future<dynamic> getDashboard() async {
    var response = await crud.getData(ApiLinks.admindashboard);
    return response.fold(
      (l) => throw Exception('Failed to load dashboard: $l'),
      (r) => r,
    );
  }

  // admin dashboard
  Future<dynamic> getAdminDashboard() async {
    var response = await crud.getData(ApiLinks.admindashboard);
    return response.fold(
      (l) =>  throw Exception('Failed to load admin dashboard: $l'),
      (r) => r,
    );
  }

  // delivery dashboard
  Future<dynamic> getDeliveryDashboard() async {
    var response = await crud.getData(ApiLinks.deliverydashboard);
    return response.fold(
      (l) => throw Exception('Failed to load delivery dashboard: $l'),
      (r) => r,
    );
  }

  // global dashboard
  Future<dynamic> getGlobalDashboard() async {
    var response = await crud.getData(ApiLinks.globaldashboard);
    return response.fold(
      (l) => throw Exception('Failed to load global dashboard: $l'),
      (r) => r,
    );
  }

  // revenue dashboard
  Future<dynamic> getRevenueDashboard() async {
    var response = await crud.getData(ApiLinks.revenuedashboard);
    return response.fold(
      (l) => throw Exception('Failed to load revenue dashboard: $l'),
      (r) => r,
    );
  }

  // growth dashboard
  Future<dynamic> getGrowthDashboard() async {
    var response = await crud.getData(ApiLinks.growthdashboard);
    return response.fold(
      (l) => throw Exception('Failed to load growth dashboard: $l'),
      (r) => r,
    );
  }

  // top stores dashboard
  Future<dynamic> getTopStoresDashboard() async {
    var response = await crud.getData(ApiLinks.topStoresdashboard);
    return response.fold(
      (l) => throw Exception('Failed to load top stores dashboard: $l'),
      (r) => r,
    );
  }

}