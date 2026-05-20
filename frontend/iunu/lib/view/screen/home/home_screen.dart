import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:carousel_slider/carousel_slider.dart';

import 'package:iunu/apilinks.dart';
import 'package:iunu/controller/home/home_controller.dart';
import 'package:iunu/controller/cart/cart_controller.dart';
import 'package:iunu/controller/wishlist/wishlist_controller.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/core/theme/app_text_styles.dart';
import 'package:iunu/view/widget/products/product_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  // ✅ FIX image parsing (keep /images/images as-is)
  String getImagePath(dynamic image) {
    if (image == null) return "";

    try {
      // لو جاي String فيه JSON List
      if (image is String && image.startsWith('[')) {
        final decoded = jsonDecode(image);
        if (decoded is List && decoded.isNotEmpty) {
          return decoded[0]; // 👈 بدون أي تعديل على المسار
        }
      }

      // لو List طبيعي
      if (image is List && image.isNotEmpty) {
        return image[0];
      }

      // لو String عادي
      if (image is String) {
        return image;
      }
    } catch (_) {}

    return "";
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      builder: (controller) => RefreshIndicator(
        onRefresh: controller.refresh,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// 🔥 HEADER IMAGE
              Container(
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.55,
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.surfaceLight
                      : AppColors.surfaceLight,
                  // borderRadius: BorderRadius.circular(16),
                  image: DecorationImage(
                    image: controller.mainImageDataMap != null
                        ? NetworkImage(
                            '${AppLink.baseUrl}/${getImagePath(controller.mainImageDataMap!['image_url'])}',
                          )
                        : const AssetImage('assets/images/watch.png')
                            as ImageProvider,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              // const SizedBox(height: 24),
              const SizedBox(height: 2),

              /// 🔥 CATEGORIES
              _buildCategories(context, controller),

              const SizedBox(height: 20),

              /// 🔥 BANNERS
              _buildBanners(context, controller),

              const SizedBox(height: 24),

              /// 🔥 PRODUCTS
              _buildFeaturedProducts(context, controller),

              const SizedBox(height: 24),

              /// CATEGORIES but in one row
              _buildCategoriesOneRow(context, controller),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  // ================= BANNERS =================
  Widget _buildBanners(BuildContext context, HomeController controller) {
    final height = MediaQuery.of(context).size.width * 0.45;

    if (controller.banners.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        height: height,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/watch.png'),
            fit: BoxFit.cover,
          ),
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              const Color.fromARGB(255, 236, 235, 232).withOpacity(0.8),
              AppColors.secondary.withOpacity(0.6),
            ],
          ),
        ),
        // child: const Center(
        //   child: Text(
        //     'No Banners',
        //     // style: AppTextStyles.body,
        //   ),
        // ),
      );
    }

    if (controller.banners.length == 1) {
      return Container(
      );
    }

    return CarouselSlider(
      options: CarouselOptions(
        height: height,
        autoPlay: true,
        enlargeCenterPage: true,
        viewportFraction: 0.9,
      ),
      items: controller.banners.map((banner) {
        final path = getImagePath(banner['image_url']);

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              '${AppLink.baseUrl}$path',
              fit: BoxFit.cover,
              width: double.infinity,
              errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCategories(BuildContext context, HomeController controller) {
    int crossAxisCount = 4; // 👈 4 أعمدة = 3 أو 4 صفوف حسب العدد

    int itemCount = controller.categories.length + 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),

        /// 🔥 GRID
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: itemCount,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 3,
            mainAxisSpacing: 3,
            childAspectRatio: 0.8, // 👈 شكل الكارت
          ),
          itemBuilder: (context, index) {
            /// 🔥 SHOW ALL BUTTON
            if (index == controller.categories.length) {
              // show end message if no categories
              return Container();
            }

            final category = controller.categories[index];
            final path = getImagePath(category['image_url']);

            return InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => controller.goToCategory(category['id']),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.surfaceLight
                      : AppColors.surfaceLight,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    /// 🔥 IMAGE
                    Container(
                      height: 60,
                      width: 60,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          '${AppLink.baseUrl}$path',
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.image_not_supported),
                        ),
                      ),
                    ),

                    const SizedBox(height: 2),

                    /// 🔥 TEXT
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        category['name'] ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.labelSmall.copyWith(fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCategoriesOneRow(
    BuildContext context,
    HomeController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // const SizedBox(height: 8),

        /// 🔥 HORIZONTAL LIST (IMAGES ONLY)
        SizedBox(
          height: 140, // 👈 مناسب للصورة فقط
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: controller.categories.length,
            itemBuilder: (context, index) {
              final category = controller.categories[index];
              final path = getImagePath(category['image_url']);

              return Padding(
                padding: const EdgeInsets.only(right: 2),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => controller.goToCategory(category['id']),
                  child: Container(
                    width: 120,
                    decoration: BoxDecoration(
                      // borderRadius: BorderRadius.circular(20),
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.surfaceLight
                          : AppColors.surfaceLight,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        /// 🔥 IMAGE ONLY
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(
                              8,
                            ), // 👈 padding من كل الجهات
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.network(
                                '${AppLink.baseUrl}$path',
                                width: double.infinity,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Center(
                                  child: Icon(Icons.image_not_supported),
                                ),
                              ),
                            ),
                          ),
                        ),

                        /// 🔥 BOTTOM SPACING ONLY (no text)
                        const SizedBox(height: 6),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
  //   Widget _buildCategoriesOneRow(BuildContext context, HomeController controller) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       const SizedBox(height: 8),

  //       /// 🔥 HORIZONTAL LIST
  //       SizedBox(
  //         height: 160, // 👈 أكبر شوية عشان الشكل يبقى مريح
  //         child: ListView.builder(
  //           scrollDirection: Axis.horizontal,
  //           padding: const EdgeInsets.symmetric(horizontal: 12),
  //           itemCount: controller.categories.length,
  //           itemBuilder: (context, index) {
  //             final category = controller.categories[index];
  //             final path = getImagePath(category['image_url']);

  //             return Padding(
  //               padding: const EdgeInsets.only(right: 12),
  //               child: InkWell(
  //                 borderRadius: BorderRadius.circular(20),
  //                 onTap: () => controller.goToCategory(category['id']),
  //                 child: Container(
  //                   width: 110, // 👈 أكبر
  //                   decoration: BoxDecoration(
  //                     borderRadius: BorderRadius.circular(20),
  //                     color: Theme.of(context).brightness == Brightness.dark
  //                         ? AppColors.surface
  //                         : AppColors.surfaceLight,
  //                     border: Border.all(
  //                       color: Theme.of(context).brightness == Brightness.dark
  //                           ? Colors.white12
  //                           : Colors.black12,
  //                     ),
  //                     boxShadow: [
  //                       BoxShadow(
  //                         color: Colors.black.withOpacity(0.05),
  //                         blurRadius: 10,
  //                         offset: const Offset(0, 4),
  //                       ),
  //                     ],
  //                   ),
  //                   child: Column(
  //                     mainAxisAlignment: MainAxisAlignment.center,
  //                     children: [
  //                       /// 🔥 IMAGE BIGGER
  //                       Container(
  //                         height: 85,
  //                         width: 85,
  //                         decoration: BoxDecoration(
  //                           borderRadius: BorderRadius.circular(16),
  //                         ),
  //                         child: ClipRRect(
  //                           borderRadius: BorderRadius.circular(16),
  //                           child: Image.network(
  //                             '${AppLink.baseUrl}$path',
  //                             fit: BoxFit.contain,
  //                             errorBuilder: (_, __, ___) => const Icon(
  //                               Icons.image_not_supported,
  //                               size: 30,
  //                             ),
  //                           ),
  //                         ),
  //                       ),

  //                       const SizedBox(height: 10),

  //                       /// 🔥 TEXT
  //                       Padding(
  //                         padding: const EdgeInsets.symmetric(horizontal: 6),
  //                         child: Text(
  //                           category['name'] ?? '',
  //                           maxLines: 1,
  //                           overflow: TextOverflow.ellipsis,
  //                           textAlign: TextAlign.center,
  //                           style: TextStyle(
  //                             fontSize: 12,
  //                             fontWeight: FontWeight.w600,
  //                             color: Theme.of(context).brightness ==
  //                                     Brightness.dark
  //                                 ? Colors.white
  //                                 : Colors.black87,
  //                           ),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //             );
  //           },
  //         ),
  //       ),
  //     ],
  //   );
  // }

  //   Widget _buildShowAllButton(BuildContext context) {
  //   final isDark = Theme.of(context).brightness == Brightness.dark;

  //   return Padding(
  //     padding: const EdgeInsets.only(right: 10),
  //     child: InkWell(
  //       borderRadius: BorderRadius.circular(16),
  //       onTap: () {
  //         Get.toNamed('/categories');
  //       },
  //       child: SizedBox(
  //         width: 90,
  //         child: Column(
  //           mainAxisAlignment: MainAxisAlignment.center,
  //           children: [
  //             /// 🔥 ICON BOX
  //             Container(
  //               height: 65,
  //               width: 65,
  //               decoration: BoxDecoration(
  //                 borderRadius: BorderRadius.circular(16),
  //                 color: isDark ? Colors.white12 : Colors.black12,
  //                 border: Border.all(
  //                   color: isDark ? Colors.white24 : Colors.black26,
  //                 ),
  //               ),
  //               child: Icon(
  //                 Icons.arrow_forward_ios_rounded,
  //                 size: 20,
  //                 color: isDark ? Colors.white : Colors.black,
  //               ),
  //             ),

  //             const SizedBox(height: 6),

  //             /// 🔥 TEXT (Marketing but clean)
  //             Text(
  //               "Still here? 👀\nExplore more",
  //               textAlign: TextAlign.center,
  //               style: TextStyle(
  //                 fontSize: 10,
  //                 fontWeight: FontWeight.w500,
  //                 color: isDark ? Colors.white70 : Colors.black87,
  //                 height: 1.2,
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }
  // ================= CATEGORIES =================
  // Widget _buildCategories(BuildContext context, HomeController controller) {
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(horizontal: 12),
  //     child: LayoutBuilder(
  //       builder: (context, constraints) {
  //         final width = constraints.maxWidth;

  //         int crossAxisCount;
  //         double ratio;

  //         if (width > 1000) {
  //           crossAxisCount = 6;
  //           ratio = 0.9;
  //         } else if (width > 600) {
  //           crossAxisCount = 4;
  //           ratio = 0.85;
  //         } else {
  //           crossAxisCount = 2;
  //           ratio = 0.9;
  //         }

  //         return GridView.builder(
  //           shrinkWrap: true,
  //           physics: const NeverScrollableScrollPhysics(),
  //           itemCount: controller.categories.length,
  //           gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
  //             crossAxisCount: crossAxisCount,
  //             crossAxisSpacing: 12,
  //             mainAxisSpacing: 12,
  //             childAspectRatio: ratio,
  //           ),
  //           itemBuilder: (context, index) {
  //             final category = controller.categories[index];
  //             final path = getImagePath(category['image_url']);

  //             return InkWell(
  //               borderRadius: BorderRadius.circular(18),
  //               onTap: () => controller.goToCategory(category['id']),
  //               child: Container(
  //                 decoration: BoxDecoration(
  //                   borderRadius: BorderRadius.circular(18),
  //                   color: Theme.of(context).brightness == Brightness.dark
  //                       ? AppColors.surface
  //                       : AppColors.surfaceLight,
  //                 ),
  //                 child: Column(
  //                   children: [
  //                     Expanded(
  //                       child: ClipRRect(
  //                         borderRadius: const BorderRadius.vertical(
  //                           top: Radius.circular(18),
  //                         ),
  //                         child: Image.network(
  //                           '${AppLink.baseUrl}$path',
  //                           width: double.infinity,
  //                           fit: BoxFit.fill,
  //                           loadingBuilder: (c, child, progress) {
  //                             if (progress == null) return child;
  //                             return const Center(
  //                               child: CircularProgressIndicator(
  //                                 strokeWidth: 2,
  //                               ),
  //                             );
  //                           },
  //                           errorBuilder: (_, __, ___) =>
  //                               const Icon(Icons.image_not_supported),
  //                         ),
  //                       ),
  //                     ),
  //                     Padding(
  //                       padding: const EdgeInsets.all(8),
  //                       child: Text(
  //                         category['name'] ?? '',
  //                         maxLines: 2,
  //                         overflow: TextOverflow.ellipsis,
  //                         textAlign: TextAlign.center,
  //                         style: AppTextStyles.labelSmall,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             );
  //           },
  //         );
  //       },
  //     ),
  //   );
  // }

  // ================= PRODUCTS =================
  Widget _buildFeaturedProducts(
    BuildContext context,
    HomeController controller,
  ) {
    final cart = Get.find<CartController>();
    final wishlist = Get.find<WishlistController>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            // mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'New in Store',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : Colors.black87,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 300,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: controller.featuredProducts.length,
            itemBuilder: (context, index) {
              final product = controller.featuredProducts[index];

              return SizedBox(
                width: MediaQuery.of(context).size.width * 0.45,
                child: ProductCard(
                  product: product,
                  onTap: () => controller.goToProduct(product['id'], product),
                  onAddToCart: () => cart.addToCart(product['id'], 1),
                  onFavorite: () => wishlist.toggleWishlist(product['id']),
                  isFavorite: wishlist.isWishlist(product['id']),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),

        /// 🔥 SHOW ALL BUTTON
        _buildShowAllButton(context),
      ],
    );
  }
}

Widget _buildShowAllButton(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        Get.toNamed('/products'); // 👈 عدّل الراوت لو مختلف
      },
      child: Container(
        width: 100,
        height: 50,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: isDark ? Colors.white12 : Colors.black12,
          border: Border.all(color: isDark ? Colors.white24 : Colors.black26),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon(
            //   Icons.arrow_forward_ios_rounded,
            //   size: 16,
            //   color: isDark ? Colors.white : Colors.black87,
            // ),
            // const SizedBox(width: 8),
            Text(
              'Shop Now',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// import 'package:iunu/apilinks.dart';
// import 'package:iunu/controller/cart/cart_controller.dart';
// import 'package:iunu/controller/home/home_controller.dart';
// import 'package:iunu/controller/wishlist/wishlist_controller.dart';
// import 'package:iunu/core/class/handlingdataview.dart';
// import 'package:iunu/core/constant/routes.dart';
// import 'package:iunu/core/theme/app_colors.dart';
// import 'package:iunu/core/theme/app_text_styles.dart';
// import 'package:iunu/view/widget/products/product_card.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:carousel_slider/carousel_slider.dart';
// import 'dart:convert';

// class HomeScreen extends StatelessWidget {
//   const HomeScreen({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return GetBuilder<HomeController>(
//       builder: (controller) => RefreshIndicator(
//         onRefresh: controller.refresh,
//         child: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Welcom Video for MY App
//               Container(
//                 width: double.infinity,
//                 height: 400,
//                 decoration: BoxDecoration(
//                   image: DecorationImage(
//                     image: AssetImage('assets/images/mainlogo.png'),
//                     fit: BoxFit.contain,
//                   ),
//                 ),
//               ),


//               const SizedBox(height: 24),

//               // Banners
//               SizedBox(height: 24),
//               _buildBanners(context, controller),
//               // const SizedBox(height: 0),
//               const SizedBox(height: 24),
//               // Categories
//               _buildCategories(controller),
//               const SizedBox(height: 16),
//               // Featured Products
//               _buildFeaturedProducts(controller),
//               const SizedBox(height: 24),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildBanners(BuildContext? context, HomeController controller) {
//     return Column(
//       children: [
//         const SizedBox(height: 12),
//         if (controller.banners.isEmpty)
//           // Default Banner
//           Container(
//             margin: const EdgeInsets.symmetric(horizontal: 16),
//             height: 200,
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(16),
//               gradient: LinearGradient(
//                 colors: [
//                   AppColors.primary.withOpacity(0.8),
//                   AppColors.secondary.withOpacity(0.6),
//                 ],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: AppColors.primary.withOpacity(0.3),
//                   blurRadius: 12,
//                   offset: const Offset(0, 6),
//                 ),
//               ],
//             ),
//             child: Stack(
//               children: [
//                 Positioned(
//                   right: -30,
//                   top: -30,
//                   child: Container(
//                     width: 150,
//                     height: 150,
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       color: Colors.white.withOpacity(0.1),
//                     ),
//                   ),
//                 ),
//                 Positioned(
//                   left: -20,
//                   bottom: -40,
//                   child: Container(
//                     width: 120,
//                     height: 120,
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       color: Colors.white.withOpacity(0.05),
//                     ),
//                   ),
//                 ),
//                 Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(
//                         Icons.local_offer,
//                         size: 48,
//                         color: Colors.white.withOpacity(0.9),
//                       ),
//                       const SizedBox(height: 12),
//                       Text(
//                         'Special Offers',
//                         style: AppTextStyles.h3.copyWith(color: Colors.white),
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         'Check out our latest deals',
//                         style: AppTextStyles.bodyMedium.copyWith(
//                           color: Colors.white.withOpacity(0.8),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           )
//         else
//           CarouselSlider(
//             options: CarouselOptions(
//               height: 200,
//               autoPlay: true,
//               autoPlayInterval: const Duration(seconds: 4),
//               autoPlayAnimationDuration: const Duration(milliseconds: 800),
//               autoPlayCurve: Curves.fastOutSlowIn,
//               enlargeCenterPage: true,
//               viewportFraction: 0.9,
//               onPageChanged: (index, reason) {
//                 controller.onBannerChanged(index);
//               },
//             ),
//             items: controller.banners.map((banner) {
//               return Container(
//                 margin: const EdgeInsets.symmetric(horizontal: 5),
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(16),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.2),
//                       blurRadius: 12,
//                       offset: const Offset(0, 6),
//                     ),
//                   ],
//                 ),
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(16),
//                   child: Stack(
//                     children: [
//                       Container(
//                         decoration: BoxDecoration(
//                           image: banner['image_url'] != null
//                               ? DecorationImage(
//                                   image: NetworkImage(
//                                     '${AppLink.baseUrl}/upload${banner['image_url']}',
//                                   ),
//                                   fit: BoxFit.cover,
//                                 )
//                               : DecorationImage(
//                                   image: const AssetImage(
//                                     'assets/images/banner.png',
//                                   ),
//                                   fit: BoxFit.cover,
//                                 ),
//                         ),
//                       ),
//                       Container(
//                         decoration: BoxDecoration(
//                           gradient: LinearGradient(
//                             begin: Alignment.topCenter,
//                             end: Alignment.bottomCenter,
//                             colors: [
//                               Colors.transparent,
//                               Colors.black.withOpacity(0.3),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             }).toList(),
//           ),
//       ],
//     );
//   }

//   String getImagePath(dynamic image) {
//     if (image == null) return "";

//     // ✅ لو String جاي على شكل JSON list
//     if (image is String && image.startsWith('[')) {
//       try {
//         final decoded = jsonDecode(image);
//         if (decoded is List && decoded.isNotEmpty) {
//           return decoded[0];
//         }
//       } catch (e) {
//         return "";
//       }
//     }

//     // ✅ لو List طبيعي
//     if (image is List && image.isNotEmpty) {
//       return image[0];
//     }

//     // ✅ لو String عادي
//     if (image is String) {
//       return image;
//     }

//     return "";
//   }

//   Widget _buildCategories(HomeController controller) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 12),
//       child: LayoutBuilder(
//         builder: (context, constraints) {
//           double width = constraints.maxWidth;

//           // ✅ تحديد عدد الأعمدة حسب الشاشة
//           int crossAxisCount = width > 900
//               ? 6
//               : width > 600
//               ? 4
//               : 3;

//           return GridView.builder(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: controller.categories.length,
//             gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: crossAxisCount,
//               crossAxisSpacing: 12,
//               mainAxisSpacing: 12,
//               childAspectRatio: 0.85, // ✅ شكل الكارد
//             ),
//             itemBuilder: (context, index) {
//               final category = controller.categories[index];

//               String path = getImagePath(category['image_url']);

//               return GestureDetector(
//                 onTap: () => controller.goToCategory(category['id']),
//                 child: Container(
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(18),
//                     color: Theme.of(context).brightness == Brightness.dark
//                         ? AppColors.surface
//                         : AppColors.surfaceLight,
//                     border: Border.all(
//                       color: Theme.of(context).brightness == Brightness.dark
//                           ? AppColors.border
//                           : AppColors.borderLight,
//                     ),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.05),
//                         blurRadius: 10,
//                         offset: const Offset(0, 4),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     children: [
//                       // ✅ صورة responsive
//                       Expanded(
//                         child: ClipRRect(
//                           borderRadius: const BorderRadius.vertical(
//                             top: Radius.circular(18),
//                           ),
//                           child: Image.network(
//                             '${AppLink.baseUrl}$path',
//                             width: double.infinity,
//                             fit: BoxFit.cover,
//                             errorBuilder: (context, error, stackTrace) {
//                               return const Center(
//                                 child: Icon(
//                                   Icons.image_not_supported,
//                                   size: 30,
//                                 ),
//                               );
//                             },
//                           ),
//                         ),
//                       ),

//                       // ✅ اسم الكاتيجوري
//                       Padding(
//                         padding: const EdgeInsets.all(8),
//                         child: Text(
//                           category['name'] ?? '',
//                           maxLines: 2,
//                           overflow: TextOverflow.ellipsis,
//                           textAlign: TextAlign.center,
//                           style: AppTextStyles.labelSmall.copyWith(
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }


//   Widget _buildFeaturedProducts(HomeController controller) {
//     final cartController = Get.find<CartController>();
//     final wishlistController = Get.find<WishlistController>();
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Featured Products',
//                 style: AppTextStyles.h3.copyWith(
//                   color: Theme.of(Get.context!).brightness == Brightness.dark
//                       ? AppColors.textPrimary
//                       : AppColors.textPrimaryLight,
//                 ),
//               ),
//               TextButton(
//                 onPressed: () => Get.toNamed('/products'),
//                 child: Text(
//                   'See All',
//                   style: AppTextStyles.bodyMedium.copyWith(
//                     color: AppColors.primary,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 12),
//         SizedBox(
//           height: 280,
//           child: ListView.builder(
//             scrollDirection: Axis.horizontal,
//             padding: const EdgeInsets.symmetric(horizontal: 16),
//             itemCount: controller.featuredProducts.length,
//             itemBuilder: (context, index) {
//               final product = controller.featuredProducts[index];
//               return Padding(
//                 padding: const EdgeInsets.only(right: 12),
//                 child: SizedBox(
//                   width: 190,
//                   child: ProductCard(
//                     product: product,
//                     onTap: () => controller.goToProduct(product['id'], product),
//                     onAddToCart: () =>
//                         cartController.addToCart(product['id'], 1),
//                     showAddToCart: true,
//                     onFavorite: () =>
//                         wishlistController.toggleWishlist(product['id']),
//                     isFavorite: wishlistController.isWishlist(product['id']),
//                   ),
//                 ),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }
// }

