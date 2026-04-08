import 'package:iunu/core/constant/routes.dart';
import 'package:iunu/core/services/services.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final MyServices myServices = Get.find();

    return Scaffold(
      backgroundColor: AppColors.background,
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
          _buildSwitchTile(
            icon: Icons.dark_mode,
            title: 'Dark Mode',
            value: myServices.sharedPreferences.getBool('dark_mode') ?? false,
            onChanged: (value) {
              myServices.sharedPreferences.setBool('dark_mode', value);
            },
          ),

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
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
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
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: AppTextStyles.bodyMedium),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: AppColors.textSecondary,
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
        title: Text(title, style: AppTextStyles.bodyMedium),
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
