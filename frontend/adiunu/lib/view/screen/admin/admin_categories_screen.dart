import 'package:adiunu/controller/admin/admin_categories_controller.dart';
import 'package:adiunu/core/theme/app_colors.dart';
import 'package:adiunu/core/theme/app_text_styles.dart';
import 'package:adiunu/view/widget/common/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminCategoriesScreen extends StatelessWidget {
  const AdminCategoriesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AdminCategoriesController>(
      builder: (controller) => Scaffold(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? AppColors.background
            : AppColors.backgroundLight,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          title: Text(
            'Categories Management',
            style: AppTextStyles.h3.copyWith(color: Colors.white),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: controller.goToCreateCategory,
            ),
          ],
        ),
        body: 
        // HandlingDataView(
        //   statusRequest: controller.statusRequest,
        //   widget: controller.categories.isEmpty
        //       ? EmptyState(
        //           title: 'No categories found',
        //           message: 'Add a category to get started',
        //           icon: Icons.category_outlined,
        //           actionText: 'Add Category',
        //           onAction: controller.goToCreateCategory,
        //         )
        //       :
               ListView.builder(
                  controller: controller.scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.categories.length +
                      (controller.hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == controller.categories.length) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }
                    final category = controller.categories[index];
                    return _buildCategoryCard(context, controller, category);
                  },
                ),
        ),
      // ),
    );
  }

  Widget _buildCategoryCard(
    BuildContext context,
    AdminCategoriesController controller,
    Map<String, dynamic> category,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category['name'] ?? 'Unknown Category',
                    style: AppTextStyles.h4,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    category['description'] ?? '',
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
                    onPressed: () => controller.goToEditCategory(
                      category['id'].toString(),
                      category['name'] ?? '',
                      category['description'] ?? '',
                    ),
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('Edit'),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Get.dialog(
                        AlertDialog(
                          title: const Text('Delete Category'),
                          content: const Text(
                            'Are you sure you want to delete this category?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: Get.back,
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () {
                                controller.deleteCategory(
                                  category['id'].toString(),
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
