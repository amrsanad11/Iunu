import 'package:adiunu/apilinks.dart';
import 'package:adiunu/core/class/crud.dart';

class DashboardsData {
  Crud crud;
  DashboardsData(this.crud);

  // Get dashboard data
  Future<dynamic> getDashboardData() async {
    var response = await crud.getData(AppLink.dashboards);
    return response.fold((l) => l, (r) => r);
  }
  Future<dynamic> getGlobalDashboardData() async {
    var response = await crud.getData(AppLink.globaldashboard);
    return response.fold((l) => l, (r) => r);
  }
  Future<dynamic> getRevenueDashboardData() async {
    var response = await crud.getData(AppLink.revenuedashboard);
    return response.fold((l) => l, (r) => r);
  } 
  Future<dynamic> getGrowthDashboardData() async {
    var response = await crud.getData(AppLink.growthdashboard);
    return response.fold((l) => l, (r) => r);
  } 
  Future<dynamic> getTopStoresDashboardData() async {
    var response = await crud.getData(AppLink.topstoresdashboard);
    return response.fold((l) => l, (r) => r);
  }

  // Get admin dashboard
  Future<dynamic> getAdminDashboard() async {
    var response = await crud.getData(AppLink.admindashboard);
    return response.fold((l) => l, (r) => r);
  }

  // Get orders stats
  Future<dynamic> getOrdersStats() async {
    var response = await crud.getData(AppLink.adminorderstats);
    return response.fold((l) => l, (r) => r);
  }

  // Get products stats
  Future<dynamic> getProductsStats() async {
    var response = await crud.getData(AppLink.adminProductStats);
    return response.fold((l) => l, (r) => r);
  }

  // Get revenue analytics
  Future<dynamic> getRevenueAnalytics() async {
    var response = await crud.getData(AppLink.revenuedashboard);
    return response.fold((l) => l, (r) => r);
  }

  // Get growth analytics
  Future<dynamic> getGrowthAnalytics() async {
    var response = await crud.getData(AppLink.growthdashboard);
    return response.fold((l) => l, (r) => r);
  }
}