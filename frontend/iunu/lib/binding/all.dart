import 'package:iunu/binding/address/address_binding.dart';
import 'package:iunu/binding/auth/auth_binding.dart';
import 'package:iunu/binding/cart/cart_binding.dart';
import 'package:iunu/binding/categories/categories_binding.dart';
import 'package:iunu/binding/checkout/checkout_binding.dart';
import 'package:iunu/binding/home/home_binding.dart';
import 'package:iunu/binding/notifications/notifications_binding.dart';
import 'package:iunu/binding/orders/orders_binding.dart';
import 'package:iunu/binding/products/products_binding.dart';
import 'package:iunu/binding/profile/change_password_binding.dart';
import 'package:iunu/binding/profile/profile_binding.dart';
import 'package:iunu/binding/search/search_binding.dart';
import 'package:iunu/binding/wishlist/wishlist_binding.dart';
import 'package:iunu/controller/home/home_controller.dart';
import 'package:iunu/core/class/crud.dart';
import 'package:iunu/core/services/analytics_service.dart';
import 'package:iunu/core/services/services.dart';
import 'package:get/get.dart';

class BindingsAll extends Bindings {
  @override
  void dependencies() {
    Get.put(Crud());
    Get.put(MyServices());
    Get.put(AnalyticsService());
    AddressBinding();
    CartBinding();
    HomeBinding();
    WishlistBinding();
    RegisterBinding();
    LoginBinding();
    VerifyCodeBinding();
    ForgetPasswordBinding();
    ResetPasswordBinding();
    CategoriesBinding();
    CheckoutBinding();
    HomeBinding();
    NotificationsBinding();
    OrdersBinding();
    ProductsBinding();
    ChangePasswordBinding();
    ProfileBinding();
    SearchBinding();
    WishlistBinding();
    Get.put(HomeController());
  }
}
