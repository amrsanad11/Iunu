import 'package:adiunu/core/class/StatusRequest.dart';
import 'package:adiunu/core/functions/handlingdata.dart';
import 'package:adiunu/data/datasource/remote/products/products_data.dart';
// import 'package:adiunu/data/datasource/remote/cart/cart_data.dart';
import 'package:get/get.dart';

class ProductDetailsController extends GetxController {
  ProductsData productsData = ProductsData(Get.find());
  // CartData cartData = CartData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;
  StatusRequest addToCartStatus = StatusRequest.none;

  Map<String, dynamic>? product;

  List reviews = [];

  int quantity = 1;
  int currentImageIndex = 0;

  @override
  void onInit() {
    super.onInit();
    product = Get.arguments['product'];
    if (Get.arguments != null && Get.arguments['productId'] != null) {
      loadProductDetails(Get.arguments['productId']);
    }
  }

  Future<void> loadProductDetails(String productId) async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await productsData.getProductDetails(productId);
    statusRequest = handlingData(response);

    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        product = response['data'];
        reviews = response['data']['reviews'] ?? [];

        await loadProductReviews(productId);
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  Future<void> loadProductReviews(String productId) async {
    var response = await productsData.getProductReviews(productId);
    var status = handlingData(response);

    if (status == StatusRequest.success) {
      if (response['status'] == 'success') {
        reviews = response['data']['reviews'] ?? [];
      }
    }
    update();
  }

  void incrementQuantity() {
    quantity++;
    update();
  }

  void decrementQuantity() {
    if (quantity > 1) {
      quantity--;
      update();
    }
  }

  void onImageChanged(int index) {
    currentImageIndex = index;
    update();
  }

  // Future<void> addToCart() async {
  //   if (product == null) return;

  //   addToCartStatus = StatusRequest.loading;
  //   update();

  //   var response = await cartData.addToCart(product!['id'], quantity);

  //   addToCartStatus = handlingData(response);

  //   if (addToCartStatus == StatusRequest.success) {
  //     if (response['status'] == 'success') {
  //       Get.snackbar(
  //         'Success',
  //         'Product added to cart',
  //         snackPosition: SnackPosition.BOTTOM,
  //       );
  //     } else {
  //       Get.snackbar(
  //         'Error',
  //         response['message'] ?? 'Failed to add to cart',
  //         snackPosition: SnackPosition.BOTTOM,
  //       );
  //     }
  //   }

  //   addToCartStatus = StatusRequest.none;
  //   update();
  // }

  void goToCart() {
    Get.toNamed('/cart');
  }

  void goToReviews() {
    // Navigate to reviews screen with product ID
    if (product != null) {
      Get.toNamed('/reviews', arguments: {'productId': product!['id']});
    }
  }
}
