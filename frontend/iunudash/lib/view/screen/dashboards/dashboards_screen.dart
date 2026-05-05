import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iunudash/controller/dashboards/dashboards_controller.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/class/handlingdataview.dart';
import 'package:iunudash/core/theme/app_colors.dart';
import 'package:iunudash/core/theme/app_text_styles.dart';

class DashboardsScreen extends StatefulWidget {
  const DashboardsScreen({Key? key}) : super(key: key);

  @override
  State<DashboardsScreen> createState() => _DashboardsScreenState();
}

class _DashboardsScreenState extends State<DashboardsScreen> {
  int _selectedDashboard = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboards', style: AppTextStyles.bodyMedium),
        elevation: 0,
      ),
      body: GetBuilder<DashboardsController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: Column(
            children: [
              SizedBox(
                height: 60,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _DashboardTab(
                      title: 'Main',
                      isSelected: _selectedDashboard == 0,
                      onTap: () {
                        setState(() => _selectedDashboard = 0);
                        controller.getDashboard();
                      },
                    ),
                    _DashboardTab(
                      title: 'Admin',
                      isSelected: _selectedDashboard == 1,
                      onTap: () {
                        setState(() => _selectedDashboard = 1);
                        controller.getAdminDashboard();
                      },
                    ),
                    _DashboardTab(
                      title: 'Delivery',
                      isSelected: _selectedDashboard == 2,
                      onTap: () {
                        setState(() => _selectedDashboard = 2);
                        controller.getDeliveryDashboard();
                      },
                    ),
                    // _DashboardTab(
                    //   title: 'Global',
                    //   isSelected: _selectedDashboard == 3,
                    //   onTap: () {
                    //     setState(() => _selectedDashboard = 3);
                    //     controller.getGlobalDashboard();
                    //   },
                    // ),
                    _DashboardTab(
                      title: 'Revenue',
                      isSelected: _selectedDashboard == 4,
                      onTap: () {
                        setState(() => _selectedDashboard = 4);
                        controller.getRevenueDashboard();
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _DashboardCard(
                        title: 'Total Users',
                        value: '${controller.dashboard?['users']['total'] ?? 0}',
                        icon: Icons.people,
                        color: Colors.blue,
                      ),
                      const SizedBox(height: 16),
                      _DashboardCard(
                        title: 'Total Orders',
                        value: '${controller.dashboard?['orders']['total'] ?? 0}',
                        icon: Icons.shopping_cart,
                        color: Colors.green,
                      ),
                      const SizedBox(height: 16),
                      _DashboardCard(
                        title: 'Total Revenue',
                        value:
                            '\$${controller.dashboard?['revenue']['total'] ?? 0}',
                        icon: Icons.money,
                        color: Colors.orange,
                      ),
                      const SizedBox(height: 16),
                      _DashboardCard(
                        title: 'Active Products',
                        value:
                            '${controller.dashboard?['products']['active'] ?? 0}',
                        icon: Icons.shopping_bag,
                        color: Colors.purple,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _DashboardTab({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: isSelected ? AppColors.primary : Colors.grey.shade200,
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: AppTextStyles.bodyMedium.copyWith(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _DashboardCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: color.withOpacity(0.2),
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.bodySmall),
                  const SizedBox(height: 4),
                  Text(value, style: AppTextStyles.headlineSmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
