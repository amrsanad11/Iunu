import 'package:adiunu/core/class/StatusRequest.dart';
import 'package:adiunu/core/functions/handlingdata.dart';
import 'package:adiunu/data/datasource/remote/banner/banner_data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminBannersController extends GetxController {
  BannerData bannerData = BannerData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;
  List banners = [];
  int currentPage = 1;
  bool hasMore = true;

  late ScrollController scrollController;

  // Form controllers
  late TextEditingController titleController;
  late TextEditingController descriptionController;
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  StatusRequest actionStatus = StatusRequest.none;
  String? actionBannerId;

  @override
  void onInit() {
    super.onInit();
    scrollController = ScrollController();
    scrollController.addListener(_scrollListener);
    titleController = TextEditingController();
    descriptionController = TextEditingController();
    loadBanners();
  }

  void _scrollListener() {
    if (scrollController.position.pixels ==
        scrollController.position.maxScrollExtent) {
      if (hasMore && statusRequest != StatusRequest.loading) {
        loadMore();
      }
    }
  }

  Future<void> loadBanners({bool refresh = false}) async {
    if (refresh) {
      currentPage = 1;
      banners.clear();
    }

    statusRequest = StatusRequest.loading;
    update();

    var response = await bannerData.getBanners();

    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        List newBanners = response['data']['banners'] ?? [];
        if (refresh) {
          banners = newBanners;
        } else {
          banners.addAll(newBanners);
        }
        if (banners.isEmpty) {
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
    await loadBanners();
  }

  Future<void> createBanner(Map<String, dynamic> data) async {
    if (!formKey.currentState!.validate()) return;

    actionStatus = StatusRequest.loading;
    update();

    var response = await bannerData.createBanner(data);
    
    actionStatus = handlingData(response);
    if (actionStatus == StatusRequest.success) {
      Get.back();
      Get.snackbar('Success', 'Banner created successfully');
      await loadBanners(refresh: true);
      clearForm();
    } else {
      Get.snackbar('Error', 'Failed to create banner');
    }
    update();
  }

  Future<void> updateBanner(String bannerId, Map<String, dynamic> data) async {
    if (!formKey.currentState!.validate()) return;

    actionBannerId = bannerId;
    actionStatus = StatusRequest.loading;
    update();

    var response = await bannerData.updateBanner(bannerId, data);
    
    actionStatus = handlingData(response);
    if (actionStatus == StatusRequest.success) {
      Get.back();
      Get.snackbar('Success', 'Banner updated successfully');
      await loadBanners(refresh: true);
      clearForm();
    } else {
      Get.snackbar('Error', 'Failed to update banner');
    }
    update();
  }

  Future<void> activateBanner(String bannerId) async {
    actionBannerId = bannerId;
    actionStatus = StatusRequest.loading;
    update();

    var response = await bannerData.activateBanner(bannerId);
    
    actionStatus = handlingData(response);
    if (actionStatus == StatusRequest.success) {
      Get.snackbar('Success', 'Banner activated');
      await loadBanners(refresh: true);
    } else {
      Get.snackbar('Error', 'Failed to activate banner');
    }
    update();
  }

  Future<void> deactivateBanner(String bannerId) async {
    actionBannerId = bannerId;
    actionStatus = StatusRequest.loading;
    update();

    var response = await bannerData.deactivateBanner(bannerId);
    
    actionStatus = handlingData(response);
    if (actionStatus == StatusRequest.success) {
      Get.snackbar('Success', 'Banner deactivated');
      await loadBanners(refresh: true);
    } else {
      Get.snackbar('Error', 'Failed to deactivate banner');
    }
    update();
  }

  Future<void> deleteBanner(String bannerId) async {
    actionBannerId = bannerId;
    actionStatus = StatusRequest.loading;
    update();

    var response = await bannerData.deleteBanner(bannerId);
    
    actionStatus = handlingData(response);
    if (actionStatus == StatusRequest.success) {
      Get.snackbar('Success', 'Banner deleted successfully');
      await loadBanners(refresh: true);
    } else {
      Get.snackbar('Error', 'Failed to delete banner');
    }
    update();
  }

  void clearForm() {
    titleController.clear();
    descriptionController.clear();
  }

  void goToCreateBanner() {
    clearForm();
    Get.toNamed('/admin/create-banner');
  }

  void goToEditBanner(String bannerId, String title, String description) {
    titleController.text = title;
    descriptionController.text = description;
    Get.toNamed('/admin/edit-banner', arguments: {'bannerId': bannerId});
  }

  Future<void> refresh() async {
    await loadBanners(refresh: true);
  }

  @override
  void onClose() {
    scrollController.dispose();
    titleController.dispose();
    descriptionController.dispose();
    super.onClose();
  }
}
