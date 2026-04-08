import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:iunu/apilinks.dart';
import 'package:iunu/controller/wishlist/wishlist_controller.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final VoidCallback onTap;
  final VoidCallback? onAddToCart;
  final bool showAddToCart;
  final bool showFavorite;
  final bool showRating;
  final VoidCallback? onFavorite;
  final bool isFavorite;

  const ProductCard({
    Key? key,
    required this.product,
    required this.onTap,
    this.onAddToCart,
    this.showAddToCart = true,
    this.showFavorite = true,
    this.showRating = true,
    this.onFavorite,
    this.isFavorite = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String name = product['name'] ?? 'Product';
    String price = product['price']?.toString() ?? '0';
    List<String> images = [];

    if (product['images'] != null) {
      if (product['images'] is String) {
        // JSON string from API
        try {
          var decoded = jsonDecode(product['images']);
          if (decoded is List) {
            images = decoded.expand((e) {
              if (e is List) return e.map((i) => i.toString());
              return [e.toString()];
            }).toList();
          }
        } catch (_) {
          images = [];
        }
      } else if (product['images'] is List) {
        // List<dynamic> from API
        images = (product['images'] as List).expand((e) {
          if (e is List) return e.map((i) => i.toString());
          return [e.toString()];
        }).toList();
      }
    }

    // Get first image URL safely
    String? imageUrl = images.isNotEmpty
        ? images.first.replaceAll(RegExp(r'[\[\]"]'), '')
        : null;
    String? image = imageUrl != null ? '${AppLink.baseUrl}$imageUrl' : null;

    // List<String> images = [];
    // if (product['images'] != null && product['images'].isNotEmpty) {
    //   images = List<String>.from(jsonDecode(product['images']));
    // }

    // String? imageUrl = images.isNotEmpty ? images.first : null;
    // String? image = imageUrl != null ? '${AppLink.baseUrl}$imageUrl' : null;
    // print("image $image");
    // print("imageUrl $imageUrl");
    double? rating = double.tryParse(product['rating']?.toString() ?? '0');
    bool inStock = product['in_stock'] ?? true;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                    ),
                    child: imageUrl != null
                        ? ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(12),
                            ),
                            child: CachedNetworkImage(
                              imageUrl: image!,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primary,
                                ),
                              ),
                              errorWidget: (context, url, error) => Icon(
                                Icons.image_not_supported,
                                color: AppColors.textSecondary,
                                size: 40,
                              ),
                            ),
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
                    child: GetBuilder<WishlistController>(
                      builder: (controller) {
                        return InkWell(
                          onTap: onFavorite,
                          customBorder: CircleBorder(),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(
                                0.2,
                              ), // شفافية خفيفة
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              controller.isWishlist(product['id'])
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: controller.isWishlist(product['id'])
                                  ? Colors.redAccent
                                  : Colors.white,
                              size: 24,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  if (!inStock)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            'Out of Stock',
                            style: AppTextStyles.labelLarge.copyWith(
                              color: Colors.white,
                            ),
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
                    // Name
                    Row(
                      children: [
                        Text(
                          name,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        // const Spacer(),
                        // if (showFavorite)
                        //   IconButton(
                        //     icon: Icon(
                        //       isFavorite
                        //           ? Icons.favorite
                        //           : Icons.favorite_border,
                        //       color: isFavorite ? Colors.red : Colors.grey,
                        //     ),
                        //     onPressed: onFavorite,
                        //   ),
                      ],
                    ),
                    // Rating
                    if (rating != null && rating > 0)
                      Row(
                        children: [
                          Icon(Icons.star, size: 14, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            rating.toStringAsFixed(1),
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                    // Price and Add to Cart
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('\$$price', style: AppTextStyles.priceSmall),
                        if (showAddToCart && inStock && onAddToCart != null)
                          InkWell(
                            onTap: onAddToCart,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.add_shopping_cart,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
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
