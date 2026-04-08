import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:adiunu/apilinks.dart';
import 'package:adiunu/controller/navigation/main_navigation_controller.dart';
// import 'package:adiunu/controller/profile/profile_controller.dart';
import 'package:adiunu/core/constant/routes.dart';
import 'package:adiunu/core/theme/app_colors.dart';
import 'package:adiunu/core/theme/app_text_styles.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Attempt to find controllers
    // ProfileController? profileController;
    // try {
    //   profileController = Get.find<ProfileController>();
    // } catch (_) {}

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Drawer(
      backgroundColor: isDark ? AppColors.surface : AppColors.surfaceLight,
      child: Column(
        children: [
          // Drawer Header
          // if (profileController != null)
          //   GetBuilder<ProfileController>(
          //     init: profileController,
          //     builder: (controller) {
          //       final profile = controller.profile;
          //       final name = profile?['full_name'] ?? 'Guest';
          //       final email =
          //           profile?['email'] ?? 'Sign in to access features';
          //       final avatarUrl = profile?['avatar_url'];

          //       return UserAccountsDrawerHeader(
          //         decoration: BoxDecoration(
          //           color: isDark ? AppColors.background : AppColors.primary,
          //           border: Border(
          //             bottom: BorderSide(
          //               color: isDark ? AppColors.border : Colors.transparent,
          //             ),
          //           ),
          //         ),
          //         accountName: Text(
          //           name,
          //           style: AppTextStyles.h3.copyWith(
          //             color: isDark ? AppColors.primary : Colors.white,
          //             fontWeight: FontWeight.bold,
          //           ),
          //         ),
          //         accountEmail: Text(
          //           email,
          //           style: AppTextStyles.bodyMedium.copyWith(
          //             color: isDark
          //                 ? AppColors.textSecondary
          //                 : Colors.white.withOpacity(0.9),
          //           ),
          //         ),
          //         currentAccountPicture: CircleAvatar(
          //           backgroundColor:
          //               isDark ? AppColors.primary : Colors.white,
          //           child: avatarUrl != null
          //               ? ClipOval(
          //                   child: Image.network(
          //                     '${AppLink.baseUrl}$avatarUrl',
          //                     width: 72,
          //                     height: 72,
          //                     fit: BoxFit.cover,
          //                     errorBuilder: (_, __, ___) => Icon(
          //                       Icons.person,
          //                       size: 40,
          //                       color: isDark
          //                           ? Colors.white
          //                           : AppColors.primary,
          //                     ),
          //                   ),
          //                 )
          //               : Icon(
          //                   Icons.person,
          //                   size: 40,
          //                   color: isDark
          //                       ? Colors.white
          //                       : AppColors.primary,
          //                 ),
          //         ),
          //       );
          //     },
          //   ),

          // Drawer Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerItem(
                  context,
                  icon: Icons.home_outlined,
                  title: 'Home',
                  onTap: () {
                    Get.back();
                    try {
                      Get.find<MainNavigationController>().changeTab(0);
                    } catch (_) {
                      Get.toNamed(AppRoutes.mainNavigation);
                    }
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.shopping_bag_outlined,
                  title: 'My Orders',
                  onTap: () {
                    Get.back();
                    Get.toNamed(AppRoutes.orders);
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.favorite_border,
                  title: 'Wishlist',
                  onTap: () {
                    Get.back();
                    try {
                      Get.find<MainNavigationController>().changeTab(3);
                    } catch (_) {
                      Get.toNamed(AppRoutes.wishlist);
                    }
                  },
                ),
                const Divider(),
                _buildDrawerItem(
                  context,
                  icon: Icons.settings_outlined,
                  title: 'Settings',
                  onTap: () {
                    Get.back();
                    Get.toNamed(AppRoutes.settings);
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.help_outline,
                  title: 'Help & FAQ',
                  onTap: () {
                    Get.back();
                    Get.toNamed(AppRoutes.help);
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.info_outline,
                  title: 'About Us',
                  onTap: () {
                    Get.back();
                    Get.toNamed(AppRoutes.aboutus);
                  },
                ),
              ],
            ),
          ),

          // Logout
          // if (profileController != null)
          //   Padding(
          //     padding: const EdgeInsets.all(16.0),
          //     child: InkWell(
          //       onTap: () {
          //         Get.back();
          //         profileController!.logout();
          //       },
          //       borderRadius: BorderRadius.circular(8),
          //       child: Container(
          //         padding: const EdgeInsets.symmetric(
          //             vertical: 12, horizontal: 16),
          //         decoration: BoxDecoration(
          //           color: AppColors.error.withOpacity(0.1),
          //           borderRadius: BorderRadius.circular(8),
          //         ),
          //         child: Row(
          //           mainAxisAlignment: MainAxisAlignment.center,
          //           children: [
          //             const Icon(
          //               Icons.logout,
          //               color: AppColors.error,
          //               size: 20,
          //             ),
          //             const SizedBox(width: 8),
          //             Text(
          //               'Logout',
          //               style: AppTextStyles.bodyLarge.copyWith(
          //                 color: AppColors.error,
          //                 fontWeight: FontWeight.w600,
          //               ),
          //             ),
          //           ],
          //         ),
          //       ),
          //     ),
          //   ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      leading: Icon(
        icon,
        color: isDark ? AppColors.primary : AppColors.textSecondaryLight,
      ),
      title: Text(
        title,
        style: AppTextStyles.bodyMedium.copyWith(
          fontWeight: FontWeight.w600,
          color: isDark ? AppColors.textPrimary : AppColors.textPrimaryLight,
        ),
      ),
      onTap: onTap,
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 14,
        color: isDark ? AppColors.textSecondary : AppColors.textSecondaryLight,
      ),
    );
  }
}