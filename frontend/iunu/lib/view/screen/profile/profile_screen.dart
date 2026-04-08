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
                    icon: Icons.shopping_bag,
                    title: 'My Orders',
                    onTap: controller.goToOrders,
                  ),
                  _buildMenuItem(
                    icon: Icons.location_on,
                    title: 'Addresses',
                    onTap: controller.goToAddresses,
                  ),
                  _buildMenuItem(
                    icon: Icons.notifications,
                    title: 'Notifications',
                    onTap: controller.goToNotifications,
                  ),
                  _buildMenuItem(
                    icon: Icons.edit,
                    title: 'Edit Profile',
                    onTap: controller.goToEditProfile,
                  ),
                  _buildMenuItem(
                    icon: Icons.lock,
                    title: 'Change Password',
                    onTap: controller.goToChangePassword,
                  ),
                  _buildMenuItem(
                    icon: Icons.settings,
                    title: 'Settings',
                    onTap: controller.goToSettings,
                  ),
                  _buildMenuItem(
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
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.white,
            child: profile['avatar_url'] != null
                ? ClipOval(
                    child: Image.network(
                      '${AppLink.baseUrl}${profile['avatar_url']}',
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    ),
                  )
                : Icon(Icons.person, size: 50, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text(
            profile['full_name'] ?? '',
            style: AppTextStyles.h2.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            profile['email'] ?? '',
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
          ),
          if (profile['phone_number'] != null &&
              profile['phone_number'].toString().isNotEmpty)
            Text(
              profile['phone_number'],
              style: AppTextStyles.bodySmall.copyWith(color: Colors.white70),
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
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(240),
          bottomRight: Radius.circular(240),
          // topLeft: Radius.circular(240),
          // topRight: Radius.circular(240),
        ),
      ),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 50,
            backgroundColor: Colors.white,
            child: Icon(Icons.person, size: 50, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text(name, style: AppTextStyles.h2.copyWith(color: Colors.white)),
          const SizedBox(height: 4),
          Text(
            email,
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            phone,
            style: AppTextStyles.bodySmall.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 4),
          Text(
            phone,
            style: AppTextStyles.bodySmall.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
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
          border: Border(bottom: BorderSide(color: AppColors.border)),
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
                  color: isDestructive
                      ? AppColors.error
                      : AppColors.textPrimary,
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
