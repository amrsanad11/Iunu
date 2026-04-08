import 'package:iunu/controller/orders/order_details_controller.dart';
import 'package:iunu/core/class/handlingdataview.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:iunu/view/widget/common/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          'Order Details',
          style: AppTextStyles.h3.copyWith(color: Colors.white),
        ),
      ),
      body: GetBuilder<OrderDetailsController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: controller.order == null
              ? const SizedBox()
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Order Info
                      _buildOrderInfo(controller.order!),
                      const SizedBox(height: 24),

                      // Order Items
                      Text('Order Items', style: AppTextStyles.h3),
                      const SizedBox(height: 12),
                      ...((controller.order!['items'] as List?) ?? []).map(
                        (item) => _buildOrderItem(item),
                      ),
                      const SizedBox(height: 24),

                      // Delivery Address
                      Text('Delivery Address', style: AppTextStyles.h3),
                      const SizedBox(height: 12),
                      _buildAddressCard(controller.order!['address']),
                      const SizedBox(height: 24),

                      // Order Summary
                      _buildOrderSummary(controller.order!),
                      const SizedBox(height: 24),

                      // Action Buttons
                      if (controller.order!['status'] == 'pending' ||
                          controller.order!['status'] == 'confirmed')
                        CustomButton(
                          text: 'Cancel Order',
                          onPressed: controller.cancelOrder,
                          isOutlined: true,
                        ),
                      if (controller.order!['status'] == 'shipped')
                        CustomButton(
                          text: 'Track Order',
                          onPressed: controller.goToTrackOrder,
                        ),
                      if (controller.order!['status'] == 'delivered')
                        CustomButton(
                          text: 'Confirm Delivery',
                          onPressed: controller.confirmDelivery,
                        ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildOrderInfo(Map<String, dynamic> order) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Order ID', style: AppTextStyles.bodyMedium),
              Text(
                '#${order['id'].toString().substring(0, 8)}',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Status', style: AppTextStyles.bodyMedium),
              Text(
                order['status'].toString().toUpperCase(),
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Order Date', style: AppTextStyles.bodyMedium),
              Text(order['created_at'] ?? '', style: AppTextStyles.bodyMedium),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
              image: item['image_url'] != null
                  ? DecorationImage(
                      image: NetworkImage(item['image_url']),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['product_name'] ?? '',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Qty: ${item['quantity']}',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          Text('\$${item['price']}', style: AppTextStyles.priceSmall),
        ],
      ),
    );
  }

  Widget _buildAddressCard(Map<String, dynamic>? address) {
    if (address == null) return const SizedBox();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            address['name'] ?? '',
            style: AppTextStyles.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${address['street']}, ${address['city']}',
            style: AppTextStyles.bodyMedium,
          ),
          Text(
            '${address['state']} ${address['zip_code']}',
            style: AppTextStyles.bodyMedium,
          ),
          const SizedBox(height: 4),
          Text(address['phone'] ?? '', style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(Map<String, dynamic> order) {
    double subtotal =
        double.tryParse(order['subtotal']?.toString() ?? '0') ?? 0;
    double tax = double.tryParse(order['tax']?.toString() ?? '0') ?? 0;
    double shipping =
        double.tryParse(order['shipping']?.toString() ?? '0') ?? 0;
    double total = double.tryParse(order['total']?.toString() ?? '0') ?? 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _buildSummaryRow('Subtotal', subtotal),
          const SizedBox(height: 8),
          _buildSummaryRow('Tax', tax),
          const SizedBox(height: 8),
          _buildSummaryRow('Shipping', shipping),
          const Divider(height: 24),
          _buildSummaryRow('Total', total, isTotal: true),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)
              : AppTextStyles.bodyMedium,
        ),
        Text(
          '\$${amount.toStringAsFixed(2)}',
          style: isTotal
              ? AppTextStyles.price
              : AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
