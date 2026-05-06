import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'package:http/http.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:iunudash/routes/apilinks.dart';
import 'package:iunudash/core/class/crud.dart';

class ProductsData {
  Crud crud;
  ProductsData(this.crud);

  Future<dynamic> getProducts() async {
    var response = await crud.getData(ApiLinks.products);
    return response.fold(
      (l) => throw Exception('Failed to load products: $l'),
      (r) => r,
    );
  }

  Future<dynamic> getProductsWithParameters(
    String? status_filter,
    String? category_id,
    String? brand,
    int? page,
    int? limit,
  ) async {
    var response = await crud.getDataparam(
      ApiLinks.products,
      params: {
        'status_filter': status_filter,
        'category_id': category_id,
        'page': page,
        'limit': limit,
        "brand": brand,
      },
    );
    return response.fold(
      (l) => throw Exception('Failed to load products: $l'),
      (r) => r,
    );
  }

  Future<dynamic> getProductsBulk() async {
    var response = await crud.getData(ApiLinks.productbulk);
    return response.fold(
      (l) => throw Exception('Failed to load product bulk: $l'),
      (r) => r,
    );
  }

  Future<dynamic> getProductDetails(String id) async {
    var response = await crud.getData(ApiLinks.productDetails(id));
    return response.fold(
      (l) => throw Exception('Failed to load product: $l'),
      (r) => r,
    );
  }

Future<dynamic> createProduct(
  String? name,
  String? description,
  double? price,
  int? quantity,
  String? categoryId,
  String? brand,
  String? shortDescription,
  double? compareAtPrice,
  String? tags,
  List<XFile?> images,
  String? barcode,
  String? sku,
) async {
  // convert XFile → File
  List<File> imageFiles =
      images.whereType<XFile>().map((e) => File(e.path)).toList();

  var response = await crud.postMultipart(
    ApiLinks.productcreate,
    {
      "name": name ?? '',
      "description": description ?? '',
      "price": price.toString(),
      "quantity": quantity.toString(),
      "category_id": categoryId ?? '',
      "brand": brand ?? '',
      "short_description": shortDescription ?? '',
      "compare_at_price": compareAtPrice?.toString() ?? '',
      "tags": tags ?? '',
      "barcode": barcode ?? '',
      "sku": sku ?? '',
      "is_featured": "false",
    },
    {
      "images": imageFiles.first, // 👈 صح 100%
    },
  );

  return response.fold(
    (l) => throw Exception('Failed to create product: $l'),
    (r) => r,
  );
}

  Future<dynamic> updateProduct(
    String id,
    String? name,
    String? description,
    double? price,
    int? quantity,
    String? categoryId,
    String? brand,
    String? shortDescription,
    double? compareAtPrice,
    String? tags,
    List<XFile?> images,
    String? barcode,
    String? sku,
  ) async {
    var response = await crud.putData(ApiLinks.productupdate(id), {
      "name": name ?? '',
      "description": description ?? '',
      "price": price.toString(),
      "quantity": quantity.toString(),
      "category_id": categoryId ?? '',
      "brand": brand ?? '',
      "short_description": shortDescription ?? '',
      "compare_at_price": compareAtPrice?.toString() ?? '',
      "tags": tags ?? '',
      "barcode": barcode ?? '',
      "sku": sku ?? '',
    });
    return response.fold(
      (l) => throw Exception('Failed to update product: $l'),
      (r) => r,
    );
  }

  Future<dynamic> deleteProduct(String id) async {
    var response = await crud.deleteData(ApiLinks.productDelete(id));
    return response.fold(
      (l) => throw Exception('Failed to delete product: $l'),
      (r) => r,
    );
  }

  Future<dynamic> getProductStats() async {
    var response = await crud.getData(ApiLinks.productstats);
    return response.fold(
      (l) => throw Exception('Failed to load product stats: $l'),
      (r) => r,
    );
  }

  Future<dynamic> getProductsListAll() async {
    var response = await crud.getData(ApiLinks.productslistall);
    return response.fold(
      (l) => throw Exception('Failed to load products list: $l'),
      (r) => r,
    );
  }

  Future<dynamic> getProductBulk() async {
    var response = await crud.getData(ApiLinks.productbulk);
    return response.fold(
      (l) => throw Exception('Failed to load product bulk: $l'),
      (r) => r,
    );
  }

  Future<dynamic> productApprove(String id) async {
    var response = await crud.postData(ApiLinks.productApprove(id), {});
    return response.fold(
      (l) => throw Exception('Failed to approve product: $l'),
      (r) => r,
    );
  }

  Future<dynamic> productReject(String id) async {
    var response = await crud.postData(ApiLinks.productReject(id), {});
    return response.fold(
      (l) => throw Exception('Failed to reject product: $l'),
      (r) => r,
    );
  }

  Future<dynamic> productFeature(String id) async {
    var response = await crud.postData(ApiLinks.productFeature(id), {});
    return response.fold(
      (l) => throw Exception('Failed to feature product: $l'),
      (r) => r,
    );
  }

  Future<dynamic> productActivate(String id) async {
    var response = await crud.postData(ApiLinks.productActivate(id), {});
    return response.fold(
      (l) => throw Exception('Failed to activate product: $l'),
      (r) => r,
    );
  }

  Future<dynamic> productDeactivate(String id) async {
    var response = await crud.postData(ApiLinks.productDeactivate(id), {});
    return response.fold(
      (l) => throw Exception('Failed to deactivate product: $l'),
      (r) => r,
    );
  }
}
