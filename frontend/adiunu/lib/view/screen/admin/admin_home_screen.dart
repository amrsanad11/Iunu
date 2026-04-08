import 'package:adiunu/controller/admin/admin_dashboard_controller.dart';
import 'package:adiunu/core/class/handlingdataview.dart';
import 'package:adiunu/core/constant/routes.dart';
import 'package:adiunu/core/theme/app_colors.dart';
import 'package:adiunu/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AdminDashboardController>(
      builder: (controller) => Scaffold(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? AppColors.background
            : AppColors.backgroundLight,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          title: Text(
            'Admin Dashboard',
            style: AppTextStyles.h3.copyWith(color: Colors.white),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: controller.refresh,
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () {
                Get.defaultDialog(
                  title: 'Logout',
                  middleText: 'Are you sure you want to logout?',
                  textCancel: 'Cancel',
                  textConfirm: 'Logout',
                  confirmTextColor: Colors.white,
                  onConfirm: () => Get.offAllNamed('/login'),
                );
              },
            ),
          ],
        ),
        drawer: _buildDrawer(context),
        body: 
        // HandlingDataView(
        //   statusRequest: controller.statusRequest,
        //   widget:
           RefreshIndicator(
            onRefresh: controller.refresh,
            child:
             SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Key Metrics
                  Text('Key Metrics', style: AppTextStyles.h2),
                  const SizedBox(height: 16),
                  _buildMetricsGrid(context, controller),
                  const SizedBox(height: 32),

                  // Management Sections
                  Text('Management', style: AppTextStyles.h2),
                  const SizedBox(height: 16),
                  _buildManagementGrid(context),
                  const SizedBox(height: 32),

                  // Quick Actions
                  Text('Quick Access', style: AppTextStyles.h2),
                  const SizedBox(height: 16),
                  _buildQuickActions(context),
                ],
              ),
            ),
          // ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Drawer(
      backgroundColor: isDark ? AppColors.surface : AppColors.surfaceLight,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: AppColors.primary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(
                  Icons.admin_panel_settings,
                  color: Colors.white,
                  size: 48,
                ),
                const SizedBox(height: 8),
                Text(
                  'Admin Panel',
                  style: AppTextStyles.h3.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
          _drawerItem(
            context,
            Icons.dashboard,
            'Dashboard',
            AppRoutes.adminHome,
          ),
          _drawerItem(
            context,
            Icons.shopping_bag,
            'Orders',
            AppRoutes.adminOrders,
          ),
          _drawerItem(
            context,
            Icons.inventory,
            'Products',
            AppRoutes.adminProducts,
          ),
          _drawerItem(
            context,
            Icons.category,
            'Categories',
            AppRoutes.adminCategories,
          ),
          _drawerItem(context, Icons.people, 'Users', AppRoutes.adminUsers),
          _drawerItem(context, Icons.image, 'Banners', AppRoutes.adminBanners),
          _drawerItem(context, Icons.star, 'Reviews', AppRoutes.adminReviews),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextButton.icon(
              onPressed: () {
                Get.defaultDialog(
                  title: 'Logout',
                  middleText: 'Are you sure you want to logout?',
                  textCancel: 'Cancel',
                  textConfirm: 'Logout',
                  confirmTextColor: Colors.white,
                  onConfirm: () => Get.offAllNamed('/login'),
                );
              },
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(
    BuildContext context,
    IconData icon,
    String title,
    String route,
  ) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      onTap: () {
        Get.toNamed(route);
      },
    );
  }

  Widget _buildMetricsGrid(
    BuildContext context,
    AdminDashboardController controller,
  ) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _metricCard(
          context,
          'Total Orders',
          controller.totalOrders.toString(),
          Icons.shopping_cart,
          AppColors.primary,
          () => Get.toNamed(AppRoutes.adminOrders),
        ),
        _metricCard(
          context,
          'Total Products',
          controller.totalProducts.toString(),
          Icons.inventory,
          Colors.orange,
          () => Get.toNamed(AppRoutes.adminProducts),
        ),
        _metricCard(
          context,
          'Total Users',
          controller.totalUsers.toString(),
          Icons.people,
          Colors.green,
          () => Get.toNamed('/admin/users'),
        ),
        _metricCard(
          context,
          'Revenue',
          '\$${controller.totalRevenue.toStringAsFixed(0)}',
          Icons.trending_up,
          Colors.purple,
          () {},
        ),
      ],
    );
  }

  Widget _metricCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surface : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3), width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: isDark
                        ? AppColors.textSecondary
                        : AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 4),
                Text(value, style: AppTextStyles.h3.copyWith(color: color)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManagementGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _managementTile(
          context,
          'Orders',
          Icons.shopping_bag,
          AppColors.primary,
          () => Get.toNamed(AppRoutes.adminOrders),
        ),
        _managementTile(
          context,
          'Products',
          Icons.inventory,
          Colors.orange,
          () => Get.toNamed(AppRoutes.adminProducts),
        ),
        _managementTile(
          context,
          'Categories',
          Icons.category,
          Colors.blue,
          () => Get.toNamed(AppRoutes.adminCategories),
        ),
        _managementTile(
          context,
          'Users',
          Icons.people,
          Colors.green,
          () => Get.toNamed(AppRoutes.adminUsers),
        ),
        _managementTile(
          context,
          'Banners',
          Icons.image,
          Colors.teal,
          () => Get.toNamed(AppRoutes.adminBanners),
        ),
        _managementTile(
          context,
          'Reviews',
          Icons.star,
          Colors.amber,
          () => Get.toNamed(AppRoutes.adminReviews),
        ),
      ],
    );
  }

  Widget _managementTile(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surface : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surface : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _quickActionButton(
            'Add New Product',
            Icons.add,
            AppColors.primary,
            () => Get.toNamed(AppRoutes.adminProducts),
          ),
          const Divider(height: 16),
          _quickActionButton(
            'View All Orders',
            Icons.list,
            Colors.orange,
            () => Get.toNamed(AppRoutes.adminOrders),
          ),
          const Divider(height: 16),
          _quickActionButton(
            'Manage Users',
            Icons.people,
            Colors.green,
            () => Get.toNamed(AppRoutes.adminUsers),
          ),
        ],
      ),
    );
  }

  Widget _quickActionButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text(label, style: AppTextStyles.bodyMedium)),
          const Icon(Icons.arrow_forward_ios, size: 16),
        ],
      ),
    );
  }
}
