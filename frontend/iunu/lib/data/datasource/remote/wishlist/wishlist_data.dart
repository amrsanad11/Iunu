import 'package:iunu/apilinks.dart';
import 'package:iunu/core/class/crud.dart';

class WishlistData {
  Crud crud;
  WishlistData(this.crud);

  Future<dynamic> getWishlist() async {
    var response = await crud.getData(AppLink.wishlists);
    return response.fold((l) => l, (r) => r);
  }

  Future<dynamic> addToWishlist(String productId) async {
    var response = await crud.postData(AppLink.addToWishlist, {
      'product_id': productId,
    });
    return response.fold((l) => l, (r) => r);
  }

  Future<dynamic> removeFromWishlist(String productId) async {
    var response = await crud.deleteData(AppLink.removeFromWishlist(productId));
    return response.fold((l) => l, (r) => r);
  }

  Future<dynamic> toggleWishlist(String productId) async {
    var response = await crud.getData(AppLink.toggleWishlist(productId));
    return response.fold((l) => l, (r) => r);
  }

  Future<dynamic> getWishlistCount() async {
    var response = await crud.getData(AppLink.getWishlistCount());
    return response.fold((l) => l, (r) => r);
  }
}
