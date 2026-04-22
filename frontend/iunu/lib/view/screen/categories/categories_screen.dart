import 'package:iunu/apilinks.dart';
import 'package:iunu/controller/categories/categories_controller.dart';
import 'package:iunu/core/class/handlingdataview.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:iunu/view/widget/common/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GetBuilder<CategoriesController>(
      builder: (controller) => HandlingDataView(
        statusRequest: controller.statusRequest,
        widget: controller.categories.isEmpty
            ? EmptyState(
                title: 'No categories found',
                message: 'Categories will appear here',
                icon: Icons.category_outlined,
              )
            :
              // RefreshIndicator(
              //     onRefresh: controller.refresh,
              //     child:
              GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate:  const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: controller.categories.length,
                itemBuilder: (context, index) {
                  final category = controller.categories[index];
                  return GestureDetector(
                    onTap: () => controller.goToCategoryProducts(
                      category['id'],
                      category['name'],
                      category,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color:
                            isDark ? AppColors.surface : AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color:
                              isDark ? AppColors.border : AppColors.borderLight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.primary.withOpacity(0.15)
                                  : AppColors.primary.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child:
                            // this for image 
                            category['images'] != null
                                ? Image.network(
                                    "${AppLink.baseUrl}/upload${category['images']}",
                                    width: 32,
                                    height: 32,
                                    fit: BoxFit.contain,
                                  )
                                : const Icon(
                                    Icons.category_outlined,
                                    size: 32,
                                    color: AppColors.primary,
                                  ),  
                                ),
                            // this for icon 
                            // category['icon'] != null
                            //     ? Center(
                            //         child: Text(
                            //           category['icon'] ?? '',
                            //           style: const TextStyle(
                            //             fontSize: 28,
                            //           ),
                            //         ),
                            //       )
                            //     : const Icon(
                            //         Icons.category_outlined,
                            //         size: 32,
                            //         color: AppColors.primary,
                            //       ),
                          
                          const SizedBox(height: 16),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                            ),
                            child: Text(
                              category['name'] ?? '',
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppColors.textPrimary
                                    : AppColors.textPrimaryLight,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
      // ),
    );
  }
}
