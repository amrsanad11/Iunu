import 'package:image_picker/image_picker.dart';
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

  Future<dynamic> createCategory(
    List<XFile?> images,
    String name,
    String description,
  ) async {
    var response = await crud.postData(ApiLinks.createCategory, {
      "name": name,
      "description": description,
      "images": images,
    });
    return response.fold(
      (l) => throw Exception('Failed to create category: $l'),
      (r) => r,
    );
  }

  Future<dynamic> updateCategory(
    String id,
    String name,
    String description,
    List<XFile?> images,
  ) async {
    var response = await crud.putData(ApiLinks.updateCategory(id), {
      "name": name,
      "description": description,
      "images": images,
    });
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
