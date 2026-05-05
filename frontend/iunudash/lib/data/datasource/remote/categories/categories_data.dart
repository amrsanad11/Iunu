
import 'package:iunudash/core/class/crud.dart';
import 'package:iunudash/routes/apilinks.dart';


class CategoriesData {
  Crud crud;
  CategoriesData(this.crud);

  Future<dynamic> getCategories() async {
    var response = await crud.getData(ApiLinks.categories);
    return response.fold(
      (l) => throw Exception('Failed to load categories: $l'),
      (r) => r,
    );
  }

  Future<dynamic> getCategoryDetails(String id) async {
    var response = await crud.getData(ApiLinks.categoryDetails(id));
    return response.fold(
      (l) => throw Exception('Failed to load category: $l'),
      (r) => r,
    );
  }

  Future<dynamic> createCategory(Map<String, dynamic> categoryData) async {
    var response = await crud.postData(ApiLinks.createCategory,  categoryData);
    return response.fold(
      (l) => throw Exception('Failed to create category: $l'),
      (r) => r,
    );
  }

  Future<dynamic> updateCategory(String id, Map<String, dynamic> categoryData) async {
    var response = await crud.putData(ApiLinks.updateCategory(id), categoryData);
    return response.fold(
      (l) => throw Exception('Failed to update category: $l'),
      (r) => r,
    );
  }

  Future<dynamic> deleteCategory(String id) async {
    var response = await crud.deleteData(ApiLinks.deleteCategory(id));
    return response.fold(
      (l) => throw Exception('Failed to delete category: $l'),
      (r) => r,
    );
  }
}