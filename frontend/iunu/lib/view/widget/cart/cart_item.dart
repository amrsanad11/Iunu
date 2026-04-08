import 'dart:convert';

import 'package:iunu/apilinks.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class CartItem extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  const CartItem({
    Key? key,
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    String name = item['product_name'] ?? item['name'] ?? 'Product';
    String price = item['price']?.toString() ?? '0';
    int quantity = int.tryParse(item['quantity']?.toString() ?? '1') ?? 1;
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

    // List<String> images = [];
    // if (item['product_image'] != null && item['product_image'].isNotEmpty) {
    //   try {
    //     // Decode JSON safely
    //     final decoded = jsonDecode(item['product_image']);
    //     if (decoded is List) {
    //       images = List<String>.from(decoded);
    //     }
    //   } catch (e) {
    //     // Handle invalid JSON gracefully
    //     images = [];
    //     print('Invalid JSON in product_image: ${item['product_image']}');
    //   }
    // }

    String? productId = item['product_id'];

    double itemTotal = (double.tryParse(price) ?? 0) * quantity;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surface : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isDark ? AppColors.border : AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Product Image
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: isDark ? AppColors.background : AppColors.backgroundLight,
              borderRadius: BorderRadius.circular(8),
              image: imageUrl != null
                  ? DecorationImage(
                      image: NetworkImage('${AppLink.baseUrl}/upload$imageUrl'),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: imageUrl == null
                ? Icon(Icons.image,
                    color: isDark
                        ? AppColors.textSecondary
                        : AppColors.textSecondaryLight)
                : null,
          ),
          const SizedBox(width: 12),
          // Product Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.textPrimary
                              : AppColors.textPrimaryLight,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.delete_outline,
                        color: AppColors.error,
                        size: 20,
                      ),
                      onPressed: onRemove,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '\$$price each',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: isDark
                        ? AppColors.textSecondary
                        : AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Quantity Controls
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: isDark
                                ? AppColors.border
                                : AppColors.borderLight),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: onDecrement,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              child: Icon(
                                Icons.remove,
                                size: 16,
                                color: quantity > 1
                                    ? AppColors.textPrimary
                                    : (isDark
                                        ? AppColors.textSecondary
                                        : AppColors.textSecondaryLight),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              quantity.toString(),
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppColors.textPrimary
                                    : AppColors.textPrimaryLight,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: onIncrement,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              child: Icon(
                                Icons.add,
                                size: 16,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Item Total
                    Text(
                      '\$${itemTotal.toStringAsFixed(2)}',
                      style: AppTextStyles.priceSmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
