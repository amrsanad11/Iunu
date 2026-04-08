import 'package:iunu/controller/orders/orders_controller.dart';
import 'package:iunu/core/class/handlingdataview.dart';
import 'package:iunu/core/constant/routes.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:iunu/view/widget/common/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({Key? key}) : super(key: key);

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
          'My Orders',
          style: AppTextStyles.h3.copyWith(color: Colors.white),
        ),
      ),
      body: GetBuilder<OrdersController>(
        builder: (controller) => Column(
          children: [
            // Status Tabs
            Container(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.surface
                  : AppColors.surfaceLight,
              child: TabBar(
                controller: controller.tabController,
                isScrollable: true,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.getTextSecondaryColor(context),
                indicatorColor: AppColors.primary,
                onTap: controller.onTabChanged,
                tabs: controller.statuses.map((status) {
                  return Tab(text: status.toUpperCase());
                }).toList(),
              ),
            ),

            // Orders List
            Expanded(
              child: HandlingDataView(
                statusRequest: controller.statusRequest,
                widget: controller.orders.isEmpty
                    ? EmptyState(
                        title: 'No orders found',
                        message: 'You haven\'t placed any orders yet',
                        icon: Icons.shopping_bag_outlined,
                        actionText: 'Start Shopping',
                        onAction: () =>
                            Get.offAllNamed(AppRoutes.mainNavigation),
                      )
                    : 
                    // RefreshIndicator(
                    //     onRefresh: controller.refresh,
                    //     child:
                         ListView.builder(
                          controller: controller.scrollController,
                          padding: const EdgeInsets.all(16),
                          itemCount:
                              controller.orders.length +
                              (controller.hasMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == controller.orders.length) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }

                            final order = controller.orders[index];
                            return _buildOrderCard(context, order, controller);
                          },
                        ),
                      ),
              ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(
    BuildContext context,
    Map<String, dynamic> order,
    OrdersController controller,
  ) {
    String id = order['id'] ?? '';
    String displayId = order['order_number'] ?? id.substring(0, 8);
    String status = order['status'] ?? '';
    
    String dateStr = order['created_at'] ?? '';
    String date = dateStr;
    try {
      DateTime dt = DateTime.parse(dateStr);
      date = "${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
    } catch (_) {}

    double total = double.tryParse(order['total_amount']?.toString() ?? '0') ?? 0;
    int itemCount = (order['items'] as List?)?.length ?? 0;

    Color statusColor = _getStatusColor(status);

    return InkWell(
      onTap: () => controller.goToOrderDetails(id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.surface
              : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.border
                : AppColors.borderLight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  displayId,
                  style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.textPrimary
                        : AppColors.textPrimaryLight,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '$itemCount item${itemCount > 1 ? 's' : ''}',
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              date,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total: \$${total.toStringAsFixed(2)}',
                  style: AppTextStyles.priceSmall,
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppColors.statusPending;
      case 'confirmed':
        return AppColors.statusProcessing;
      case 'shipped':
        return AppColors.primary;
      case 'delivered':
        return AppColors.statusCompleted;
      case 'cancelled':
        return AppColors.statusCancelled;
      default:
        return AppColors.getTextSecondaryColor(Get.context!);
    }
  }
}
