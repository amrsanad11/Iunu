import 'package:adiunu/controller/admin/admin_banners_controller.dart';

import 'package:adiunu/core/theme/app_colors.dart';
import 'package:adiunu/core/theme/app_text_styles.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminBannersScreen extends StatelessWidget {
  const AdminBannersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AdminBannersController>(
      builder: (controller) => Scaffold(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? AppColors.background
            : AppColors.backgroundLight,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          title: Text(
            'Banners Management',
            style: AppTextStyles.h3.copyWith(color: Colors.white),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: controller.goToCreateBanner,
            ),
          ],
        ),
        body:
        //  HandlingDataView(
        //   statusRequest: controller.statusRequest,
        //   widget: controller.banners.isEmpty
        //       ? EmptyState(
        //           title: 'No banners found',
        //           message: 'Add a banner to get started',
        //           icon: Icons.image_outlined,
        //           actionText: 'Add Banner',
        //           onAction: controller.goToCreateBanner,
        //         )
        //       : 
              ListView.builder(
                  controller: controller.scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.banners.length +
                      (controller.hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == controller.banners.length) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }
                    final banner = controller.banners[index];
                    return _buildBannerCard(context, controller, banner);
                  },
                ),
        ),
      // ),
    );
  }

  Widget _buildBannerCard(
    BuildContext context,
    AdminBannersController controller,
    Map<String, dynamic> banner,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isActive = banner['is_active'] ?? true;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surface : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            // Banner Image
            if (banner['image_url'] != null)
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.network(
                  banner['image_url'],
                  height: 120,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 120,
                    color: AppColors.surface,
                    child: const Icon(Icons.image_not_supported),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          banner['title'] ?? 'Unknown Banner',
                          style: AppTextStyles.h4,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isActive
                              ? Colors.green.withOpacity(0.1)
                              : Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isActive ? 'Active' : 'Inactive',
                          style: TextStyle(
                            color: isActive ? Colors.green : Colors.red,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    banner['description'] ?? '',
                    style: AppTextStyles.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Divider(height: 0),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton.icon(
                    onPressed: () => controller.goToEditBanner(
                      banner['id'].toString(),
                      banner['title'] ?? '',
                      banner['description'] ?? '',
                    ),
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('Edit'),
                  ),
                  if (isActive)
                    TextButton.icon(
                      onPressed: () =>
                          controller.deactivateBanner(banner['id'].toString()),
                      icon: const Icon(Icons.block, size: 18),
                      label: const Text('Deactivate'),
                    ),
                  if (!isActive)
                    TextButton.icon(
                      onPressed: () =>
                          controller.activateBanner(banner['id'].toString()),
                      icon: const Icon(Icons.check_circle, size: 18),
                      label: const Text('Activate'),
                    ),
                  TextButton.icon(
                    onPressed: () {
                      Get.dialog(
                        AlertDialog(
                          title: const Text('Delete Banner'),
                          content: const Text(
                            'Are you sure you want to delete this banner?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: Get.back,
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () {
                                controller.deleteBanner(
                                  banner['id'].toString(),
                                );
                                Get.back();
                              },
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.delete, size: 18),
                    label: const Text('Delete'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
