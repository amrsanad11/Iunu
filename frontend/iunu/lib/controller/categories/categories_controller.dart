import 'package:iunu/core/class/StatusRequest.dart';
import 'package:iunu/core/constant/routes.dart';
import 'package:iunu/core/functions/handlingdata.dart';
import 'package:iunu/data/datasource/remote/categories/categories_data.dart';
import 'package:iunu/data/datasource/remote/products/products_data.dart';
import 'package:iunu/view/screen/categories/categroes_from_home.dart';
import 'package:get/get.dart';

class CategoriesController extends GetxController {
  CategoriesData categoriesData = CategoriesData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;

  List categories = [];
  Map<String, dynamic>? selectedCategory;

  ProductsData productsData = ProductsData(Get.find());
  List products = [];
  @override
  void onInit() {
    super.onInit();
    loadCategories();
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

  void goToCategoryProducts(
    String categoryId,
    String categoryName,
    Map<String, dynamic>? category,
  ) {
    loadProductsByCategory(categoryId);
    print("products: $products");
    Get.to(
      CategroesFromHome(),
      arguments: {
        'categoryId': categoryId,
        'categoryName': categoryName,
        'category': category,
        'products': products,
      },
    );
  }

  Future<void> loadProductsByCategory(String categoryId) async {
    statusRequest = StatusRequest.loading;
    update();
    var response = await productsData.getProductsByCategory(categoryId);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        List newProducts = response['data'] ?? [];
        products = newProducts;
        if (products.isEmpty) {
          statusRequest = StatusRequest.empty;
        }
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  // Future<void> refresh() async {
  //   await loadCategories();
  // }
}
