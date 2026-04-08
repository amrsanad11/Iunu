import 'dart:convert';

import 'package:iunu/apilinks.dart';
import 'package:iunu/controller/products/product_details_controller.dart';
import 'package:iunu/core/class/StatusRequest.dart';
import 'package:iunu/core/class/handlingdataview.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:iunu/view/widget/common/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:carousel_slider/carousel_slider.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          'Product Details',
          style: AppTextStyles.h3.copyWith(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart, color: Colors.white),
            onPressed: () => Get.find<ProductDetailsController>().goToCart(),
          ),
        ],
      ),
      body: GetBuilder<ProductDetailsController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: controller.product == null
              ? const SizedBox()
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Images
                      _buildImageGallery(controller),

                      // Product Info
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              controller.product!['name'] ?? '',
                              style: AppTextStyles.h2,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '\$${controller.product!['price']}',
                              style: AppTextStyles.price,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              controller.product!['description'] ?? '',
                              style: AppTextStyles.bodyMedium,
                            ),
                            const SizedBox(height: 24),

                            // Quantity Selector
                            Row(
                              children: [
                                Text(
                                  'Quantity:',
                                  style: AppTextStyles.bodyLarge,
                                ),
                                const SizedBox(width: 16),
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(color: AppColors.border),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.remove),
                                        onPressed: controller.decrementQuantity,
                                      ),
                                      Text(
                                        controller.quantity.toString(),
                                        style: AppTextStyles.bodyLarge.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.add),
                                        onPressed: controller.incrementQuantity,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Add to Cart Button
                            CustomButton(
                              text: 'Add to Cart',
                              onPressed: controller.addToCart,
                              isLoading: controller.addToCartStatus.isLoading,
                            ),

                            // Reviews Section
                            if (controller.reviews.isNotEmpty) ...[
                              const SizedBox(height: 32),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Reviews', style: AppTextStyles.h3),
                                  TextButton(
                                    onPressed: controller.goToReviews,
                                    child: Text('See All'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ...controller.reviews
                                  .take(3)
                                  .map((review) => _buildReviewItem(review)),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildImageGallery(ProductDetailsController controller) {
    List<String> images = [];
    if (controller.product!['images'] != null &&
        controller.product!['images'].isNotEmpty) {
      images = List<String>.from(
        jsonDecode(controller.product!['images'] as String),
      );
    }

    // String? imageUrl = images.isNotEmpty ? images.first : null;
    // String? image = imageUrl != null ? '${AppLink.baseUrl}$imageUrl' : null;
    // print("image $image");
    // print("images $images");

    return Column(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            height: 300,
            viewportFraction: 1.0,
            onPageChanged: (index, reason) {
              controller.onImageChanged(index);
            },
          ),
          items: images.map((image) {
            return Container(
              width: double.infinity,
              color: AppColors.surface,
              child: Image.network(
                '${AppLink.baseUrl}$image',
                fit: BoxFit.cover,
              ),
            );
          }).toList(),
        ),
        if (images.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: images.asMap().entries.map((entry) {
              return Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: controller.currentImageIndex == entry.key
                      ? AppColors.primary
                      : AppColors.border,
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildReviewItem(Map<String, dynamic> review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                review['user_name'] ?? 'Anonymous',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < (review['rating'] ?? 0)
                        ? Icons.star
                        : Icons.star_border,
                    size: 16,
                    color: Colors.amber,
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            review['comment'] ?? '',
            style: AppTextStyles.bodySmall,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
