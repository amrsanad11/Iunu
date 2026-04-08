import 'package:iunu/core/constant/routes.dart';
import 'package:iunu/core/services/services.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:iunu/controller/settings/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final MyServices myServices = Get.find();
    final ThemeController themeController = Get.find();

    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.background
          : AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          'Settings',
          style: AppTextStyles.h3.copyWith(color: Colors.white),
        ),
      ),
      body: ListView(
        children: [
          // Account Section
          _buildSectionHeader('Account'),
          _buildSettingTile(
            icon: Icons.person,
            title: 'Edit Profile',
            onTap: () => Get.toNamed('/editprofile'),
          ),
          _buildSettingTile(
            icon: Icons.lock,
            title: 'Change Password',
            onTap: () => Get.toNamed('/changepassword'),
          ),

          // Notifications Section
          _buildSectionHeader('Notifications'),
          _buildSwitchTile(
            icon: Icons.notifications,
            title: 'Push Notifications',
            value:
                myServices.sharedPreferences.getBool('push_notifications') ??
                true,
            onChanged: (value) {
              myServices.sharedPreferences.setBool('push_notifications', value);
            },
          ),
          _buildSwitchTile(
            icon: Icons.email,
            title: 'Email Notifications',
            value:
                myServices.sharedPreferences.getBool('email_notifications') ??
                true,
            onChanged: (value) {
              myServices.sharedPreferences.setBool(
                'email_notifications',
                value,
              );
            },
          ),

          // App Section
          _buildSectionHeader('App'),
          _buildSettingTile(
            icon: Icons.language,
            title: 'Language',
            subtitle: 'English',
            onTap: () {
              // Language selection
            },
          ),
          
          // Theme Mode Selection
          Obx(() => ListTile(
            leading: Icon(Icons.palette, color: AppColors.primary),
            title: Text('Theme', style: AppTextStyles.bodyMedium),
            subtitle: Text(_getThemeModeName(themeController.themeMode.value)),
            trailing: PopupMenuButton<ThemeMode>(
              onSelected: (mode) {
                themeController.setThemeMode(mode);
                Get.changeThemeMode(mode);
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: ThemeMode.light,
                  child: Row(
                    children: [
                      Icon(Icons.light_mode, size: 20),
                      SizedBox(width: 12),
                      Text('Light'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: ThemeMode.dark,
                  child: Row(
                    children: [
                      Icon(Icons.dark_mode, size: 20),
                      SizedBox(width: 12),
                      Text('Dark'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: ThemeMode.system,
                  child: Row(
                    children: [
                      Icon(Icons.brightness_auto, size: 20),
                      SizedBox(width: 12),
                      Text('System'),
                    ],
                  ),
                ),
              ],
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getThemeModeIcon(themeController.themeMode.value),
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.arrow_drop_down,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          )),

          // Support Section
          _buildSectionHeader('Support'),
          _buildSettingTile(
            icon: Icons.help,
            title: 'Help & FAQ',
            onTap: () => Get.toNamed('/help'),
          ),
          _buildSettingTile(
            icon: Icons.contact_support,
            title: 'Contact Us',
            onTap: () => Get.toNamed(AppRoutes.contactus),
          ),
          _buildSettingTile(
            icon: Icons.info,
            title: 'About',
            onTap: () => Get.toNamed(AppRoutes.aboutus),
          ),

          // Legal Section
          _buildSectionHeader('Legal'),
          _buildSettingTile(
            icon: Icons.privacy_tip,
            title: 'Privacy Policy',
            onTap: () {
              // Open privacy policy
              Get.toNamed(AppRoutes.privacyPolicy);
            },
          ),
          _buildSettingTile(
            icon: Icons.description,
            title: 'Terms of Service',
            onTap: () {
              // Open terms
              Get.toNamed(AppRoutes.termsOfService);
            },
          ),

          const SizedBox(height: 16),

          // App Version
          Center(
            child: Text(
              'Version 1.0.0',
              style: AppTextStyles.bodySmall.copyWith(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.textSecondary
                    : AppColors.textSecondaryLight,
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  String _getThemeModeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }

  IconData _getThemeModeIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return Icons.light_mode;
      case ThemeMode.dark:
        return Icons.dark_mode;
      case ThemeMode.system:
        return Icons.brightness_auto;
    }
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: AppTextStyles.bodyLarge.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      tileColor: Colors.transparent,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        style: AppTextStyles.bodyMedium.copyWith(
          color: Theme.of(Get.context!).brightness == Brightness.dark
              ? AppColors.textPrimary
              : AppColors.textPrimaryLight,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(
                color: Theme.of(Get.context!).brightness == Brightness.dark
                    ? AppColors.textSecondary
                    : AppColors.textSecondaryLight,
              ),
            )
          : null,
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Theme.of(Get.context!).brightness == Brightness.dark
            ? AppColors.textSecondary
            : AppColors.textSecondaryLight,
      ),
      onTap: onTap,
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return StatefulBuilder(
      builder: (context, setState) => SwitchListTile(
        secondary: Icon(icon, color: AppColors.primary),
        title: Text(
          title,
          style: AppTextStyles.bodyMedium.copyWith(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.textPrimary
                : AppColors.textPrimaryLight,
          ),
        ),
        value: value,
        activeColor: AppColors.primary,
        onChanged: (newValue) {
          setState(() {
            onChanged(newValue);
          });
        },
      ),
    );
  }
}
