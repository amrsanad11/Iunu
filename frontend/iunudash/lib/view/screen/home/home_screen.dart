import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iunudash/controller/home/home_controller.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/class/handlingdataview.dart';
import 'package:iunudash/core/constant/routes.dart';
import 'package:iunudash/core/theme/app_colors.dart';
import 'package:iunudash/core/theme/app_text_styles.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      drawer: const CustomDrawer(),
      body: GetBuilder<HomeController>(
        builder: (controller) => 
        // HandlingDataView(
        //   statusRequest: controller.statusRequest,
        //   widget:
        RefreshIndicator(
            onRefresh: () async {
              controller.refreshData();
            },
            child: 
            SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome Section
                    _buildWelcomeSection(),
                    SizedBox(height: 24.h),

                    // Quick Stats
                    _buildQuickStatsSection(controller),
                    SizedBox(height: 24.h),

                    // Quick Actions
                    _buildQuickActionsSection(),
                    SizedBox(height: 24.h),

                    // Recent Activity
                    _buildRecentActivitySection(),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
          ),
        // ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: Text('Dashboard', style: TextStyle(fontSize: 20.sp , fontWeight: FontWeight.bold , color: Colors.white)),
      elevation: 0,
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,      
      // actions: [
      //   IconButton(
      //     icon: const Icon(Icons.notifications_outlined),
      //     onPressed: () => Get.toNamed(AppRoutes.notifications),
      //   ),
      //   IconButton(
      //     icon: const Icon(Icons.person_outline),
      //     onPressed: () => Get.toNamed(AppRoutes.profile),
      //   ),
      // ],
    );
  }

  Widget _buildWelcomeSection() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome Back! 👋',
            style: AppTextStyles.headlineLarge?.copyWith(
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Here\'s what\'s happening with your dashboard today.',
            style: AppTextStyles.bodyMedium?.copyWith(
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatsSection(HomeController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Stats',
          style: AppTextStyles.headlineSmall,
        ),
        SizedBox(height: 12.h),
        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 12.h,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _buildStatCard(
              icon: Icons.shopping_bag_outlined,
              title: 'Orders',
              value: controller.dashboardData != null
                  ? controller.dashboardData['orders']['total'].toString()
                  : '0',
              color: Colors.blue,
            ),
            _buildStatCard(
              icon: Icons.people_outline,
              title: 'Customers',
              value: controller.dashboardData != null
                  ? controller.dashboardData['users']['customers'].toString()
                  : '0',
              color: Colors.green,
            ),
            _buildStatCard(
              icon: Icons.trending_up,
              title: 'Revenue',
              value: controller.dashboardData != null
                  ? controller.dashboardData['revenue']['total'].toString()
                  : '\$0',
              color: Colors.orange,
            ),
            _buildStatCard(
              icon: Icons.inventory_2_outlined,
              title: 'Products',
              value: controller.dashboardData != null
                  ? controller.dashboardData['products']['total'].toString()
                  : '0',
              color: Colors.purple,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(icon, color: color, size: 24.sp),
          ),
          SizedBox(height: 8.h),
          Text(
            value,
            style: AppTextStyles.bodyMedium,
          ),
          SizedBox(height: 4.h),
          Text(
            title,
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: AppTextStyles.headlineSmall,
        ),
        SizedBox(height: 12.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildActionButton(
                icon: Icons.add_shopping_cart,
                label: 'New Order',
                onTap: () => Get.toNamed(AppRoutes.orders),
              ),
              SizedBox(width: 12.w),
              _buildActionButton(
                icon: Icons.inventory_2_outlined,
                label: 'Products',
                onTap: () => Get.toNamed(AppRoutes.products),
              ),
              SizedBox(width: 12.w),
              _buildActionButton(
                icon: Icons.person_add_outlined,
                label: 'Add User',
                onTap: () => Get.toNamed(AppRoutes.users),
              ),
              SizedBox(width: 12.w),
              _buildActionButton(
                icon: Icons.category_outlined,
                label: 'Categories',
                onTap: () => Get.toNamed(AppRoutes.categories),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primary, size: 24.sp),
            SizedBox(height: 8.h),
            Text(
              label,
              style: AppTextStyles.bodySmall?.copyWith(
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivitySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Activity',
              style: AppTextStyles.headlineSmall,
            ),
            TextButton(
              onPressed: () => Get.toNamed(AppRoutes.orders),
              child: Text(
                'View All',
                style: AppTextStyles.bodyMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        _buildActivityItem(
          icon: Icons.shopping_bag,
          title: 'New Order #12345',
          subtitle: 'Order confirmed and processing',
          time: '2 hours ago',
          iconColor: Colors.green,
        ),
        SizedBox(height: 12.h),
        _buildActivityItem(
          icon: Icons.star,
          title: 'New Review',
          subtitle: 'Customer gave 5-star review',
          time: '5 hours ago',
          iconColor: Colors.orange,
        ),
        SizedBox(height: 12.h),
        _buildActivityItem(
          icon: Icons.person_add,
          title: 'New Customer',
          subtitle: 'John Doe joined your store',
          time: '1 day ago',
          iconColor: Colors.blue,
        ),
      ],
    );
  }

  Widget _buildActivityItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
    required Color iconColor,
  }) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(icon, color: iconColor, size: 20.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.bodyMedium),
                SizedBox(height: 4.h),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Text(
            time,
            style: AppTextStyles.bodySmall?.copyWith(
              color: AppColors.background,
            ),
          ),
        ],
      ),
    );
  }
}

