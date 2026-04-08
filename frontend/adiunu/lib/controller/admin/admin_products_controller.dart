import 'package:adiunu/core/class/StatusRequest.dart';
import 'package:adiunu/core/functions/handlingdata.dart';
import 'package:adiunu/data/datasource/remote/products/products_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminProductsController extends GetxController {
  ProductsData productsData = ProductsData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;
  List products = [];
  String selectedStatus = 'all';
  int currentPage = 1;
  int totalPages = 1;
  bool hasMore = true;

  late ScrollController scrollController;
  final Map<String, StatusRequest> itemActionStatus = {};

  // ✓ Rate limiting
  DateTime? _lastLoadTime;
  static const Duration _loadDebounce = Duration(milliseconds: 500);

  final List<String> statuses = [
    'all',
    'pending',
    'approved',
    'rejected',
    'active',
    'inactive',
  ];

  @override
  void onInit() {
    super.onInit();
    scrollController = ScrollController();
    scrollController.addListener(_scrollListener);
    loadProducts();
  }

  void _scrollListener() {
    if (scrollController.position.pixels >= 
        scrollController.position.maxScrollExtent * 0.8) {
      if (hasMore && statusRequest != StatusRequest.loading) {
        loadMore();
      }
    }
  }

  Future<void> loadProducts({bool refresh = false}) async {
    // ✓ Debounce to prevent rapid requests
    if (_lastLoadTime != null) {
      final timeSinceLastLoad = DateTime.now().difference(_lastLoadTime!);
      if (timeSinceLastLoad < _loadDebounce) {
        return;
      }
    }
    _lastLoadTime = DateTime.now();

    if (refresh) {
      currentPage = 1;
      products.clear();
      itemActionStatus.clear();
    }

    statusRequest = StatusRequest.loading;
    update();

    try {
      var response = await productsData.getProducts(
        // page: currentPage,
        // limit: 20,
      );

      statusRequest = handlingData(response);
      if (statusRequest == StatusRequest.success) {
        if (response['status'] == 'success' && response['data'] != null) {
          List newProducts = response['data']['products'] ?? [];
          
          if (refresh) {
            products = newProducts;
          } else {
            products.addAll(newProducts);
          }
          
          totalPages = response['data']['total_pages'] ?? 1;
          hasMore = currentPage < totalPages;
          
          if (products.isEmpty) {
            statusRequest = StatusRequest.empty;
          }
        } else {
          statusRequest = StatusRequest.failure;
        }
      }
    } catch (e, stackTrace) {
      if (kDebugMode) {
        print('Load products error: $e\nStackTrace: $stackTrace');
      }
      statusRequest = StatusRequest.failure;
    }

    update();
  }

  Future<void> loadMore() async {
    if (!hasMore || currentPage >= totalPages) return;
    currentPage++;
    await loadProducts();
  }

  void onStatusFilterChanged(String status) {
    selectedStatus = status;
    currentPage = 1;
    products.clear();
    itemActionStatus.clear();
    loadProducts();
  }

  // ✓ Per-item action status
  Future<void> approveProduct(String productId) async {
    if (!_canPerformAction(productId)) return;

    itemActionStatus[productId] = StatusRequest.loading;
    update();

    try {
      var response = await productsData.approveProduct(productId);
      itemActionStatus[productId] = handlingData(response);

      if (itemActionStatus[productId] == StatusRequest.success) {
        Get.snackbar('Success', 'Product approved successfully');
        await loadProducts(refresh: true);
      } else {
        Get.snackbar('Error', 'Failed to approve product');
      }
    } catch (e) {
      if (kDebugMode) print('Approve error: $e');
      itemActionStatus[productId] = StatusRequest.failure;
      Get.snackbar('Error', 'An error occurred');
    }

    update();
  }

  Future<void> rejectProduct(String productId) async {
    if (!_canPerformAction(productId)) return;

    itemActionStatus[productId] = StatusRequest.loading;
    update();

    try {
      var response = await productsData.rejectProduct(productId);
      itemActionStatus[productId] = handlingData(response);

      if (itemActionStatus[productId] == StatusRequest.success) {
        Get.snackbar('Success', 'Product rejected');
        await loadProducts(refresh: true);
      } else {
        Get.snackbar('Error', 'Failed to reject product');
      }
    } catch (e) {
      if (kDebugMode) print('Reject error: $e');
      itemActionStatus[productId] = StatusRequest.failure;
    }

    update();
  }

  Future<void> activateProduct(String productId) async {
    if (!_canPerformAction(productId)) return;

    itemActionStatus[productId] = StatusRequest.loading;
    update();

    try {
      var response = await productsData.activateProduct(productId);
      itemActionStatus[productId] = handlingData(response);

      if (itemActionStatus[productId] == StatusRequest.success) {
        Get.snackbar('Success', 'Product activated');
        await loadProducts(refresh: true);
      } else {
        Get.snackbar('Error', 'Failed to activate product');
      }
    } catch (e) {
      if (kDebugMode) print('Activate error: $e');
      itemActionStatus[productId] = StatusRequest.failure;
    }

    update();
  }

  Future<void> deactivateProduct(String productId) async {
    if (!_canPerformAction(productId)) return;

    itemActionStatus[productId] = StatusRequest.loading;
    update();

    try {
      var response = await productsData.deactivateProduct(productId);
      itemActionStatus[productId] = handlingData(response);

      if (itemActionStatus[productId] == StatusRequest.success) {
        Get.snackbar('Success', 'Product deactivated');
        await loadProducts(refresh: true);
      } else {
        Get.snackbar('Error', 'Failed to deactivate product');
      }
    } catch (e) {
      if (kDebugMode) print('Deactivate error: $e');
      itemActionStatus[productId] = StatusRequest.failure;
    }

    update();
  }

  bool _canPerformAction(String productId) {
    if (itemActionStatus[productId] == StatusRequest.loading) {
      Get.snackbar('Info', 'Please wait for the previous action to complete');
      return false;
    }
    return true;
  }

  Future<void> deleteProduct(String productId) async {
    if (!_canPerformAction(productId)) return;

    itemActionStatus[productId] = StatusRequest.loading;
    update();

    try {
      var response = await productsData.deleteProduct(productId);
      itemActionStatus[productId] = handlingData(response);

      if (itemActionStatus[productId] == StatusRequest.success) {
        Get.snackbar('Success', 'Product deleted');
        await loadProducts(refresh: true);
      } else {
        Get.snackbar('Error', 'Failed to delete product');
      }
    } catch (e) {
      if (kDebugMode) print('Delete error: $e');
      itemActionStatus[productId] = StatusRequest.failure;
    }

    update();
  }

  void goToProductDetails(String productId) {
    Get.toNamed('/admin/product-details', arguments: {'productId': productId});
  }

  void goToCreateProduct() {
    Get.toNamed('/admin/create-product');
  }

  Future<void> refresh() async {
    await loadProducts(refresh: true);
  }

  @override
  void onDispose() {
    scrollController.removeListener(_scrollListener);
    scrollController.dispose();
    // super.onDispose(); 
  }
}
