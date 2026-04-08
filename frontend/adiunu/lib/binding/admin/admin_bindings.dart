import 'package:get/get.dart';
import 'package:adiunu/controller/admin/admin_dashboard_controller.dart';
import 'package:adiunu/controller/admin/admin_orders_controller.dart';
import 'package:adiunu/controller/admin/admin_products_controller.dart';
import 'package:adiunu/controller/admin/admin_categories_controller.dart';
import 'package:adiunu/controller/admin/admin_users_controller.dart';
import 'package:adiunu/controller/admin/admin_banners_controller.dart';
import 'package:adiunu/controller/admin/admin_reviews_controller.dart';
import 'package:adiunu/core/class/crud.dart';

class AdminDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(Crud());
    Get.lazyPut<AdminDashboardController>(() => AdminDashboardController());
  }
}

class AdminOrdersBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(Crud());
    Get.lazyPut<AdminOrdersController>(() => AdminOrdersController());
  }
}

class AdminProductsBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(Crud());
    Get.lazyPut<AdminProductsController>(() => AdminProductsController());
  }
}

class AdminCategoriesBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(Crud());
    Get.lazyPut<AdminCategoriesController>(() => AdminCategoriesController());
  }
}

class AdminUsersBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(Crud());
    Get.lazyPut<AdminUsersController>(() => AdminUsersController());
  }
}

class AdminBannersBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(Crud());
    Get.lazyPut<AdminBannersController>(() => AdminBannersController());
  }
}

class AdminReviewsBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(Crud());
    Get.lazyPut<AdminReviewsController>(() => AdminReviewsController());
  }
}
