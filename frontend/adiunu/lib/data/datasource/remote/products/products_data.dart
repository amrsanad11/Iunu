import 'package:adiunu/apilinks.dart';
import 'package:adiunu/core/class/crud.dart';

class ProductsData {
  Crud crud;
  ProductsData(this.crud);

  // Get all products with filters
  Future<dynamic> getProducts() async {
    var response = await crud.getData(AppLink.adminProductsList);
    return response.fold((l) => l, (r) => r);
  }

  // Get product details
  Future<dynamic> getProductDetails(String productId) async {
    var response = await crud.getData(AppLink.adminProductDetails(productId));
    return response.fold((l) => l, (r) => r);
  }

  // Get product reviews
  Future<dynamic> getProductReviews(String productId) async {
    var response = await crud.getData(AppLink.adminProductsFeature(productId));
    return response.fold((l) => l, (r) => r);
  }

  // Get products by category
  Future<dynamic> getProductsByCategory(String categoryId) async {
    var response = await crud.getData(AppLink.adminProductsFeature(categoryId));
    return response.fold((l) => l, (r) => r);
  }

  // Get products by brand
  Future<dynamic> getProductsByBrand(String brandId) async {
    var response = await crud.getData(AppLink.adminProductsFeature(brandId));
    return response.fold((l) => l, (r) => r);
  }
  // Create product
  Future<dynamic> createProduct(Map<String, dynamic> productData) async {
    var response = await crud.postData(AppLink.adminCreateProduct, productData);
    return response.fold((l) => l, (r) => r);
  }
  // Update product
  Future<dynamic> updateProduct(String productId, Map<String, dynamic> productData) async {
    var response = await crud.putData(AppLink.adminUpdateProduct(productId), productData);
    return response.fold((l) => l, (r) => r);
  }
  // Delete product
  Future<dynamic> deleteProduct(String productId) async {
    var response = await crud.deleteData(AppLink.adminProductsDelete(productId));
    return response.fold((l) => l, (r) => r);
  }
  // Bulk update product status
  Future<dynamic> bulkUpdateProductStatus(String productId, Map<String, dynamic> statusData 
  ) async {
    var response = await crud.putData(AppLink.adminBulkupdatestatusProduct(productId), statusData);
    return response.fold((l) => l, (r) => r);
  }
  // activate product
  Future<dynamic> activateProduct(String productId) async {
    var response = await crud.putData(AppLink.adminActivateProduct(productId), {});
    return response.fold((l) => l, (r) => r);
  }
  // deactivate product
  Future<dynamic> deactivateProduct(String productId) async {
    var response = await crud.putData(AppLink.adminDeactivateProduct(productId), {});
    return response.fold((l) => l, (r) => r);
  }
  // approve product
  Future<dynamic> approveProduct(String productId) async {
    var response = await crud.putData(AppLink.adminProductsApprove(productId), {});
    return response.fold((l) => l, (r) => r);
  }
  // reject product
  Future<dynamic> rejectProduct(String productId) async { 
    var response = await crud.putData(AppLink.adminProductsReject(productId), {});
    return response.fold((l) => l, (r) => r);
  }

}
