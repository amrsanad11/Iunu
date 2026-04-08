import 'package:adiunu/apilinks.dart';
import 'package:adiunu/core/class/crud.dart';

class OrdersData {
  Crud crud;
  OrdersData(this.crud);

  // Get all orders with filters
  Future<dynamic> getOrders({
    String? status,
    int page = 1,
    int limit = 20,
  }) async {
    var response = await crud.getData(
      AppLink.ordersWithFilters(status: status, page: page, limit: limit),
    );
    return response.fold((l) => l, (r) => r);
  }

  Future<dynamic> getAllOrders() async {
    var response = await crud.getData(AppLink.adminOrdersList);
    return response.fold((l) => l, (r) => r);
  }

  // Get order details
  Future<dynamic> getOrderDetails(String orderId) async {
    var response = await crud.getData(AppLink.adminOrderDetails(orderId));
    return response.fold((l) => l, (r) => r);
  }

  // Cancel order
  Future<dynamic> cancelOrder(String orderId) async {
    var response = await crud.postData(AppLink.adminCancelOrder(orderId), {});
    return response.fold((l) => l, (r) => r);
  }

  // Confirm delivery
  Future<dynamic> confirmDelivery(String orderId) async {
    var response = await crud.postData(AppLink.adminorderconfirm(orderId), {});
    return response.fold((l) => l, (r) => r);
  }

  // Future<dynamic> trackOrder(String orderId) async {
  //   var response = await crud.getData(AppLink.admin(orderId));
  //   return response.fold((l) => l, (r) => r);
  // }
  Future<dynamic> shipOrder(String orderId) async {
    var response = await crud.postData(AppLink.adminordership(orderId), {});
    return response.fold((l) => l, (r) => r);
  }
  Future<dynamic> updateOrderStatus(String orderId) async {
    var response = await crud.postData(AppLink.adminUpdateOrderStatus(orderId), {});
    return response.fold((l) => l, (r) => r);
  } 
  Future<dynamic> getOrderStats() async {
    var response = await crud.getData(AppLink.adminorderstats);
    return response.fold((l) => l, (r) => r);
  }

}
