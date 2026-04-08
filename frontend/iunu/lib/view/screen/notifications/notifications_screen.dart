import 'package:iunu/controller/notifications/notifications_controller.dart';
import 'package:iunu/core/class/handlingdataview.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:iunu/view/widget/common/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.background
          : AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          'Notifications',
          style: AppTextStyles.h3.copyWith(color: Colors.white),
        ),
        actions: [
          GetBuilder<NotificationsController>(
            builder: (controller) => controller.notifications.isNotEmpty
                ? TextButton(
                    onPressed: controller.markAllAsRead,
                    child: Text(
                      'Mark all read',
                      style: TextStyle(color: Colors.white),
                    ),
                  )
                : const SizedBox(),
          ),
        ],
      ),
      body: GetBuilder<NotificationsController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: controller.notifications.isEmpty
              ? EmptyState(
                  title: 'No notifications',
                  message: 'You\'re all caught up!',
                  icon: Icons.notifications_none,
                )
              : 
              // RefreshIndicator(
              //     onRefresh: controller.refresh,
              //     child:
                   ListView.builder(
                    controller: controller.scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount:
                        controller.notifications.length +
                        (controller.hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == controller.notifications.length) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      final notification = controller.notifications[index];
                      return _buildNotificationCard(notification, controller);
                    },
                  ),
                ),
        ),
      // ),
    );
  }

  Widget _buildNotificationCard(
    Map<String, dynamic> notification,
    NotificationsController controller,
  ) {
    bool isRead = notification['is_read'] ?? false;
    String title = notification['title'] ?? '';
    String message = notification['message'] ?? '';
    String time = notification['created_at'] ?? '';
    String type = notification['type'] ?? 'info';

    return InkWell(
      onTap: () {
        if (!isRead) {
          controller.markAsRead(notification['id']);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isRead
              ? AppColors.surface
              : AppColors.primary.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isRead
                ? AppColors.border
                : AppColors.primary.withOpacity(0.3),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _getTypeColor(type).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _getTypeIcon(type),
                color: _getTypeColor(type),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AppTextStyles.bodyLarge.copyWith(
                            fontWeight: isRead
                                ? FontWeight.normal
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                      if (!isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    time,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'order':
        return Icons.shopping_bag;
      case 'delivery':
        return Icons.local_shipping;
      case 'payment':
        return Icons.payment;
      case 'promotion':
        return Icons.local_offer;
      default:
        return Icons.notifications;
    }
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'order':
        return Colors.blue;
      case 'delivery':
        return Colors.green;
      case 'payment':
        return Colors.orange;
      case 'promotion':
        return Colors.purple;
      default:
        return AppColors.primary;
    }
  }
}
