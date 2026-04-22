import 'dart:convert';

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
              ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.categories.length,
                itemBuilder: (context, index) {
                  final category = controller.categories[index];
                  String getImagePath(dynamic image) {
                    if (image == null) return "";

                    try {
                      // لو جاي String فيه JSON List
                      if (image is String && image.startsWith('[')) {
                        final decoded = jsonDecode(image);
                        if (decoded is List && decoded.isNotEmpty) {
                          return decoded[0]; // 👈 بدون أي تعديل على المسار
                        }
                      }

                      // لو List طبيعي
                      if (image is List && image.isNotEmpty) {
                        return image[0];
                      }

                      // لو String عادي
                      if (image is String) {
                        return image;
                      }
                    } catch (_) {}

                    return "";
                  }

                  final path = getImagePath(category['image_url']);
                  return GestureDetector(
                    onTap: () => controller.goToCategoryProducts(
                      category['id'],
                      category['name'],
                      category,
                    ),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      height: 120,
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.surfaceLight
                      : Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          // TEXT
                          Expanded(
                            flex: 2,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Text(
                                (category['name'] ?? '').toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 2,
                                ),
                              ),
                            ),
                          ),

                          // IMAGE
                          Expanded(
                            flex: 3,
                            child: ClipRRect(
                              borderRadius: const BorderRadius.horizontal(
                                right: Radius.circular(12),
                              ),
                              child: category['image_url'] != null
                                  ? Image.network(
                                      '${AppLink.baseUrl}$path',
                                      fit: BoxFit.contain,

                                      errorBuilder: (_, __, ___) =>
                                          const Icon(Icons.image_not_supported),
                                    )
                                  : Container(
                                      color: Colors.grey[300],
                                      child: const Icon(Icons.image, size: 40),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
