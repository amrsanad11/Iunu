import 'package:iunudash/routes/apilinks.dart';
import 'package:iunudash/core/class/crud.dart';

class OrdersData {
  Crud crud;
  OrdersData(this.crud);

  Future<dynamic> getOrders() async {
    var response = await crud.getData(ApiLinks.orders);
    return response.fold(
      (l) => throw Exception('Failed to load orders: $l'),
      (r) => r,
    );
  }

  Future<dynamic> getOrderDetails(String id) async {
    var response = await crud.getData(ApiLinks.orderDetails(id));
    return response.fold(
      (l) => throw Exception('Failed to load order: $l'),
      (r) => r,
    );
  }

  Future<dynamic> updateOrderStatus(String id, String status) async {
    var response = await crud.putData(ApiLinks.orderStatus(id),  {'status': status});
    return response.fold(
      (l) => throw Exception('Failed to update order status: $l'),
      (r) => r,
    );
  }

  Future<dynamic> deleteOrder(String id) async {
    var response = await crud.deleteData(ApiLinks.orderDelete(id));
    return response.fold(
      (l) => throw Exception('Failed to delete order: $l'),
      (r) => r,
    );
  }

  Future<dynamic> getSellerOrders() async {
    var response = await crud.getData(ApiLinks.ordersellerlist);
    return response.fold(
      (l) => throw Exception('Failed to load seller orders: $l'),
      (r) => r,
    );
  }

  Future<dynamic> getOrderStats() async {
    var response = await crud.getData(ApiLinks.orderstats);
    return response.fold(
      (l) => throw Exception('Failed to load order stats: $l'),
      (r) => r,
    );
  }

  Future<dynamic> confirmOrder(String id ) async {
    var response = await crud.postData(ApiLinks.orderConfirm(id), {});
    return response.fold(
      (l) => throw Exception('Failed to confirm order: $l'),
      (r) => r,
    );
  }

  Future<dynamic> cancelOrder(String id ) async {
    var response = await crud.postData(ApiLinks.orderCancel(id), {});
    return response.fold(
      (l) => throw Exception('Failed to cancel order: $l'),
      (r) => r,
    );
  }

  Future<dynamic> shipOrder(String id ) async {
    var response = await crud.postData(ApiLinks.orderShip(id), {});
    return response.fold(
      (l) => throw Exception('Failed to ship order: $l'),
      (r) => r,
    );
  }
}
