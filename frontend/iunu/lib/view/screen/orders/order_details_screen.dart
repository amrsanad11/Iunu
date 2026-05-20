import 'package:iunu/apilinks.dart';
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
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.background
          : AppColors.backgroundLight,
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
                      _buildOrderInfo(context, controller.order!),
                      const SizedBox(height: 24),

                      // Order Items
                      Text('Order Items', style: AppTextStyles.h3),
                      const SizedBox(height: 12),
                      ...((controller.order!['items'] as List?) ?? []).map(
                        (item) => _buildOrderItem(context, item),
                      ),
                      const SizedBox(height: 24),

                      // Delivery Address
                      Text('Delivery Address', style: AppTextStyles.h3),
                      const SizedBox(height: 12),
                      _buildAddressCard(context, controller.order!['shipping_address']),
                      const SizedBox(height: 24),

                      // Order Summary
                      _buildOrderSummary(context, controller.order!),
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

  Widget _buildOrderInfo(BuildContext context, Map<String, dynamic> order) {
    return Container(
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
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Order ID', style: AppTextStyles.bodyMedium),
              Text(
                order['order_number'] ?? '#${order['id'].toString().substring(0, 8)}',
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
              Text(
                order['created_at']?.toString().split('.').first.replaceAll('T', ' ') ?? '', 
                style: AppTextStyles.bodyMedium
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Payment Method', style: AppTextStyles.bodyMedium),
              Text(
                (order['payment_method'] ?? 'N/A').toString().toUpperCase(),
                style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(BuildContext context, Map<String, dynamic> item) {
    print('Building order item: ${item}');
    String? imageUrl = item['images'];
    // print('Original Image URL: $imageUrl');
    String fullImageUrl =  '${AppLink.baseUrl}/$imageUrl';
    // print('Image URL: $fullImageUrl');
    // print(AppLink.baseUrl);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.surface
            : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.border
              : AppColors.borderLight,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.background
                  : AppColors.backgroundLight,
              borderRadius: BorderRadius.circular(8),
              image: imageUrl != null
                  ? DecorationImage(
                      image: NetworkImage(fullImageUrl),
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

  Widget _buildAddressCard(BuildContext context, Map<String, dynamic>? address) {
    if (address == null) return const SizedBox();

    return Container(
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
          Text(
            address['full_name'] ?? '',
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
            '${address['state']} ${address['country']}',
            style: AppTextStyles.bodyMedium,
          ),
          const SizedBox(height: 4),
          Text(address['phone'] ?? '', style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(BuildContext context, Map<String, dynamic> order) {
    double subtotal =
        double.tryParse(order['subtotal']?.toString() ?? '0') ?? 0.0;
    double tax = double.tryParse(order['tax_amount']?.toString() ?? '0') ?? 0.0;
    double shipping =
        double.tryParse(order['shipping_cost']?.toString() ?? '0') ?? 0.0;
    double total = double.tryParse(order['total_amount']?.toString() ?? '0') ?? 0.0;

    return Container(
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
