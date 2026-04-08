import 'package:iunu/apilinks.dart';
import 'package:iunu/core/class/crud.dart';

class CheckoutData {
  Crud crud;
  CheckoutData(this.crud);

  // Create order
  Future<dynamic> createOrder(Map<String, dynamic> orderData) async {
    var response = await crud.postData(AppLink.createOrder, orderData);
    return response.fold((l) => l, (r) => r);
  }

  // Initiate payment
  Future<dynamic> createCheckout(Map<String, dynamic> checkoutData) async {
    var response = await crud.postData(AppLink.checkoutCreate, checkoutData);
    return response.fold((l) => l, (r) => r);
  }

  // Verify payment
  Future<dynamic> verifyPayment(String orderId) async {
    var response = await crud.getData(AppLink.verifyPayment(orderId));
    return response.fold((l) => l, (r) => r);
  }

  // Get payment status
  Future<dynamic> getPaymentStatus(String orderId) async {
    var response = await crud.getData(AppLink.confirmDelivery(orderId));
    return response.fold((l) => l, (r) => r);
  }

  Future<dynamic> getMethods() async {
    var response = await crud.getData(AppLink.paymentMethods);
    return response.fold((l) => l, (r) => r);
  }
}
