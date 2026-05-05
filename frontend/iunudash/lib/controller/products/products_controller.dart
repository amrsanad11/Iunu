import 'package:get/get.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/functions/handlingdata.dart';
import 'package:iunudash/data/datasource/remote/products/products_data.dart';

class ProductsController extends GetxController {
  ProductsData productsData = ProductsData(Get.find());
  StatusRequest statusRequest = StatusRequest.none;
  List products = [];
  dynamic productDetails;
  dynamic productStats;
  
  @override
  void onInit() {
    getProducts();
    super.onInit();
  }

  getProducts() async {
    statusRequest = StatusRequest.loading;
    var response = await productsData.getProducts();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        products = response['data']['products'] ?? [];
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  getProductDetails(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await productsData.getProductDetails(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        productDetails = response['product'] ?? response;
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  createProduct(Map<String, dynamic> productData) async {
    statusRequest = StatusRequest.loading;
    var response = await productsData.createProduct(productData);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        products.add(response['product'] ?? {});
        Get.snackbar('Success', 'Product created successfully');
        getProducts();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  updateProduct(String id, Map<String, dynamic> productData) async {
    statusRequest = StatusRequest.loading;
    var response = await productsData.updateProduct(id, productData);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Product updated successfully');
        getProducts();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  deleteProduct(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await productsData.deleteProduct(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Product deleted successfully');
        getProducts();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  getProductStats() async {
    statusRequest = StatusRequest.loading;
    var response = await productsData.getProductStats();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        productStats = response['stats'] ?? response;
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  getProductsListAll() async {
    statusRequest = StatusRequest.loading;
    var response = await productsData.getProductsListAll();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        products = response['products'] ?? [];
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  getProductBulk() async {
    statusRequest = StatusRequest.loading;
    var response = await productsData.getProductBulk();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        products = response['products'] ?? [];
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  productApprove(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await productsData.productApprove(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Product approved successfully');
        getProducts();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  productReject(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await productsData.productReject(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Product rejected successfully');
        getProducts();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  productFeature(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await productsData.productFeature(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Product featured successfully');
        getProducts();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  productActivate(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await productsData.productActivate(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Product activated successfully');
        getProducts();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  productDeactivate(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await productsData.productDeactivate(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Product deactivated successfully');
        getProducts();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }
}

