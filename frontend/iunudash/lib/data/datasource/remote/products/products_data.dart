import 'package:iunudash/routes/apilinks.dart';
import 'package:iunudash/core/class/crud.dart';

 
class ProductsData {
  Crud crud;
  ProductsData(this.crud);

  Future<dynamic> getProducts() async {
    var response = await crud.getData(ApiLinks.products);
    return response.fold(
      (l) => l,
      (r) => throw Exception('Failed to load products: $r'),
    );
  }

  Future<dynamic> getProductDetails(String id) async {
    var response = await crud.getData(ApiLinks.productDetails(id));
    return response.fold(
      (l) => l,
      (r) => throw Exception('Failed to load product: $r'),
    );
  }

  Future<dynamic> createProduct(Map<String, dynamic> productData) async {
    var response = await crud.postData(ApiLinks.productcreate,  productData);
    return response.fold(
      (l) => l,
      (r) => throw Exception('Failed to create product: $r'),
    );
  }

  Future<dynamic> updateProduct(String id, Map<String, dynamic> productData) async {
    var response = await crud.putData(ApiLinks.productupdate(id), productData);
    return response.fold(
      (l) => l,
      (r) => throw Exception('Failed to update product: $r'),
    );
  }

  Future<dynamic> deleteProduct(String id) async {
    var response = await crud.deleteData(ApiLinks.productDelete(id));
    return response.fold(
      (l) => l,
      (r) => throw Exception('Failed to delete product: $r'),
    );
  }

  Future<dynamic> getProductStats() async {
    var response = await crud.getData(ApiLinks.productstats);
    return response.fold(
      (l) => l,
      (r) => throw Exception('Failed to load product stats: $r'),
    );
  }

  Future<dynamic> getProductsListAll() async {
    var response = await crud.getData(ApiLinks.productslistall);
    return response.fold(
      (l) => l,
      (r) => throw Exception('Failed to load products list: $r'),
    );
  }

  Future<dynamic> getProductBulk() async {
    var response = await crud.getData(ApiLinks.productbulk);
    return response.fold(
      (l) => l,
      (r) => throw Exception('Failed to load product bulk: $r'),
    );
  }

  Future<dynamic> productApprove(String id) async {
    var response = await crud.postData(ApiLinks.productApprove(id), {});
    return response.fold(
      (l) => l,
      (r) => throw Exception('Failed to approve product: $r'),
    );
  }

  Future<dynamic> productReject(String id) async {
    var response = await crud.postData(ApiLinks.productReject(id), {});
    return response.fold(
      (l) => l,
      (r) => throw Exception('Failed to reject product: $r'),
    );
  }

  Future<dynamic> productFeature(String id) async {
    var response = await crud.postData(ApiLinks.productFeature(id), {});
    return response.fold(
      (l) => l,
      (r) => throw Exception('Failed to feature product: $r'),
    );
  }

  Future<dynamic> productActivate(String id) async {
    var response = await crud.postData(ApiLinks.productActivate(id), {});
    return response.fold(
      (l) => l,
      (r) => throw Exception('Failed to activate product: $r'),
    );
}

  Future<dynamic> productDeactivate(String id) async {
    var response = await crud.postData(ApiLinks.productDeactivate(id), {});
    return response.fold(
      (l) => l,
      (r) => throw Exception('Failed to deactivate product: $r'),
    );
  }
}