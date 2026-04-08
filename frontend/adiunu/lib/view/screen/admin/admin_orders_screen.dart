import 'package:adiunu/controller/admin/admin_orders_controller.dart';
import 'package:adiunu/core/class/handlingdataview.dart';
import 'package:adiunu/core/theme/app_colors.dart';
import 'package:adiunu/core/theme/app_text_styles.dart';
import 'package:adiunu/view/widget/common/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AdminOrdersController>(
      init: AdminOrdersController(), // Optional: ensure controller is initialized
      builder: (controller) => Scaffold(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? AppColors.background
            : AppColors.backgroundLight,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          title: Text(
            'Manage Orders',
            style: AppTextStyles.h3.copyWith(color: Colors.white),
          ),
        ),
        body: Column(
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
                // Remove onTap here → we handle it in controller listener
                tabs: controller.statuses.map((status) {
                  return Tab(text: status.toUpperCase());
                }).toList(),
              ),
            ),

            // Orders List with proper state handling
            Expanded(
              child: HandlingDataView(
                statusRequest: controller.statusRequest,
                widget: controller.orders.isEmpty
                    ? EmptyState(
                        title: 'No orders found',
                        message: 'No orders in this status',
                        icon: Icons.shopping_bag_outlined,
                      )
                    : RefreshIndicator(
                        onRefresh: controller.refresh,
                        child: ListView.builder(
                          controller: controller.scrollController,
                          padding: const EdgeInsets.all(16),
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: controller.orders.length +
                              (controller.hasMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            // Loading indicator at the bottom when loading more
                            if (index == controller.orders.length) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 20),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }

                            final order = controller.orders[index];
                            return _buildOrderCard(context, controller, order);
                          },
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(
    BuildContext context,
    AdminOrdersController controller,
    Map<String, dynamic> order,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surface : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Order #${order['id']}',
                        style: AppTextStyles.h4,
                      ),
                      _buildStatusBadge(context, order['status'] ?? ''),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Customer: ${order['customer_name'] ?? 'N/A'}',
                    style: AppTextStyles.bodyMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Total: \$${order['total_price'] ?? 0}',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Date: ${order['created_at'] ?? 'N/A'}',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton.icon(
                    onPressed: () => controller.goToOrderDetails(order['id'].toString()),
                    icon: const Icon(Icons.visibility, size: 18),
                    label: const Text('View'),
                  ),
                  if (order['status'] == 'pending')
                    TextButton.icon(
                      onPressed: () => controller.confirmOrder(order['id'].toString()),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Confirm'),
                    ),
                  if (order['status'] == 'confirmed')
                    TextButton.icon(
                      onPressed: () => controller.shipOrder(order['id'].toString()),
                      icon: const Icon(Icons.local_shipping, size: 18),
                      label: const Text('Ship'),
                    ),
                  if (order['status'] == 'shipped')
                    TextButton.icon(
                      onPressed: () => controller.confirmDelivery(order['id'].toString()),
                      icon: const Icon(Icons.done_all, size: 18),
                      label: const Text('Deliver'),
                    ),
                  if (order['status'] != 'delivered' && order['status'] != 'cancelled')
                    TextButton.icon(
                      onPressed: () => controller.cancelOrder(order['id'].toString()),
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Cancel'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'pending':
        color = Colors.orange;
        break;
      case 'confirmed':
        color = Colors.blue;
        break;
      case 'shipped':
        color = Colors.purple;
        break;
      case 'delivered':
        color = Colors.green;
        break;
      case 'cancelled':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        status.toUpperCase(),
        style: AppTextStyles.bodySmall.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// import 'package:adiunu/controller/admin/admin_orders_controller.dart';
// import 'package:adiunu/core/class/handlingdataview.dart';
// import 'package:adiunu/core/theme/app_colors.dart';
// import 'package:adiunu/core/theme/app_text_styles.dart';
// import 'package:adiunu/view/widget/common/empty_state.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class AdminOrdersScreen extends StatelessWidget {
//   const AdminOrdersScreen({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return GetBuilder<AdminOrdersController>(
//       builder: (controller) => Scaffold(
//         backgroundColor: Theme.of(context).brightness == Brightness.dark
//             ? AppColors.background
//             : AppColors.backgroundLight,
//         appBar: AppBar(
//           backgroundColor: AppColors.primary,
//           elevation: 0,
//           title: Text(
//             'Manage Orders',
//             style: AppTextStyles.h3.copyWith(color: Colors.white),
//           ),
//         ),
//         body: Column(
//           children: [
//             // Status Tabs
//             Container(
//               color: Theme.of(context).brightness == Brightness.dark
//                   ? AppColors.surface
//                   : AppColors.surfaceLight,
//               child: TabBar(
//                 controller: controller.tabController,
//                 isScrollable: true,
//                 labelColor: AppColors.primary,
//                 unselectedLabelColor: AppColors.getTextSecondaryColor(context),
//                 indicatorColor: AppColors.primary,
//                 onTap: controller.onTabChanged,
//                 tabs: controller.statuses.map((status) {
//                   return Tab(text: status.toUpperCase());
//                 }).toList(),
//               ),
//             ),
//             // Orders List
//             Expanded(
//               child: 
//               // HandlingDataView(
//               //   statusRequest: controller.statusRequest,
//               //   widget: controller.orders.isEmpty
//               //       ? EmptyState(
//               //           title: 'No orders found',
//               //           message: 'No orders in this status',
//               //           icon: Icons.shopping_bag_outlined,
//               //         )
//               //       : 
//                     ListView.builder(
//                         controller: controller.scrollController,
//                         padding: const EdgeInsets.all(16),
//                         itemCount: controller.orders.length +
//                             (controller.hasMore ? 1 : 0),
//                         itemBuilder: (context, index) {
//                           if (index == controller.orders.length) {
//                             return const Center(
//                               child: CircularProgressIndicator(),
//                             );
//                           }
//                           final order = controller.orders[index];
//                           return _buildOrderCard(context, controller, order);
//                         },
//                       ),
//               // ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildOrderCard(
//     BuildContext context,
//     AdminOrdersController controller,
//     Map<String, dynamic> order,
//   ) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       child: Container(
//         decoration: BoxDecoration(
//           color: isDark ? AppColors.surface : AppColors.surfaceLight,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: AppColors.primary.withOpacity(0.3)),
//         ),
//         child: Column(
//           children: [
//             Padding(
//               padding: const EdgeInsets.all(12),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         'Order #${order['id']}',
//                         style: AppTextStyles.h4,
//                       ),
//                       _buildStatusBadge(context, order['status']),
//                     ],
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     'Customer: ${order['customer_name'] ?? 'N/A'}',
//                     style: AppTextStyles.bodySmall,
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     'Total: \$${order['total_price'] ?? 0}',
//                     style: AppTextStyles.bodySmall.copyWith(
//                       color: AppColors.primary,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     'Date: ${order['created_at'] ?? 'N/A'}',
//                     style: AppTextStyles.bodySmall,
//                   ),
//                 ],
//               ),
//             ),
//             Divider(height: 0),
//             Padding(
//               padding: const EdgeInsets.all(8),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 children: [
//                   TextButton.icon(
//                     onPressed: () =>
//                         controller.goToOrderDetails(order['id'].toString()),
//                     icon: const Icon(Icons.visibility, size: 18),
//                     label: const Text('View'),
//                   ),
//                   if (order['status'] == 'pending')
//                     TextButton.icon(
//                       onPressed: () =>
//                           controller.confirmOrder(order['id'].toString()),
//                       icon: const Icon(Icons.check, size: 18),
//                       label: const Text('Confirm'),
//                     ),
//                   if (order['status'] == 'confirmed')
//                     TextButton.icon(
//                       onPressed: () =>
//                           controller.shipOrder(order['id'].toString()),
//                       icon: const Icon(Icons.local_shipping, size: 18),
//                       label: const Text('Ship'),
//                     ),
//                   if (order['status'] == 'shipped')
//                     TextButton.icon(
//                       onPressed: () =>
//                           controller.confirmDelivery(order['id'].toString()),
//                       icon: const Icon(Icons.done_all, size: 18),
//                       label: const Text('Deliver'),
//                     ),
//                   if (order['status'] != 'delivered' &&
//                       order['status'] != 'cancelled')
//                     TextButton.icon(
//                       onPressed: () =>
//                           controller.cancelOrder(order['id'].toString()),
//                       icon: const Icon(Icons.close, size: 18),
//                       label: const Text('Cancel'),
//                     ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStatusBadge(BuildContext context, String status) {
//     Color color;
//     switch (status.toLowerCase()) {
//       case 'pending':
//         color = Colors.orange;
//         break;
//       case 'confirmed':
//         color = Colors.blue;
//         break;
//       case 'shipped':
//         color = Colors.purple;
//         break;
//       case 'delivered':
//         color = Colors.green;
//         break;
//       case 'cancelled':
//         color = Colors.red;
//         break;
//       default:
//         color = Colors.grey;
//     }
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: color),
//       ),
//       child: Text(
//         status.toUpperCase(),
//         style: AppTextStyles.bodySmall.copyWith(
//           color: color,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//     );
//   }
// }
