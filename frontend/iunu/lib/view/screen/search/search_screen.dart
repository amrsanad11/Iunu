import 'package:iunu/controller/cart/cart_controller.dart';
import 'package:iunu/controller/search/search_controller.dart';
import 'package:iunu/controller/wishlist/wishlist_controller.dart';
import 'package:iunu/core/class/handlingdataview.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:iunu/view/widget/products/product_card.dart';
import 'package:iunu/view/widget/common/empty_state.dart';
import 'package:dartz/dartz.dart' as StatusRequest;
import 'package:flutter/material.dart' hide SearchController;
import 'package:get/get.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.background
          : AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: GetBuilder<SearchController>(
          builder: (controller) => TextField(
            controller: controller.searchTextController,
            autofocus: true,
            style: TextStyle(color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.textPrimary
                : AppColors.textPrimaryLight),
            decoration: InputDecoration(
              hintText: 'Search products...',
              hintStyle: TextStyle(color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.textSecondary
                  : AppColors.textSecondaryLight),
              border: InputBorder.none,
              suffixIcon: controller.searchTextController.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.clear, color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.textSecondary
                          : AppColors.textSecondaryLight),
                      onPressed: controller.clearSearch,
                    )
                  : null,
            ),
            onChanged: controller.onSearchChanged,
            onSubmitted: controller.onSearchSubmitted,
          ),
        ),
      ),
      body: GetBuilder<SearchController>(
        builder: (controller) {
          // Show suggestions
          if (controller.suggestions.isNotEmpty) {
            return _buildSuggestions(controller);
          }

          // Show search results
          if (controller.statusRequest != StatusRequest.none) {
            return HandlingDataView(
              statusRequest: controller.statusRequest,
              widget: controller.searchResults.isEmpty
                  ? EmptyState(
                      title: 'No results found',
                      message: 'Try searching with different keywords',
                      icon: Icons.search_off,
                    )
                  : GridView.builder(
                      controller: controller.scrollController,
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.7,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                      itemCount:
                          controller.searchResults.length +
                          (controller.hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == controller.searchResults.length) {
                          return const Center(child: Text('No more results'));
                        }

                        final product = controller.searchResults[index];
                        final cartcontroller = Get.find<CartController>();
                        final favoritecontroller =
                            Get.find<WishlistController>();
                        return ProductCard(
                          product: product,
                          onTap: () => controller.goToProduct(product['id']),
                          // onFavoriteTap: () => controller.toggleFavorite(product['id']),
                          onFavorite: () =>
                              favoritecontroller.toggleWishlist(product['id']),
                          showAddToCart: true,
                          showFavorite: true,
                          showRating: true,
                          isFavorite: favoritecontroller.isWishlist(
                            product['id'],
                          ),
                          onAddToCart: () =>
                              cartcontroller.addToCart(product['id'], 1),
                        );
                      },
                    ),
            );
          }

          // Show initial state
          return _buildInitialState(context);
        },
      ),
    );
  }

  Widget _buildSuggestions(SearchController controller) {
    return ListView.builder(
      itemCount: controller.suggestions.length,
      itemBuilder: (context, index) {
        var suggestion =
            controller.suggestions[index] as String; // cast to String
        return ListTile(
          leading: Icon(
            Icons.search,
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.textSecondary
                : AppColors.textSecondaryLight,
          ),
          title: Text(
            suggestion,
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.textPrimary
                  : AppColors.textPrimaryLight,
            ),
          ),
          onTap: () => controller.selectSuggestion(suggestion),
        );
      },
    );
  }

  Widget _buildInitialState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search,
            size: 80,
            color: AppColors.getTextSecondaryColor(context).withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Search for products',
            style: AppTextStyles.h3.copyWith(
              color: AppColors.getTextPrimaryColor(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Enter keywords to find what you\'re looking for',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.getTextSecondaryColor(context),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
