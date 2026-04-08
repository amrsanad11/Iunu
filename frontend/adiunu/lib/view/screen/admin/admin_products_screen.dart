import 'package:adiunu/controller/admin/admin_products_controller.dart';
import 'package:adiunu/core/class/handlingdataview.dart';
import 'package:adiunu/core/theme/app_colors.dart';
import 'package:adiunu/core/theme/app_text_styles.dart';
import 'package:adiunu/view/widget/common/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminProductsScreen extends StatelessWidget {
  const AdminProductsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AdminProductsController>(
      builder: (controller) => Scaffold(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? AppColors.background
            : AppColors.backgroundLight,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          title: Text(
            'Manage Products',
            style: AppTextStyles.h3.copyWith(color: Colors.white),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: controller.goToCreateProduct,
            ),
          ],
        ),
        body: Column(
          children: [
            // Filter Bar
            Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: controller.statuses.map((status) {
                    final isSelected =
                        controller.selectedStatus == status;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(
                          status.toUpperCase(),
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                // : AppColors.getTextColor(context),
                                : AppColors.getTextSecondaryColor(context),
                          ),
                        ),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            controller.onStatusFilterChanged(status);
                          }
                        },
                        backgroundColor: Colors.transparent,
                        selectedColor: AppColors.primary,
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.getTextSecondaryColor(context),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            // Products List
            Expanded(
              child:
              //  HandlingDataView(
              //   statusRequest: controller.statusRequest,
              //   widget: controller.products.isEmpty
              //       ? EmptyState(
              //           title: 'No products found',
              //           message: 'No products in this status',
              //           icon: Icons.inventory_2_outlined,
              //         )
              //       :
                     ListView.builder(
                        controller: controller.scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: controller.products.length +
                            (controller.hasMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == controller.products.length) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          final product = controller.products[index];
                          return _buildProductCard(
                            context,
                            controller,
                            product,
                          );
                        },
                      ),
              ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(
    BuildContext context,
    AdminProductsController controller,
    Map<String, dynamic> product,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status = product['status'] ?? 'pending';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surface : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          product['name'] ?? 'Unknown Product',
                          style: AppTextStyles.h4,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      _buildStatusBadge(context, status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Category: ${product['category'] ?? 'N/A'}',
                    style: AppTextStyles.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Price: \$${product['price'] ?? 0}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Stock: ${product['stock'] ?? 0}',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ),
            Divider(height: 0),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton.icon(
                    onPressed: () =>
                        controller.goToProductDetails(product['id'].toString()),
                    icon: const Icon(Icons.visibility, size: 18),
                    label: const Text('View'),
                  ),
                  if (status == 'pending')
                    TextButton.icon(
                      onPressed: () =>
                          controller.approveProduct(product['id'].toString()),
                      icon: const Icon(Icons.check_circle, size: 18),
                      label: const Text('Approve'),
                    ),
                  if (status == 'pending')
                    TextButton.icon(
                      onPressed: () =>
                          controller.rejectProduct(product['id'].toString()),
                      icon: const Icon(Icons.cancel, size: 18),
                      label: const Text('Reject'),
                    ),
                  if (status == 'approved')
                    TextButton.icon(
                      onPressed: () =>
                          controller.activateProduct(product['id'].toString()),
                      icon: const Icon(Icons.publish, size: 18),
                      label: const Text('Activate'),
                    ),
                  if (status == 'active')
                    TextButton.icon(
                      onPressed: () =>
                          controller.deactivateProduct(product['id'].toString()),
                      icon: const Icon(Icons.unpublished, size: 18),
                      label: const Text('Deactivate'),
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
      case 'approved':
        color = Colors.blue;
        break;
      case 'active':
        color = Colors.green;
        break;
      case 'inactive':
        color = Colors.grey;
        break;
      case 'rejected':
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
