import 'package:adiunu/apilinks.dart';
import 'package:adiunu/core/class/crud.dart';

class CategoriesData {
  Crud crud;
  CategoriesData(this.crud);

  // Get all categories
  Future<dynamic> getCategories() async {
    var response = await crud.getData(AppLink.adminCategoryList);
    return response.fold((l) => l, (r) => r);
  }

  // Get category details
  Future<dynamic> getCategoryDetails(String categoryId) async {
    var response = await crud.getData(AppLink.adminCategoryDetails(categoryId));
    return response.fold((l) => l, (r) => r);
  }

  // Get products in category
  Future<dynamic> getCategoryProducts(
    String categoryId, {
    int page = 1,
    int limit = 20,
  }) async {
    var response = await crud.getData(
      '${AppLink.categoryProducts(categoryId)}?page=$page&limit=$limit',
    );
    return response.fold((l) => l, (r) => r);
  }

  // Create category
  Future<dynamic> createCategory(Map<String, dynamic> categoryData) async {
    var response = await crud.postData(AppLink.adminCreateCategory, categoryData);
    return response.fold((l) => l, (r) => r);

  }
  // Update category
  Future<dynamic> updateCategory(String categoryId, Map<String, dynamic> categoryData) async {
    var response = await crud.putData(AppLink.adminUpdateCategory(categoryId), categoryData);
    return response.fold((l) => l, (r) => r);
  }

  // Delete category
  Future<dynamic> deleteCategory(String categoryId) async {
    var response = await crud.deleteData(AppLink.adminDeleteCategory(categoryId));
    return response.fold((l) => l, (r) => r);
  } 


}
