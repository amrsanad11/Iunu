import 'package:iunu/core/class/StatusRequest.dart';
import 'package:iunu/core/functions/handlingdata.dart';
import 'package:iunu/data/datasource/remote/cart/cart_data.dart';
import 'package:iunu/data/datasource/remote/products/products_data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductsController extends GetxController {
  ProductsData productsData = ProductsData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;

  List products = [];
  String? categoryId;
  String? searchQuery;
  Map<String, dynamic>? category;
  double? minPrice;
  double? maxPrice;
 
  int currentPage = 1;
  int totalPages = 1;
  bool hasMore = true;

  late ScrollController scrollController;
  @override
  void onInit() {
    super.onInit();

    // Get arguments if coming from category or search
    final args = Get.arguments;
    if (args != null) {
      categoryId = args['categoryId'];
      searchQuery = args['query'];
      category = args['category'];
      products = args['products'] ?? [];
    }

    // Only load products by category if categoryId is not null
    if (categoryId != null) {
      loadProductsByCategory(categoryId!);
    } else {
      loadProducts(); // load all products if no category
    }

    scrollController = ScrollController();
    scrollController.addListener(_scrollListener);
  }

  void _scrollListener() {
    if (scrollController.position.pixels ==
        scrollController.position.maxScrollExtent) {
      if (hasMore && statusRequest != StatusRequest.loading) {
        loadMore();
      }
    }
  }

  Future<void> loadProducts({bool refresh = false}) async {
    if (refresh) {
      currentPage = 1;
      products.clear();
    }

    statusRequest = StatusRequest.loading;
    update();
    var response = await productsData.getProducts();
    // print("response : $response");
    statusRequest = handlingData(response);
    // print("statusRequest : $statusRequest");
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        List newProducts = response['data'] ?? [];
        // print("newProducts : $newProducts");
        if (refresh) {
          products = newProducts;
        } else {
          products.addAll(newProducts);
        }

        // totalPages = response['data']['total_pages'] ?? 1;
        // hasMore = currentPage < totalPages;

        if (products.isEmpty) {
          statusRequest = StatusRequest.empty;
        }
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  Future<void> loadMore() async {
    if (hasMore) {
      currentPage++;
      await loadProducts();
    }
  }

  void applyFilters({double? min, double? max}) {
    minPrice = min;
    maxPrice = max;
    loadProducts(refresh: true);
  }

  void clearFilters() {
    minPrice = null;
    maxPrice = null;
    loadProducts(refresh: true);
  }

  // Future<void> addToCart(String productId , int quantity) async {
  //   statusRequest = StatusRequest.loading;
  //   update();

  //   var response = await cartData.addToCart(productId , quantity);
  //   var status = handlingData(response);

  //   if (status == StatusRequest.success) {
  //     if (response['status'] == 'success') {
  //       cartItems.add(response['data']);
  //       calculateTotals();
  //       statusRequest = StatusRequest.success;
  //     }
  //   }
  //   update();
  // }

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

  void goToProductDetails(String productId, Map<String, dynamic>? product) {
    Get.toNamed(
      '/product',
      arguments: {'productId': productId, "product": product},
    );
  }

  // Future<void> refresh() async {
  //   await loadProducts(refresh: true);
  // }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }
}
