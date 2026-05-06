import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iunudash/controller/categories/categories_controller.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/class/handlingdataview.dart';
import 'package:iunudash/core/theme/app_colors.dart';
import 'package:iunudash/core/theme/app_text_styles.dart';
import 'package:iunudash/view/screen/categories/create_category_screen.dart';
import 'package:iunudash/view/screen/categories/edit_category_screen.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Categories', style: AppTextStyles.bodyMedium),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Get.to(() => const CreateCategoryScreen());
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Get.find<CategoriesController>().getCategories();
            },
          ),
        ],
      ),
      body: GetBuilder<CategoriesController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: controller.categories.isEmpty
              ? Center(
                  child: Text(
                    'No categories found',
                    style: AppTextStyles.bodyLarge,
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => controller.getCategories(),
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: controller.categories.length,
                    itemBuilder: (context, index) {
                      var category = controller.categories[index];
                      return GestureDetector(
                        onLongPress: () {
                          _showCategoryMenu(context, controller, category);
                        },
                        child: Card(
                          elevation: 2,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: AppColors.background,
                                ),
                                child: Icon(Icons.category,
                                    color: AppColors.primary, size: 40),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                category['name'] ?? 'Category',
                                style: AppTextStyles.bodyMedium,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ),
    );
  }

  void _showCategoryMenu(BuildContext context, CategoriesController controller,
      Map<String, dynamic> category) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Edit'),
              onTap: () {
                Get.back();
                Get.to(() => EditCategoryScreen(category: category));
              },
            ),
            ListTile(
              title: const Text('Delete'),
              textColor: Colors.red,
              onTap: () {
                Get.back();
                controller.deleteCategory(category['id']);
              },
            ),
          ],
        ),
      ),
    );
  }
}
