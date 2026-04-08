import 'package:iunu/apilinks.dart';
import 'package:iunu/controller/cart/cart_controller.dart';
import 'package:iunu/controller/home/home_controller.dart';
import 'package:iunu/controller/wishlist/wishlist_controller.dart';
import 'package:iunu/core/class/handlingdataview.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:iunu/view/widget/products/product_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:carousel_slider/carousel_slider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      builder: (controller) =>
          // HandlingDataView(
          //   statusRequest: controller.statusRequest,
          //   widget:
          RefreshIndicator(
            onRefresh: controller.refresh,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Banners
                  SizedBox(height: 24),
                  _buildBanners(controller),
                  const SizedBox(height: 24),
                  // Categories
                  _buildCategories(controller),
                  const SizedBox(height: 24),
                  // Featured Products
                  _buildFeaturedProducts(controller),
                  const SizedBox(height: 24),
                ],
              ),
            ),
            // ),
          ),
    );
  }

  Widget _buildBanners(HomeController controller) {
    return Column(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            height: 180,
            autoPlay: true,
            enlargeCenterPage: true,
            viewportFraction: 0.9,
            onPageChanged: (index, reason) {
              controller.onBannerChanged(index);
            },
          ),
          items: controller.banners.map((banner) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: banner['image_url'] != null
                    ? DecorationImage(
                        image: NetworkImage(
                          '${AppLink.baseUrl}${banner['image_url']}',
                        ),
                        fit: BoxFit.cover,
                      )
                    : const DecorationImage(
                        image: AssetImage('assets/images/banner.png'),
                        fit: BoxFit.cover,
                      ),
                color: AppColors.surface,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCategories(HomeController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text('Categories', style: AppTextStyles.h3),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: controller.categories.length,
            itemBuilder: (context, index) {
              final category = controller.categories[index];
              return GestureDetector(
                onTap: () => controller.goToCategory(category['id']),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppColors.surface,
                  ),
                  width: 80,
                  margin: const EdgeInsets.only(right: 12),
                  child: Column(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Center(
                          child: Text(
                            category['icon'],
                            style: TextStyle(
                              fontSize: 24,
                              color: AppColors.accent,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        category['name'] ?? '',
                        style: AppTextStyles.bodySmall,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedProducts(HomeController controller) {
    final cartController = Get.find<CartController>();
    final wishlistController = Get.find<WishlistController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Featured Products', style: AppTextStyles.h3),
              TextButton(
                onPressed: () => Get.toNamed('/products'),
                child: Text(
                  'See All',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.7,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: controller.featuredProducts.length,
          itemBuilder: (context, index) {
            final product = controller.featuredProducts[index];
            return ProductCard(
              product: product,
              onTap: () => controller.goToProduct(product['id'], product),
              onAddToCart: () => cartController.addToCart(product['id'], 1),
              showAddToCart: true,
              onFavorite: () =>
                  wishlistController.toggleWishlist(product['id']),
              isFavorite: wishlistController.isWishlist(product['id']),
            );
          },
        ),
      ],
    );
  }
}
