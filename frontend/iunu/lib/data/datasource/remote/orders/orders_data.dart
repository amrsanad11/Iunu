import 'package:iunu/apilinks.dart';
import 'package:iunu/core/class/crud.dart';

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
    var response = await crud.getData(AppLink.allOrders);
    return response.fold((l) => l, (r) => r);
  }

  // Get order details
  Future<dynamic> getOrderDetails(String orderId) async {
    var response = await crud.getData(AppLink.orderDetails(orderId));
    return response.fold((l) => l, (r) => r);
  }

  // Cancel order
  Future<dynamic> cancelOrder(String orderId) async {
    var response = await crud.postData(AppLink.cancelOrder(orderId), {});
    return response.fold((l) => l, (r) => r);
  }

  // Confirm delivery
  Future<dynamic> confirmDelivery(String orderId) async {
    var response = await crud.postData(AppLink.confirmDelivery(orderId), {});
    return response.fold((l) => l, (r) => r);
  }

  Future<dynamic> trackOrder(String orderId) async {
    var response = await crud.getData(AppLink.trackOrder(orderId));
    return response.fold((l) => l, (r) => r);
  }
}
