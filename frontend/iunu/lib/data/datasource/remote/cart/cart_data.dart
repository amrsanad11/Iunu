import 'package:iunu/apilinks.dart';
import 'package:iunu/core/class/crud.dart';

class CartData {
  Crud crud;
  CartData(this.crud);

  // Get cart items
  Future<dynamic> getCart() async {
    var response = await crud.getData(AppLink.carts);
    return response.fold((l) => l, (r) => r);
  }

  // Add item to cart
  Future<dynamic> addToCart(String productId, int quantity) async {
    var response = await crud.postData(AppLink.addToCart, {
      'product_id': productId,
      'quantity': quantity,
    });
    return response.fold((l) => l, (r) => r);
  }

  // Update cart item quantity
  Future<dynamic> updateCartItem(String productId, int quantity) async {
    var response = await crud.putData(AppLink.updateCartItem(productId), {
      'quantity': quantity,
    });
    return response.fold((l) => l, (r) => r);
  }

  // Remove item from cart
  Future<dynamic> removeFromCart(String productId) async {
    var response = await crud.deleteData(AppLink.deleteCartItem(productId));
    return response.fold((l) => l, (r) => r);
  }

  Future<dynamic> clearCart() async {
    var response = await crud.deleteData(AppLink.clearCart);
    return response.fold((l) => l, (r) => r);
  }
}
