import 'package:iunu/apilinks.dart';
import 'package:iunu/core/class/crud.dart';

class ProductsData {
  Crud crud;
  ProductsData(this.crud);

  // Get all products with filters
  Future<dynamic> getProducts() async {
    var response = await crud.getData(AppLink.products);
    return response.fold((l) => l, (r) => r);
  }

  // Get product details
  Future<dynamic> getProductDetails(String productId) async {
    var response = await crud.getData(AppLink.productDetails(productId));
    return response.fold((l) => l, (r) => r);
  }

  // Get product reviews
  Future<dynamic> getProductReviews(String productId) async {
    var response = await crud.getData(AppLink.productReviews(productId));
    return response.fold((l) => l, (r) => r);
  }

  // Get products by category
  Future<dynamic> getProductsByCategory(String categoryId) async {
    var response = await crud.getData(AppLink.productByCategory(categoryId));
    return response.fold((l) => l, (r) => r);
  }
}
