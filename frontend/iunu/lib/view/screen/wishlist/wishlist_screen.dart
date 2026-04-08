import 'dart:convert';

import 'package:iunu/apilinks.dart';
import 'package:iunu/controller/wishlist/wishlist_controller.dart';
import 'package:iunu/core/class/handlingdataview.dart';
import 'package:iunu/core/constant/routes.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:iunu/view/widget/common/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WishlistController>(
      builder: (controller) =>
          // HandlingDataView(
          //   statusRequest: controller.statusRequest,
          //   widget:
          controller.wishlistItems.isEmpty
          ? EmptyState(
              title: 'Your wishlist is empty',
              message: 'Add products you love to your wishlist',
              icon: Icons.favorite_border,
              actionText: 'Start Shopping',
              onAction: () => Get.offAllNamed(AppRoutes.mainNavigation),
            )
          :
            // RefreshIndicator(
            //     onRefresh: controller.refresh,
            //     child:
            GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.7,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: controller.wishlistItems.length,
              itemBuilder: (context, index) {
                final item = controller.wishlistItems[index];
                return _buildWishlistCard(context, item, controller);
              },
            ),
      // ),
      // ),
    );
  }

  Widget _buildWishlistCard(
    BuildContext context,
    Map<String, dynamic> item,
    WishlistController controller,
  ) {
    String name = item['product_name'] ?? item['name'] ?? '';
    String price = item['price']?.toString() ?? '0';
    List<String> parseProductImages(String? productImageJson) {
      if (productImageJson == null || productImageJson.isEmpty) return [];

      try {
        final decoded = jsonDecode(productImageJson);

        if (decoded is List) {
          // Safely convert all elements to strings
          return decoded.map((e) => e.toString()).toList();
        } else {
          // If it's not a list, return empty
          return [];
        }
      } catch (e) {
        // Handle malformed JSON like missing closing bracket
        // Remove brackets and quotes, split by comma
        final cleaned = productImageJson
            .replaceAll(RegExp(r'[\[\]"]'), '')
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
        return cleaned;
      }
    }

    List<String> images = parseProductImages(item['product_image']);
    String? imageUrl = images.isNotEmpty ? images.first : null;
    String? image = imageUrl != null ? '${AppLink.baseUrl}/upload$imageUrl' : null;
    String productId = item['product_id'] ?? item['id'] ?? '';

    return GestureDetector(
      onTap: () => controller.goToProduct(productId),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.surface
              : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.border
                : AppColors.borderLight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image with Remove Button
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.background
                          : AppColors.backgroundLight,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                    ),
                    child: imageUrl != null
                        ? ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(12),
                            ),
                            child: Image.network(image!, fit: BoxFit.cover),
                          )
                        : Icon(
                            Icons.image,
                            color: AppColors.textSecondary,
                            size: 40,
                          ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: InkWell(
                      onTap: () => controller.removeFromWishlist(productId),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.favorite,
                          color: AppColors.error,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Product Info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      name,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text('\$$price', style: AppTextStyles.priceSmall),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
