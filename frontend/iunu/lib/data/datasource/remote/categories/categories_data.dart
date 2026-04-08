import 'package:iunu/apilinks.dart';
import 'package:iunu/core/class/crud.dart';

class CategoriesData {
  Crud crud;
  CategoriesData(this.crud);

  // Get all categories
  Future<dynamic> getCategories() async {
    var response = await crud.getData(AppLink.categories);
    return response.fold((l) => l, (r) => r);
  }

  // Get category details
  Future<dynamic> getCategoryDetails(String categoryId) async {
    var response = await crud.getData(AppLink.categoryDetails(categoryId));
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
}
