import 'package:get/get.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/functions/handlingdata.dart';
import 'package:iunudash/data/datasource/remote/categories/categories_data.dart';

class CategoriesController extends GetxController {
  CategoriesData categoriesData = CategoriesData(Get.find());
  StatusRequest statusRequest = StatusRequest.none;
  List categories = [];
  dynamic categoryDetails;

  @override
  void onInit() {
    getCategories();
    super.onInit();
  }

  getCategories() async {
    statusRequest = StatusRequest.loading;
    var response = await categoriesData.getCategories();
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        categories = response['categories'] ?? [];
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  getCategoryDetails(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await categoriesData.getCategoryDetails(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        categoryDetails = response['category'] ?? response;
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }


// Future<dynamic> createCategory(
//   List<XFile> images,
//   String name,
//   String description,
// ) async {

//   var request = http.MultipartRequest(
//     'POST',
//     Uri.parse(ApiLinks.createCategory),
//   );

//   request.fields['name'] = name;
//   request.fields['description'] = description;

//   for (var image in images) {
//     request.files.add(
//       await http.MultipartFile.fromPath(
//         'images',
//         image.path,
//       ),
//     );
//   }

//   var response = await request.send();

//   if (response.statusCode == 200 || response.statusCode == 201) {
//     return await response.stream.bytesToString();
//   } else {
//     throw Exception(
//       'Failed to create category: ${response.statusCode}',
//     );
//   }
// }

  createCategory(Map<String, dynamic> categoryData) async {
    statusRequest = StatusRequest.loading;
    var response = await categoriesData.createCategory(
      categoryData['images'],
      categoryData['name'],
      categoryData['description'],
    );
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Category created successfully');
        getCategories();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  updateCategory(String id, Map<String, dynamic> categoryData) async {
    statusRequest = StatusRequest.loading;
    var response = await categoriesData.updateCategory(
      id,
      categoryData['name'],
      categoryData['description'],
      categoryData['images'],
    );
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Category updated successfully');
        getCategories();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  deleteCategory(String id) async {
    statusRequest = StatusRequest.loading;
    var response = await categoriesData.deleteCategory(id);
    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        Get.snackbar('Success', 'Category deleted successfully');
        getCategories();
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }
}
