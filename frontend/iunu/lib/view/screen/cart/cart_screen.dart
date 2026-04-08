import 'package:iunu/controller/cart/cart_controller.dart';
import 'package:iunu/core/class/handlingdataview.dart';
import 'package:iunu/core/constant/routes.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/view/widget/cart/cart_item.dart';
import 'package:iunu/view/widget/cart/cart_summary.dart';
import 'package:iunu/view/widget/common/custom_button.dart';
import 'package:iunu/view/widget/common/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CartController>(
      builder: (controller) =>
          // HandlingDataView(
          //   statusRequest: controller.statusRequest,
          //   widget:
          controller.cartItems.isEmpty
          ? EmptyState(
              title: 'Your cart is empty',
              message: 'Add some products to get started',
              icon: Icons.shopping_cart_outlined,
              actionText: 'Start Shopping',
              onAction: () => Get.offAllNamed(AppRoutes.mainNavigation),
            )
          : Column(
              children: [
                // Cart Items List
                Expanded(
                  child:
                      // RefreshIndicator(
                      //   onRefresh: controller.refresh,
                      //   child:
                      ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: controller.cartItems.length,
                        itemBuilder: (context, index) {
                          final item = controller.cartItems[index];
                          return CartItem(
                            item: item,
                            onIncrement: () => controller.incrementQuantity(
                              item['product_id'],
                            ),
                            onDecrement: () => controller.decrementQuantity(
                              item['product_id'],
                            ),
                            onRemove: () =>
                                controller.removeItem(item['product_id']),
                          );
                        },
                      ),
                  // ),
                ),

                // Cart Summary and Checkout Button
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Column(
                      children: [
                        CartSummary(
                          subtotal: controller.cartdata['subtotal'].toString(),
                          tax: controller.cartdata['tax'].toString(),
                          shipping: controller.cartdata['shipping'].toString(),
                          total: controller.cartdata['total'].toString(),
                        ),
                        const SizedBox(height: 16),
                        CustomButton(
                          text: 'Proceed to Checkout',
                          onPressed: controller.goToCheckout,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
      // ),
    );
  }
}
