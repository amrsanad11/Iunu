import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iunudash/controller/banners/banners_controller.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/class/handlingdataview.dart';
import 'package:iunudash/core/theme/app_colors.dart';
import 'package:iunudash/core/theme/app_text_styles.dart';
import 'package:iunudash/view/screen/banners/create_banner_screen.dart';
import 'package:iunudash/view/screen/banners/edit_banner_screen.dart';

class BannersScreen extends StatelessWidget {
  const BannersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Banners', style: AppTextStyles.bodyMedium),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Get.to(() => const CreateBannerScreen());
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Get.find<BannersController>().getBanners();
            },
          ),
        ],
      ),
      body: GetBuilder<BannersController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: controller.banners.isEmpty
              ? Center(
                  child: Text(
                    'No banners found',
                    style: AppTextStyles.bodyLarge,
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => controller.getBanners(),
                  child: ListView.builder(
                    itemCount: controller.banners.length,
                    itemBuilder: (context, index) {
                      var banner = controller.banners[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              height: 150,
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(12),
                                ),
                                color: AppColors.background,
                              ),
                              child: Icon(Icons.image,
                                  color: AppColors.primary, size: 80),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    banner['name'] ?? 'Banner',
                                    style: AppTextStyles.bodyLarge,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    banner['description'] ??
                                        'No description',
                                    style: AppTextStyles.bodySmall,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Chip(
                                        label: Text(
                                          banner['status'] ?? 'inactive',
                                          style: const TextStyle(
                                              color: Colors.white),
                                        ),
                                        backgroundColor:
                                            banner['status'] == 'active'
                                                ? Colors.green
                                                : Colors.grey,
                                      ),
                                      PopupMenuButton(
                                        itemBuilder: (context) => [
                                          PopupMenuItem(
                                            child: const Text('Edit'),
                                            onTap: () {
                                              Get.to(() => EditBannerScreen(banner: banner));
                                            },
                                          ),
                                          PopupMenuItem(
                                            child: const Text('Delete'),
                                            onTap: () => controller
                                                .deleteBanners(
                                                    banner['id']),
                                          ),
                                          PopupMenuItem(
                                            child: const Text('Activate'),
                                            onTap: () => controller
                                                .activateBanners(
                                                    banner['id'], {}),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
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
