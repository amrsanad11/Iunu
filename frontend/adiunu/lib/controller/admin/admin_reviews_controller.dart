import 'package:adiunu/core/class/StatusRequest.dart';
import 'package:adiunu/core/functions/handlingdata.dart';
import 'package:adiunu/data/datasource/remote/review/review_data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminReviewsController extends GetxController {
  ReviewData reviewData = ReviewData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;
  List reviews = [];
  int currentPage = 1;
  bool hasMore = true;

  late ScrollController scrollController;

  StatusRequest actionStatus = StatusRequest.none;
  String? actionReviewId;

  @override
  void onInit() {
    super.onInit();
    scrollController = ScrollController();
    scrollController.addListener(_scrollListener);
    loadReviews();
  }

  void _scrollListener() {
    if (scrollController.position.pixels ==
        scrollController.position.maxScrollExtent) {
      if (hasMore && statusRequest != StatusRequest.loading) {
        loadMore();
      }
    }
  }

  Future<void> loadReviews({bool refresh = false}) async {
    if (refresh) {
      currentPage = 1;
      reviews.clear();
    }

    statusRequest = StatusRequest.loading;
    update();

    var response = await reviewData.getReviews(
      page: currentPage,
      limit: 20,
    );

    statusRequest = handlingData(response);
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        List newReviews = response['data']['reviews'] ?? [];
        if (refresh) {
          reviews = newReviews;
        } else {
          reviews.addAll(newReviews);
        }
        int totalPages = response['data']['total_pages'] ?? 1;
        hasMore = currentPage < totalPages;
        if (reviews.isEmpty) {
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
    await loadReviews();
  }

  Future<void> approveReview(String reviewId) async {
    actionReviewId = reviewId;
    actionStatus = StatusRequest.loading;
    update();

    var response = await reviewData.approveReview(reviewId);
    
    actionStatus = handlingData(response);
    if (actionStatus == StatusRequest.success) {
      Get.snackbar('Success', 'Review approved successfully');
      await loadReviews(refresh: true);
    } else {
      Get.snackbar('Error', 'Failed to approve review');
    }
    update();
  }

  Future<void> rejectReview(String reviewId) async {
    actionReviewId = reviewId;
    actionStatus = StatusRequest.loading;
    update();

    var response = await reviewData.rejectReview(reviewId);
    
    actionStatus = handlingData(response);
    if (actionStatus == StatusRequest.success) {
      Get.snackbar('Success', 'Review rejected');
      await loadReviews(refresh: true);
    } else {
      Get.snackbar('Error', 'Failed to reject review');
    }
    update();
  }

  Future<void> deleteReview(String reviewId) async {
    actionReviewId = reviewId;
    actionStatus = StatusRequest.loading;
    update();

    var response = await reviewData.deleteReview(reviewId);
    
    actionStatus = handlingData(response);
    if (actionStatus == StatusRequest.success) {
      Get.snackbar('Success', 'Review deleted successfully');
      await loadReviews(refresh: true);
    } else {
      Get.snackbar('Error', 'Failed to delete review');
    }
    update();
  }

  Future<void> refresh() async {
    await loadReviews(refresh: true);
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }
}