// ===================== CUSTOM DRAWER =====================
class CustomDrawer extends StatelessWidget {
  const CustomDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            _buildDrawerHeader(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildDrawerSection('Main', [
                      _DrawerItem(
                        icon: Icons.home_outlined,
                        title: 'Dashboard',
                        route: AppRoutes.home,
                      ),
                      _DrawerItem(
                        icon: Icons.shopping_bag_outlined,
                        title: 'Orders',
                        route: AppRoutes.orders,
                      ),
                      _DrawerItem(
                        icon: Icons.inventory_2_outlined,
                        title: 'Products',
                        route: AppRoutes.products,
                      ),
                      _DrawerItem(
                        icon: Icons.category_outlined,
                        title: 'Categories',
                        route: AppRoutes.categories,
                      ),
                    ]),
                    _buildDrawerSection('Manage', [
                      _DrawerItem(
                        icon: Icons.people_outline,
                        title: 'Users',
                        route: AppRoutes.users,
                      ),
                      _DrawerItem(
                        icon: Icons.star_outline,
                        title: 'Reviews',
                        route: AppRoutes.reviews,
                      ),
                      _DrawerItem(
                        icon: Icons.image_outlined,
                        title: 'Banners',
                        route: AppRoutes.banners,
                      ),
                      _DrawerItem(
                        icon: Icons.dashboard_outlined,
                        title: 'Dashboards',
                        route: AppRoutes.dashboards,
                      ),
                    ]),
                    _buildDrawerSection('Account', [
                      _DrawerItem(
                        icon: Icons.person_outline,
                        title: 'Profile',
                        route: AppRoutes.profile,
                      ),
                      _DrawerItem(
                        icon: Icons.account_balance_wallet_outlined,
                        title: 'Payouts',
                        route: AppRoutes.payouts,
                      ),
                    ]),
                    _buildDrawerSection('About', [
                      _DrawerItem(
                        icon: Icons.info_outline,
                        title: 'About Us',
                        onTap: () => _showAboutDialog(context),
                      ),
                      _DrawerItem(
                        icon: Icons.help_outline,
                        title: 'Help & Support',
                        onTap: () => _showHelpDialog(context),
                      ),
                      _DrawerItem(
                        icon: Icons.logout_outlined,
                        title: 'Logout',
                        onTap: () => _showLogoutDialog(context),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
            _buildDrawerFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerHeader() {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 16.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 32.r,
            backgroundColor: Colors.white,
            child: Icon(
              Icons.person,
              size: 32.sp,
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            'Dashboard Admin',
            style: AppTextStyles.bodyMedium?.copyWith(
              color: Colors.white,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'admin@iunu.com',
            style: AppTextStyles.bodySmall?.copyWith(
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerSection(String title, List<_DrawerItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
          child: Text(
            title,
            style: AppTextStyles.bodySmall?.copyWith(
              color: AppColors.background,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ...items
            .map((item) => _buildDrawerItemWidget(item))
            .toList(),
      ],
    );
  }

  Widget _buildDrawerItemWidget(_DrawerItem item) {
    return ListTile(
      leading: Icon(
        item.icon,
        color: AppColors.primary,
        size: 20.sp,
      ),
      title: Text(
        item.title,
        style: AppTextStyles.bodyMedium,
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 12.sp,
        color: AppColors.background,
      ),
      onTap: () {
        Get.back();
        if (item.route != null) {
          Get.toNamed(item.route!);
        } else if (item.onTap != null) {
          item.onTap!();
        }
      },
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
    );
  }

  Widget _buildDrawerFooter() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Colors.grey.withOpacity(0.2),
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.brightness_4_outlined,
                color: AppColors.background,
                size: 20.sp,
              ),
              SizedBox(width: 12.w),
              Text(
                'Dark Mode',
                style: AppTextStyles.bodyMedium,
              ),
              const Spacer(),
              Transform.scale(
                scale: 0.8,
                child: Switch(
                  value: false,
                  onChanged: (value) {},
                  activeColor: AppColors.primary,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            'Version 1.0.0',
            style: AppTextStyles.bodySmall?.copyWith(
              color: AppColors.background,
            ),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    Get.back();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'About IUNU',
          style: AppTextStyles.headlineSmall,
        ),
        content: Text(
          'IUNU Dashboard v1.0.0\n\nA comprehensive admin dashboard for managing your e-commerce business efficiently.',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    Get.back();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Help & Support',
          style: AppTextStyles.headlineSmall,
        ),
        content: Text(
          'For assistance, please contact:\n\nEmail: support@iunu.com\nPhone: +1 (555) 123-4567\n\nOur team is available 24/7.',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    Get.back();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Logout',
          style: AppTextStyles.headlineSmall,
        ),
        content: Text(
          'Are you sure you want to logout?',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Get.toNamed(AppRoutes.login);
            },
            child: Text(
              'Logout',
              style: TextStyle(color: Colors.red, fontSize: 14.sp),
            ),
          ),
        ],
      ),
    );
  }
}

// Drawer Item Data Model
class _DrawerItem {
  final IconData icon;
  final String title;
  final String? route;
  final VoidCallback? onTap;

  _DrawerItem({
    required this.icon,
    required this.title,
    this.route,
    this.onTap,
  });
}
