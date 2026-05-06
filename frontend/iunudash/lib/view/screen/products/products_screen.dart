import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iunudash/controller/products/products_controller.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/class/handlingdataview.dart';
import 'package:iunudash/core/theme/app_colors.dart';
import 'package:iunudash/core/theme/app_text_styles.dart';
import 'package:iunudash/view/screen/products/create_product_screen.dart';
import 'package:iunudash/view/screen/products/edit_product_screen.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Products', style: AppTextStyles.bodyMedium),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Get.to(() => const CreateProductScreen());
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Get.find<ProductsController>().getProducts();
            },
          ),
        ],
      ),
      body: GetBuilder<ProductsController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: controller.products.isEmpty
              ? Center(
                  child: Text(
                    'No products found',
                    style: AppTextStyles.bodyLarge,
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => controller.getProducts(),
                  child: ListView.builder(
                    itemCount: controller.products.length,
                    itemBuilder: (context, index) {
                      var product = controller.products[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: ListTile(
                          leading: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: AppColors.background,
                            ),
                            child: Icon(Icons.shopping_bag,
                                color: AppColors.primary),
                          ),
                          title: Text(
                            product['name'] ?? 'Product',
                            style: TextStyle(color: AppColors.background),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            'Price: \$${product['price'] ?? 0}',
                            style: AppTextStyles.bodySmall,
                          ),
                          trailing: PopupMenuButton(
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                child: const Text('Edit'),
                                onTap: () {
                                  Get.to(() => EditProductScreen(product: product));
                                },
                              ),
                              PopupMenuItem(
                                child: const Text('Delete'),
                                onTap: () => controller
                                    .deleteProduct(product['id']),
                              ),
                              PopupMenuItem(
                                child: const Text('Approve'),
                                onTap: () => controller
                                    .productApprove(product['id']),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ),
    );
  }
}
