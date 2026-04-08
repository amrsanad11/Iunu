import 'package:iunu/controller/cart/cart_controller.dart';
import 'package:iunu/controller/products/products_controller.dart';
import 'package:iunu/controller/wishlist/wishlist_controller.dart';
import 'package:iunu/core/class/handlingdataview.dart';
import 'package:iunu/core/constant/routes.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:iunu/view/widget/products/product_card.dart';
import 'package:iunu/view/widget/common/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductsListScreen extends StatelessWidget {
  const ProductsListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var cartController = Get.find<CartController>();
    var favoriteController = Get.find<WishlistController>();
    return Scaffold(

      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.background
          : AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          'Products',
          style: AppTextStyles.h3.copyWith(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () => Get.toNamed(AppRoutes.search),
          ),
          IconButton(
            icon: const Icon(Icons.filter_list, color: Colors.white),
            onPressed: () => _showFilterDialog(context),
          ),
        ],
      ),
      body: GetBuilder<ProductsController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: controller.products.isEmpty
              ? EmptyState(
                  title: 'No products found',
                  message: 'Try adjusting your filters',
                  icon: Icons.inventory_2_outlined,
                )
              :
                // RefreshIndicator(
                //     onRefresh: controller.refresh,
                //     child:
                GridView.builder(
                  controller: controller.scrollController,
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.7,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount:
                      controller.products.length + (controller.hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == controller.products.length) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final product = controller.products[index];
                    return ProductCard(
                      product: product,
                      onTap: () =>
                          controller.goToProductDetails(product['id'], product),
                      onAddToCart: () =>
                          cartController.addToCart(product['id'], 1),
                      showAddToCart: true,
                      showFavorite: true,
                      onFavorite: () =>
                          favoriteController.toggleWishlist(product['id']),
                      isFavorite: favoriteController.isWishlist(product['id']),
                    );
                  },
                ),
        ),
      ),
      // ),
    );
  }

  void _showFilterDialog(BuildContext context) {
    final controller = Get.find<ProductsController>();

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Filter Products', style: AppTextStyles.h3),
            const SizedBox(height: 24),
            Text('Price Range', style: AppTextStyles.bodyLarge),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Min Price',
                      prefixText: '\$',
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      // Store value temporarily
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Max Price',
                      prefixText: '\$',
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      // Store value temporarily
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      controller.clearFilters();
                      Navigator.pop(context);
                    },
                    child: const Text('Clear'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // Apply filters
                      Navigator.pop(context);
                    },
                    child: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
