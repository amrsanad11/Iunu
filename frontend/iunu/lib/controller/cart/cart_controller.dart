import 'package:iunu/core/class/StatusRequest.dart';
import 'package:iunu/core/constant/routes.dart';
import 'package:iunu/core/functions/handlingdata.dart';
import 'package:iunu/data/datasource/remote/cart/cart_data.dart';
import 'package:get/get.dart';

class CartController extends GetxController {
  CartData cartData = CartData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;

  List cartItems = [];
  double subtotal = 0.0;
  double tax = 0.0;
  double shipping = 0.0;
  double total = 0.0;
  Map<String, dynamic> cartdata = {};

  @override
  void onInit() {
    super.onInit();
    loadCart();
  }

  Future<void> loadCart() async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await cartData.getCart();
    statusRequest = handlingData(response);

    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        cartItems = response['data']['items'];
        calculateTotals();
        cartdata = response['data'];

        if (cartItems.isEmpty) {
          statusRequest = StatusRequest.empty;
        }
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  void calculateTotals() {
    subtotal = 0.0;

    for (var item in cartItems) {
      double price = double.tryParse(item['price'].toString()) ?? 0.0;
      int quantity = int.tryParse(item['quantity'].toString()) ?? 0;
      subtotal += price * quantity;
    }

    tax = subtotal * 0.15; // 15% tax
    shipping = subtotal > 100 ? 0.0 : 10.0; // Free shipping over $100
    total = subtotal + tax + shipping;

    update();
  }

  Future<void> updateQuantity(String productId, int newQuantity) async {
    if (newQuantity < 1) return;

    statusRequest = StatusRequest.loading;
    update();

    var response = await cartData.updateCartItem(productId, newQuantity);
    var status = handlingData(response);

    if (status == StatusRequest.success) {
      if (response['status'] == 'success') {
        // Update local cart item
        var index = cartItems.indexWhere(
          (item) => item['product_id'] == productId,
        );
        if (index != -1) {
          cartItems[index]['quantity'] = newQuantity;
          calculateTotals();
          loadCart();
        }

        Get.snackbar(
          'Success',
          'Cart updated',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }

    statusRequest = StatusRequest.success;
    update();
  }

  Future<void> removeItem(String productId) async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await cartData.removeFromCart(productId);
    var status = handlingData(response);

    if (status == StatusRequest.success) {
      if (response['status'] == 'success') {
        cartItems.removeWhere((item) => item['product_id'] == productId);
        calculateTotals();
        loadCart();

        if (cartItems.isEmpty) {
          statusRequest = StatusRequest.empty;
        } else {
          statusRequest = StatusRequest.success;
        }

        Get.snackbar(
          'Success',
          'Item removed from cart',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
    update();
  }

  void incrementQuantity(String productId) {
    var item = cartItems.firstWhere((item) => item['product_id'] == productId);
    int currentQuantity = int.tryParse(item['quantity'].toString()) ?? 0;
    updateQuantity(productId, currentQuantity + 1);
    loadCart();
  }

  void decrementQuantity(String productId) {
    var item = cartItems.firstWhere((item) => item['product_id'] == productId);
    int currentQuantity = int.tryParse(item['quantity'].toString()) ?? 0;
    if (currentQuantity > 1) {
      updateQuantity(productId, currentQuantity - 1);
      loadCart();
    }
  }

  Future<void> clearCart() async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await cartData.clearCart();
    var status = handlingData(response);

    if (status == StatusRequest.success) {
      if (response['status'] == 'success') {
        cartItems.clear();
        calculateTotals();
        loadCart();
        statusRequest = StatusRequest.success;
      }
    }
    update();
  }

  Future<void> addToCart(String productId, int quantity) async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await cartData.addToCart(productId, quantity);
    var status = handlingData(response);

    if (status == StatusRequest.success) {
      if (response['status'] == 'success') {
        cartItems.add(response['data']);
        calculateTotals();
        loadCart();
        Get.snackbar(
          'Success',
          'Item added to cart',
          snackPosition: SnackPosition.BOTTOM,
        );

        statusRequest = StatusRequest.success;
      }
    }
    update();
  }

  void goToCheckout() {
    if (cartItems.isEmpty) {
      Get.snackbar(
        'Cart Empty',
        'Please add items to cart before checkout',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    Get.toNamed(
      AppRoutes.checkout,
      arguments: {
        'cartdata': cartdata,
        'cartItems': cartItems,
        'subtotal': subtotal,
        'tax': tax,
        'shipping': shipping,
        'total': total,
      },
    );
  }

  void goToProduct(String productId) {
    Get.toNamed(AppRoutes.product, arguments: {'productId': productId});
  }

  // Future<void> refresh() async {
  //   await loadCart();
  // }
}
