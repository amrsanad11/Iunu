import 'package:iunu/apilinks.dart';
import 'package:iunu/controller/profile/profile_controller.dart';
import 'package:iunu/core/class/handlingdataview.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(
      builder: (controller) => HandlingDataView(
        statusRequest: controller.statusRequest,
        widget:
            // controller.profile == null
            //     ? const SizedBox()
            //     :
            // RefreshIndicator(
            //   onRefresh: controller.refresh,
            //   child:
            SingleChildScrollView(
              child: Column(
                children: [
                  controller.profile == null
                      ? _buildProfileHeaderLoading(
                          name: 'John Doe',
                          email: 'john.doe@example.com',
                          phone: '1234567890',
                        )
                      : _buildProfileHeader(controller.profile!),
                  const SizedBox(height: 24),

                  // Menu Items
                  _buildMenuItem(
                    context: context,
                    icon: Icons.shopping_bag,
                    title: 'My Orders',
                    onTap: controller.goToOrders,
                  ),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.location_on,
                    title: 'Addresses',
                    onTap: controller.goToAddresses,
                  ),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.notifications,
                    title: 'Notifications',
                    onTap: controller.goToNotifications,
                  ),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.edit,
                    title: 'Edit Profile',
                    onTap: controller.goToEditProfile,
                  ),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.lock,
                    title: 'Change Password',
                    onTap: controller.goToChangePassword,
                  ),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.settings,
                    title: 'Settings',
                    onTap: controller.goToSettings,
                  ),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.logout,
                    title: 'Logout',
                    onTap: controller.logout,
                    isDestructive: true,
                  ),
                ],
              ),
            ),
      ),
      // ),
    );
  }

  Widget _buildProfileHeader(Map<String, dynamic> profile) {
    final isDark = Theme.of(Get.context!).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surface : AppColors.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        border: isDark
            ? const Border(bottom: BorderSide(color: AppColors.primary, width: 1))
            : null,
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: isDark ? AppColors.primary : Colors.white,
            child: profile['avatar_url'] != null
                ? ClipOval(
                    child: Image.network(
                      '${AppLink.baseUrl}${profile['avatar_url']}',
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    ),
                  )
                : Icon(
                    Icons.person,
                    size: 50,
                    color: isDark ? Colors.white : AppColors.primary,
                  ),
          ),
          const SizedBox(height: 16),
          Text(
            profile['full_name'] ?? '',
            style: AppTextStyles.h2.copyWith(
              color: isDark ? AppColors.primary : Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            profile['email'] ?? '',
            style: AppTextStyles.bodyMedium.copyWith(
                color: isDark ? AppColors.textSecondary : Colors.white.withOpacity(0.9)),
          ),
          if (profile['phone_number'] != null &&
              profile['phone_number'].toString().isNotEmpty)
            Text(
              profile['phone_number'],
              style: AppTextStyles.bodySmall.copyWith(
                  color: isDark ? AppColors.textSecondary : Colors.white.withOpacity(0.9)),
            ),
        ],
      ),
    );
  }

  Widget _buildProfileHeaderLoading({
    required String name,
    required String email,
    required String phone,
  }) {
    final isDark = Theme.of(Get.context!).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surface : AppColors.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: isDark ? AppColors.primary : Colors.white,
            child: Icon(
              Icons.person,
              size: 50,
              color: isDark ? Colors.white : AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(name, style: AppTextStyles.h2.copyWith(color: isDark ? AppColors.primary : Colors.white)),
          const SizedBox(height: 4),
          Text(
            email,
            style: AppTextStyles.bodyMedium.copyWith(
                color: isDark ? AppColors.textSecondary : Colors.white.withOpacity(0.9)),
          ),
          const SizedBox(height: 4),
          Text(
            phone,
            style: AppTextStyles.bodySmall.copyWith(
                color: isDark ? AppColors.textSecondary : Colors.white.withOpacity(0.9)),
          ),
          const SizedBox(height: 4),
          Text(
            phone,
            style: AppTextStyles.bodySmall.copyWith(
                color: isDark ? AppColors.textSecondary : Colors.white.withOpacity(0.9)),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.border
                  : AppColors.borderLight,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDestructive ? AppColors.error : AppColors.primary,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.bodyLarge.copyWith(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? (isDestructive ? AppColors.error : AppColors.textPrimary)
                      : (isDestructive ? AppColors.error : AppColors.textPrimaryLight),
                  // isDestructive
                  //     ? AppColors.error
                  //     : AppColors.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
