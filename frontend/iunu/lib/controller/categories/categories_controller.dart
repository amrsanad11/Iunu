import 'package:iunu/core/class/StatusRequest.dart';
import 'package:iunu/core/constant/routes.dart';
import 'package:iunu/core/functions/handlingdata.dart';
import 'package:iunu/data/datasource/remote/categories/categories_data.dart';
import 'package:iunu/data/datasource/remote/products/products_data.dart';
import 'package:iunu/view/screen/categories/category_products_screen.dart';
import 'package:get/get.dart';
import 'package:flutter/widgets.dart';

class CategoriesController extends GetxController with WidgetsBindingObserver {
  CategoriesData categoriesData = CategoriesData(Get.find());

  StatusRequest statusRequest = StatusRequest.none; // For categories display
  StatusRequest productStatusRequest =
      StatusRequest.none; // For products loading

  List categories = [];
  Map<String, dynamic>? selectedCategory;

  ProductsData productsData = ProductsData(Get.find());
  List products = [];
  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    loadCategories();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // هنا لما التطبيق يرجع من الخلفية
      productStatusRequest = StatusRequest.none;
      update();
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  Future<void> loadCategories() async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await categoriesData.getCategories();

    statusRequest = handlingData(response);

    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        categories = response['data']['categories'];
        if (categories.isEmpty) {
          statusRequest = StatusRequest.empty;
        }
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  Future<void> goToCategoryProducts(
    String categoryId,
    String categoryName,
    Map<String, dynamic>? category,
  ) async {
    await loadProductsByCategory(categoryId);
    Get.to(
      () => const CategoryProductsScreen(),
      arguments: {
        'categoryId': categoryId,
        'categoryName': categoryName,
        'category': category,
        'products': products,
      },
    );
  }

  Future<void> loadProductsByCategory(String categoryId) async {
    productStatusRequest = StatusRequest.loading;
    update();
    var response = await productsData.getProductsByCategory(categoryId);
    productStatusRequest = handlingData(response);
    if (productStatusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        List newProducts = response['data'] ?? [];
        products = newProducts;
        if (products.isEmpty) {
          productStatusRequest = StatusRequest.empty;
        }
      } else {
        productStatusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  // Future<void> refresh() async {
  //   await loadCategories();
  // }
}
