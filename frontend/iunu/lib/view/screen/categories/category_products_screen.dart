import 'package:iunu/controller/cart/cart_controller.dart';
import 'package:iunu/controller/wishlist/wishlist_controller.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:iunu/view/widget/products/product_card.dart';
import 'package:iunu/view/widget/common/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CategoryProductsScreen extends StatelessWidget {
  const CategoryProductsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Get data from navigation arguments
    final categoryName = Get.arguments?['categoryName'] ?? 'Category';
    final products = Get.arguments?['products'] as List? ?? [];

    return Scaffold(
      backgroundColor: isDark ? AppColors.background : AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          categoryName,
          style: AppTextStyles.h3.copyWith(color: Colors.white),
        ),
      ),
      body: products.isEmpty
          ? EmptyState(
              title: 'No products found',
              message: 'No products in this category',
              icon: Icons.inventory_2_outlined,
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.7,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return GetBuilder<CartController>(
                  builder: (cartController) => GetBuilder<WishlistController>(
                    builder: (favoriteController) => ProductCard(
                      product: product,
                      onTap: () => Get.toNamed(
                        '/productDetails',
                        arguments: product,
                      ),
                      onAddToCart: () =>
                          cartController.addToCart(product['id'], 1),
                      showAddToCart: true,
                      showFavorite: true,
                      onFavorite: () =>
                          favoriteController.toggleWishlist(product['id']),
                      isFavorite:
                          favoriteController.isWishlist(product['id']),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
