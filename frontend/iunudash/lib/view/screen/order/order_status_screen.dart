import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iunudash/controller/order/orders_controller.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/theme/app_colors.dart';
import 'package:iunudash/core/theme/app_text_styles.dart';

class OrderStatusScreen extends StatefulWidget {
  final Map<String, dynamic> order;

  const OrderStatusScreen({Key? key, required this.order}) : super(key: key);

  @override
  State<OrderStatusScreen> createState() => _OrderStatusScreenState();
}

class _OrderStatusScreenState extends State<OrderStatusScreen> {
  late String _selectedStatus;
  final List<String> _statusOptions = [
    'pending',
    'confirmed',
    'processing',
    'shipped',
    'delivered',
    'cancelled'
  ];

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.order['status'] ?? 'pending';
  }

  void _updateOrderStatus() {
    Get.find<OrdersController>().updateOrderStatus(
      widget.order['id'],
      _selectedStatus,
    );
    Future.delayed(const Duration(milliseconds: 500), () {
      Get.back();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Update Order Status', style: AppTextStyles.bodyMedium),
        elevation: 0,
      ),
      body: GetBuilder<OrdersController>(
        builder: (controller) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Order #${widget.order['id']}',
                style: AppTextStyles.bodyLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Current Status: ${widget.order['status']}',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Select New Status',
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.primary),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButton<String>(
                  value: _selectedStatus,
                  isExpanded: true,
                  underline: const SizedBox(),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  items: _statusOptions.map((status) {
                    return DropdownMenuItem(
                      value: status,
                      child: Text(status.toUpperCase()),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedStatus = value ?? 'pending';
                    });
                  },
                ),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order Details',
                        style: AppTextStyles.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      _buildOrderDetail(
                        'Total Amount',
                        '\$${widget.order['total_amount'] ?? 0}',
                      ),
                      const SizedBox(height: 8),
                      _buildOrderDetail(
                        'Items',
                        '${widget.order['items_count'] ?? 0}',
                      ),
                      const SizedBox(height: 8),
                      _buildOrderDetail(
                        'Customer',
                        '${widget.order['customer_name'] ?? 'Unknown'}',
                      ),
                      const SizedBox(height: 8),
                      _buildOrderDetail(
                        'Date',
                        '${widget.order['created_at'] ?? 'N/A'}',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: controller.statusRequest == StatusRequest.loading
                    ? ElevatedButton(
                        onPressed: null,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          backgroundColor: AppColors.primary,
                        ),
                        child: const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        ),
                      )
                    : ElevatedButton(
                        onPressed: _updateOrderStatus,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          backgroundColor: AppColors.primary,
                        ),
                        child: Text(
                          'Update Status',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Get.find<OrdersController>().confirmOrder(
                      widget.order['id'],
                    );
                    Future.delayed(const Duration(milliseconds: 500), () {
                      Get.back();
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: Colors.green,
                  ),
                  child: Text(
                    'Confirm Order',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Get.find<OrdersController>().shipOrder(
                      widget.order['id'],
                    );
                    Future.delayed(const Duration(milliseconds: 500), () {
                      Get.back();
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: Colors.blue,
                  ),
                  child: Text(
                    'Ship Order',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Get.find<OrdersController>().cancelOrder(
                      widget.order['id'],
                    );
                    Future.delayed(const Duration(milliseconds: 500), () {
                      Get.back();
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: Colors.red,
                  ),
                  child: Text(
                    'Cancel Order',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderDetail(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodySmall,
        ),
        Text(
          value,
          style: AppTextStyles.bodyMedium,
        ),
      ],
    );
  }
}
