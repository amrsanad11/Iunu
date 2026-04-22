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
    String? image = imageUrl != null
        ? '${AppLink.baseUrl}/upload$imageUrl'
        : null;
    // print("image $image");
    // print("imageUrl $imageUrl");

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
        padding: const EdgeInsets.all(8),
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
            // Product Image
            Expanded(
              flex: 2,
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
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? AppColors.textSecondary
                                    : AppColors.textSecondaryLight,
                                size: 40,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.image,
                            color: Theme.of(context).brightness == Brightness.dark
                                ? AppColors.textSecondary
                                : AppColors.textSecondaryLight,
                            size: 40,
                          ),
                  ),
                  Positioned(
                    bottom: 6,
                    // top: 8,
                    right: 6,
                    child: GetBuilder<WishlistController>(
                      builder: (controller) {
                        return InkWell(
                          onTap: onFavorite,
                          customBorder: CircleBorder(),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Theme.of(context).brightness == Brightness.dark
                                  ? Colors.white.withOpacity(0.2)
                                  : Colors.black.withOpacity(0.1),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Theme.of(context).brightness == Brightness.dark
                                      ? Colors.black.withOpacity(0.05)
                                      : Colors.black.withOpacity(0.1),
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
                                  : (Theme.of(context).brightness == Brightness.dark
                                      ? Colors.white
                                      : Colors.black),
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
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.black.withOpacity(0.5)
                              : Colors.white.withOpacity(0.7),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            'Out of Stock',
                            style: AppTextStyles.labelLarge.copyWith(
                              color: Theme.of(context).brightness == Brightness.dark
                                  ? Colors.white
                                  : Colors.black,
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
                    // Row(
                    //   children: [
                        Text(
                          name,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).brightness == Brightness.dark
                                ? AppColors.textPrimary
                                : AppColors.textPrimaryLight,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                    //   ],
                    // ),
                    // Rating
                    if (rating != null && rating > 0)
                      Row(
                        children: [
                          Icon(Icons.star, size: 14, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            rating.toStringAsFixed(1),
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Theme.of(context).brightness == Brightness.dark
                                  ? AppColors.textSecondary
                                  : AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                    // Price and Add to Cart
                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Text(
                        //   product['short_description'] ?? '',
                        //   style: AppTextStyles.bodySmall,
                        //   maxLines: 2,
                        //   overflow: TextOverflow.ellipsis
                        // ),
                        // SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              '\$$price',
                              // style: AppTextStyles.priceSmall,
                              style: AppTextStyles.bodyLarge.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? Colors.white
                                    : Colors.black,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        if (showAddToCart && inStock && onAddToCart != null)
                          InkWell(
                            onTap: onAddToCart,
                            child: Container(
                              width: 200,
                              // height: 24,
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? AppColors.surface
                                    : AppColors.primary,
                                borderRadius: BorderRadius.circular(8),
                                border: Theme.of(context).brightness == Brightness.dark
                                    ? Border.all(color: AppColors.primary, width: 1)
                                    : null,
                              ),
                              child: Text(
                                'Add to Cart',
                                style: AppTextStyles.labelMedium.copyWith(
                                  color: Theme.of(context).brightness == Brightness.dark
                                      ? AppColors.primary
                                      : Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              // Icon(
                              //   Icons.add_shopping_cart,
                              //   size: 16,
                              //   color: Colors.white,
                              // ),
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
