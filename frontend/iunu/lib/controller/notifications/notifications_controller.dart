import 'package:iunu/core/class/StatusRequest.dart';
import 'package:iunu/core/functions/handlingdata.dart';
import 'package:iunu/data/datasource/remote/notifications/notifications_data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotificationsController extends GetxController {
  NotificationsData notificationsData = NotificationsData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;

  List notifications = [];
  int currentPage = 1;
  bool hasMore = true;

  late ScrollController scrollController;

  @override
  void onInit() {
    super.onInit();
    scrollController = ScrollController();
    scrollController.addListener(_scrollListener);
    loadNotifications();
  }

  void _scrollListener() {
    if (scrollController.position.pixels ==
        scrollController.position.maxScrollExtent) {
      if (hasMore && statusRequest != StatusRequest.loading) {
        loadMore();
      }
    }
  }

  Future<void> loadNotifications({bool refresh = false}) async {
    if (refresh) {
      currentPage = 1;
      notifications.clear();
    }

    statusRequest = StatusRequest.loading;
    update();

    var response = await notificationsData.getNotifications();
    statusRequest = handlingData(response);

    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        List newNotifications = response['data']['notifications'] ?? [];

        if (refresh) {
          notifications = newNotifications;
        } else {
          notifications.addAll(newNotifications);
        }

        int totalPages = response['data']['total_pages'] ?? 1;
        hasMore = currentPage < totalPages;

        if (notifications.isEmpty) {
          statusRequest = StatusRequest.empty;
        }
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  Future<void> loadMore() async {
    if (hasMore) {
      currentPage++;
      await loadNotifications();
    }
  }

  Future<void> markAsRead(String notificationId) async {
    var response = await notificationsData.markAsRead(notificationId);
    var status = handlingData(response);

    if (status == StatusRequest.success) {
      if (response['status'] == 'success') {
        // Update local notification
        var index = notifications.indexWhere((n) => n['id'] == notificationId);
        if (index != -1) {
          notifications[index]['is_read'] = true;
          update();
        }
      }
    }
  }

  Future<void> markAllAsRead() async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await notificationsData.markAllAsRead();
    var status = handlingData(response);

    if (status == StatusRequest.success) {
      if (response['status'] == 'success') {
        // Mark all as read locally
        for (var notification in notifications) {
          notification['is_read'] = true;
        }
        Get.snackbar('Success', 'All notifications marked as read');
      }
    }

    statusRequest = StatusRequest.success;
    update();
  }

  // Future<void> refresh() async {
  //   await loadNotifications(refresh: true);
  // }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }
}
