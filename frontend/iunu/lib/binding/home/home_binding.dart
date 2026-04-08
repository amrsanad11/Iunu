import 'package:iunu/controller/cart/cart_controller.dart';
import 'package:iunu/controller/products/products_controller.dart';
import 'package:iunu/controller/search/search_controller.dart';
import 'package:iunu/controller/wishlist/wishlist_controller.dart';
import 'package:get/get.dart';
import '../../controller/home/home_controller.dart';
import '../../core/class/crud.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(Crud());
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<CartController>(() => CartController());
    Get.lazyPut<WishlistController>(() => WishlistController());
    // Get.lazyPut<ProductsController>(() => ProductsController());
    Get.lazyPut<SearchController>(() => SearchController());
  }
}
