import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iunudash/controller/payout/payout_controller.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/class/handlingdataview.dart';
import 'package:iunudash/core/theme/app_colors.dart';
import 'package:iunudash/core/theme/app_text_styles.dart';

class PayoutScreen extends StatelessWidget {
  const PayoutScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Payouts', style: AppTextStyles.bodyMedium),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // Navigate to request payout screen
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Get.find<PayoutController>().getPayoutBalance();
            },
          ),
        ],
      ),
      body: GetBuilder<PayoutController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Balance Card
                Card(
                  elevation: 3,
                  color: AppColors.primary,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Available Balance',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '\$${controller.payoutBalance?['amount'] ?? 0}',
                          style: AppTextStyles.headlineLarge.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                            ),
                            onPressed: () {
                              // Show request payout dialog
                            },
                            child: Text(
                              'Request Payout',
                              style: AppTextStyles.bodyLarge.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Stats
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: 'Total Payouts',
                        value:
                            '\$${controller.payoutStats?['totalPayouts'] ?? 0}',
                        icon: Icons.account_balance_wallet,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _StatCard(
                        title: 'Pending',
                        value:
                            '\$${controller.payoutStats?['pendingAmount'] ?? 0}',
                        icon: Icons.schedule,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // History
                Text(
                  'Payout History',
                  style: AppTextStyles.headlineSmall,
                ),
                const SizedBox(height: 12),
                controller.payoutHistory.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Text(
                            'No payout history',
                            style: AppTextStyles.bodyMedium,
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: controller.payoutHistory.length,
                        itemBuilder: (context, index) {
                          var payout = controller.payoutHistory[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: Icon(
                                Icons.account_balance,
                                color: _getStatusColor(payout['status']),
                              ),
                              title: Text(
                                payout['date'] ?? 'N/A',
                                style: AppTextStyles.bodyLarge,
                              ),
                              subtitle: Text(
                                payout['status'] ?? 'pending',
                                style: AppTextStyles.bodySmall,
                              ),
                              trailing: Text(
                                '\$${payout['amount'] ?? 0}',
                                style: AppTextStyles.bodyLarge.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'completed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            const SizedBox(height: 12),
            Text(title, style: AppTextStyles.bodySmall),
            const SizedBox(height: 4),
            Text(value, style: AppTextStyles.headlineSmall),
          ],
        ),
      ),
    );
  }
}
