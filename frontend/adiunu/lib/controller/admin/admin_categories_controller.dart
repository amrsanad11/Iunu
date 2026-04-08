import 'package:adiunu/core/class/StatusRequest.dart';
import 'package:adiunu/core/functions/handlingdata.dart';
import 'package:adiunu/data/datasource/remote/categories/categories_data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminCategoriesController extends GetxController {
  CategoriesData categoriesData = CategoriesData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;
  List categories = [];
  int currentPage = 1;
  bool hasMore = true;

  late ScrollController scrollController;

  // Form controllers
  late TextEditingController nameController;
  late TextEditingController descriptionController;
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  StatusRequest actionStatus = StatusRequest.none;
  String? actionCategoryId;

  @override
  void onInit() {
    super.onInit();
    scrollController = ScrollController();
    scrollController.addListener(_scrollListener);
    nameController = TextEditingController();
    descriptionController = TextEditingController();
    loadCategories();
  }

  void _scrollListener() {
    if (scrollController.position.pixels ==
        scrollController.position.maxScrollExtent) {
      if (hasMore && statusRequest != StatusRequest.loading) {
        loadMore();
      }
    }
  }

  Future<void> loadCategories({bool refresh = false}) async {
    if (refresh) {
      currentPage = 1;
      categories.clear();
    }

    statusRequest = StatusRequest.loading;
    update();

    var response = await categoriesData.getCategories();

    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        List newCategories = response['data']['categories'] ?? [];
        if (refresh) {
          categories = newCategories;
        } else {
          categories.addAll(newCategories);
        }
        if (categories.isEmpty) {
          statusRequest = StatusRequest.empty;
        }
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  Future<void> loadMore() async {
    if (!hasMore) return;
    currentPage++;
    await loadCategories();
  }

  Future<void> createCategory() async {
    if (!formKey.currentState!.validate()) return;

    actionStatus = StatusRequest.loading;
    update();

    Map<String, dynamic> data = {
      'name': nameController.text,
      'description': descriptionController.text,
    };

    var response = await categoriesData.createCategory(data);
    
    actionStatus = handlingData(response);
    if (actionStatus == StatusRequest.success) {
      Get.back();
      Get.snackbar('Success', 'Category created successfully');
      await loadCategories(refresh: true);
      clearForm();
    } else {
      Get.snackbar('Error', 'Failed to create category');
    }
    update();
  }

  Future<void> updateCategory(String categoryId) async {
    if (!formKey.currentState!.validate()) return;

    actionCategoryId = categoryId;
    actionStatus = StatusRequest.loading;
    update();

    Map<String, dynamic> data = {
      'name': nameController.text,
      'description': descriptionController.text,
    };

    var response = await categoriesData.updateCategory(categoryId, data);
    
    actionStatus = handlingData(response);
    if (actionStatus == StatusRequest.success) {
      Get.back();
      Get.snackbar('Success', 'Category updated successfully');
      await loadCategories(refresh: true);
      clearForm();
    } else {
      Get.snackbar('Error', 'Failed to update category');
    }
    update();
  }

  Future<void> deleteCategory(String categoryId) async {
    actionCategoryId = categoryId;
    actionStatus = StatusRequest.loading;
    update();

    var response = await categoriesData.deleteCategory(categoryId);
    
    actionStatus = handlingData(response);
    if (actionStatus == StatusRequest.success) {
      Get.snackbar('Success', 'Category deleted successfully');
      await loadCategories(refresh: true);
    } else {
      Get.snackbar('Error', 'Failed to delete category');
    }
    update();
  }

  void clearForm() {
    nameController.clear();
    descriptionController.clear();
  }

  void goToCreateCategory() {
    clearForm();
    Get.toNamed('/admin/create-category');
  }

  void goToEditCategory(String categoryId, String categoryName, String description) {
    nameController.text = categoryName;
    descriptionController.text = description;
    Get.toNamed('/admin/edit-category', arguments: {'categoryId': categoryId});
  }

  Future<void> refresh() async {
    await loadCategories(refresh: true);
  }

  @override
  void onClose() {
    scrollController.dispose();
    nameController.dispose();
    descriptionController.dispose();
    super.onClose();
  }
}
