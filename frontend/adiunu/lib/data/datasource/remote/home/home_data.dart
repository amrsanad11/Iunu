import 'package:adiunu/apilinks.dart';
import 'package:adiunu/core/class/crud.dart';

class HomeData {
  Crud crud;
  HomeData(this.crud);

  // this is home page for admin app so we will have some specific endpoints for admin dashboard like stats, recent orders, recent reviews, etc.

  // Get all banners
  Future<dynamic> getBanners() async {
    var response = await crud.getData(AppLink.adminBannersList);
    return response.fold((l) => l, (r) => r);
  }

  // Get banners by type
  // Future<dynamic> getBannersByType(String type) async {
  //   var response = await crud.getData(AppLink.adminBannerByType(type));
  //   return response.fold((l) => l, (r) => r);
  // }

  // Get categories
  Future<dynamic> getCategories() async {
    var response = await crud.getData(AppLink.categories);
    return response.fold((l) => l, (r) => r);
  }

  // Get featured/popular products (using search with filters)
  Future<dynamic> getFeaturedProducts({int page = 1, int limit = 10}) async {
    var response = await crud.getData(AppLink.adminProducts);
    return response.fold((l) => l, (r) => r);
  }

  // Get recent orders
  Future<dynamic> getRecentOrders({int page = 1, int limit = 10}) async {
    var response = await crud.getData(AppLink.adminOrdersList);
    return response.fold((l) => l, (r) => r);
  }

  // Get recent reviews
  // Future<dynamic> getRecentReviews({int page = 1, int limit = 10}) async {
  //   var response = await crud.getData(AppLink.adminReviewsList);
  //   return response.fold((l) => l, (r) => r);
  // }

  // // Get recent notifications
  // Future<dynamic> getRecentNotifications({int page = 1, int limit = 10}) async {
  //   var response = await crud.getData(AppLink.adminNotificationsList);
  //   return response.fold((l) => l, (r) => r);
  // }

  // Get dashboard admin
  Future<dynamic> getDashboardadmin() async {
    var response = await crud.getData(AppLink.admindashboard);
    return response.fold((l) => l, (r) => r);
  }

  // Get dashboard delivery
  Future<dynamic> getDashboardDelivery() async {
    var response = await crud.getData(AppLink.deliverydashboard);
    return response.fold((l) => l, (r) => r);
  }

  // Get dashboard global
  Future<dynamic> getDashboardGlobal() async {
    var response = await crud.getData(AppLink.globaldashboard);
    return response.fold((l) => l, (r) => r);
  }

  // Get dashboard revenue analytics
  Future<dynamic> getDashboardRevenueAnalytics() async {
    var response = await crud.getData(AppLink.revenuedashboard);
    return response.fold((l) => l, (r) => r);
  }

  // Get dashboard growth analytics
  Future<dynamic> getDashboardGrowthAnalytics() async { 
    var response = await crud.getData(AppLink.growthdashboard);
    return response.fold((l) => l, (r) => r);
  }

  // Get dashboard top stores analytics
  Future<dynamic> getDashboardTopStoresAnalytics() async {
    var response = await crud.getData(AppLink.topstoresdashboard);
    return response.fold((l) => l, (r) => r);
  }


}
