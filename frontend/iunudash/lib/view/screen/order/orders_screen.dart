import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iunudash/controller/order/orders_controller.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/class/handlingdataview.dart';
import 'package:iunudash/core/theme/app_colors.dart';
import 'package:iunudash/core/theme/app_text_styles.dart';
import 'package:iunudash/view/screen/order/order_status_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Orders', style: AppTextStyles.bodyMedium),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Get.find<OrdersController>().getOrders();
            },
          ),
        ],
      ),
      body: GetBuilder<OrdersController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: controller.orders.isEmpty
              ? Center(
                  child: Text(
                    'No orders found',
                    style: AppTextStyles.bodyLarge,
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => controller.getOrders(),
                  child: ListView.builder(
                    itemCount: controller.orders.length,
                    itemBuilder: (context, index) {
                      var order = controller.orders[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primary,
                            child: const Icon(Icons.shopping_cart,
                                color: Colors.white),
                          ),
                          title: Text(
                            'Order #${order['id'] ?? ''}',
                            style: TextStyle(color: AppColors.background),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Status: ${order['status'] ?? 'pending'}',
                                style: AppTextStyles.bodySmall,
                              ),
                              Text(
                                'Total: \$${order['total_amount'] ?? 0}',
                                style: AppTextStyles.bodySmall,
                              ),
                            ],
                          ),
                          trailing: PopupMenuButton(
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                child: const Text('View Details'),
                                onTap: () {
                                  Get.to(() => OrderStatusScreen(order: order));
                                },
                              ),
                              PopupMenuItem(
                                child: const Text('Confirm'),
                                onTap: () =>
                                    controller.confirmOrder(order['id']),
                              ),
                              PopupMenuItem(
                                child: const Text('Ship'),
                                onTap: () =>
                                    controller.shipOrder(order['id']),
                              ),
                              PopupMenuItem(
                                child: const Text('Cancel'),
                                onTap: () =>
                                    controller.cancelOrder(order['id']),
                              ),
                            ],
                          ),
                          onTap: () {
                            Get.to(() => OrderStatusScreen(order: order));
                          },
                        ),
                      );
                    },
                  ),
                ),
        ),
      ),
    );
  }
}
