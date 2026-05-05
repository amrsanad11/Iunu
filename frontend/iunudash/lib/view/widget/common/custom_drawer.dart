// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:iunudash/routes/apilinks.dart';
// // import 'package:iunudash/controller/navigation/main_navigation_controller.dart';
// // import 'package:iunudash/controller/profile/profile_controller.dart';
// import 'package:iunudash/core/constant/routes.dart';
// import 'package:iunudash/core/theme/app_colors.dart';
// import 'package:iunudash/core/theme/app_text_styles.dart';

// class CustomDrawer extends StatelessWidget {
//   const CustomDrawer({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     // Attempt to find controllers
//     ProfileController? profileController;
//     try {
//       profileController = Get.find<ProfileController>();
//     } catch (_) {}

//     final isDark = Theme.of(context).brightness == Brightness.dark;

//     return Drawer(
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.horizontal(right: Radius.circular(60)),
//         side: BorderSide(
//           color: isDark ? AppColors.border : AppColors.borderLight,
//           width: 1,
//         ),
//       ),
//       elevation: 16,
//       width: MediaQuery.of(context).size.width * 0.75,
//       backgroundColor: isDark ? AppColors.surface : AppColors.surfaceLight,
//       child: Column(
//         children: [
//           // Drawer Header
//           if (profileController != null)
//             GetBuilder<ProfileController>(
//               init: profileController,
//               builder: (controller) {
//                 final profile = controller.profile;
//                 final name = profile?['full_name'] ?? 'Guest';
//                 final email = profile?['email'] ?? 'Sign in to access features';
//                 final avatarUrl = profile?['avatar_url'];

//                 return 
//                 // Container(
//                 //   height: 220,
//                 //   padding: const EdgeInsets.symmetric(
//                 //     horizontal: 20,
//                 //     vertical: 24,
//                 //   ),
//                 //   decoration: const BoxDecoration(
//                 //     color: Colors.black,
//                 //     borderRadius: BorderRadius.only(
//                 //       topRight: Radius.circular(60),
//                 //     ),
//                 //   ),
//                 //   child: Stack(
//                 //     children: [
//                 //       /// subtle pattern (optional)
//                 //       Positioned.fill(
//                 //         child: Opacity(
//                 //           opacity: 0.04,
//                 //           child: Image.asset(
//                 //             'assets/images/watch.png', // optional
//                 //             fit: BoxFit.cover,
//                 //           ),
//                 //         ),
//                 //       ),

//                 //       Column(
//                 //         crossAxisAlignment: CrossAxisAlignment.start,
//                 //         children: [
//                 //           /// Avatar
//                 //           Container(
//                 //             padding: const EdgeInsets.all(2),
//                 //             decoration: BoxDecoration(
//                 //               shape: BoxShape.circle,
//                 //               border: Border.all(color: Colors.white, width: 1),
//                 //             ),
//                 //             child: CircleAvatar(
//                 //               radius: 28,
//                 //               backgroundColor: Colors.black,
//                 //               child: avatarUrl != null
//                 //                   ? ClipOval(
//                 //                       child: Image.network(
//                 //                         '${AppLink.baseUrl}$avatarUrl',
//                 //                         fit: BoxFit.cover,
//                 //                         width: 56,
//                 //                         height: 56,
//                 //                       ),
//                 //                     )
//                 //                   : const Icon(
//                 //                       Icons.person,
//                 //                       color: Colors.white,
//                 //                     ),
//                 //             ),
//                 //           ),

//                 //           const SizedBox(height: 16),

//                 //           /// Name
//                 //           Row(
//                 //             children: [
//                 //               Text(
//                 //                 name.toUpperCase(),
//                 //                 style: const TextStyle(
//                 //                   color: Colors.white,
//                 //                   fontSize: 16,
//                 //                   fontWeight: FontWeight.w600,
//                 //                   letterSpacing: 1.5,
//                 //                 ),
//                 //               ),
//                 //               const SizedBox(width: 6),
//                 //               const Text(
//                 //                 "                  𓂀",
//                 //                 style: TextStyle(
//                 //                   color: Colors.white,
//                 //                   fontSize: 20,
//                 //                   fontStyle: FontStyle.italic,
//                 //                   fontWeight: FontWeight.w600,
//                 //                   letterSpacing: 1.5,
//                 //                 ),
//                 //               ),
//                 //             ],
//                 //           ),

//                 //           const SizedBox(height: 6),

//                 //           /// Email
//                 //           Text(
//                 //             email,
//                 //             style: TextStyle(
//                 //               color: Colors.white.withOpacity(0.6),
//                 //               fontSize: 12,
//                 //             ),
//                 //           ),

//                 //           const Spacer(),

//                 //           /// Bottom line (premium touch)
//                 //           Container(
//                 //             height: 1,
//                 //             width: 60,
//                 //             color: Colors.white24,
//                 //           ),

//                 //           const SizedBox(height: 6),

//                 //           const Text(
//                 //             "ROYAL MEMBER",
//                 //             style: TextStyle(
//                 //               color: Colors.white54,
//                 //               fontSize: 10,
//                 //               letterSpacing: 2,
//                 //             ),
//                 //           ),
//                 //         ],
//                 //       ),
//                 //     ],
//                 //   ),
//                 // );
//                 UserAccountsDrawerHeader(
//                   decoration: BoxDecoration(
//                     // image: DecorationImage(
//                     //   image: AssetImage('assets/images/watch.png'),
//                     //   fit: BoxFit.cover,
//                     // ),
//                     color: isDark ? AppColors.background : AppColors.primary,
//                     border: Border(
//                       bottom: BorderSide(
//                         color: isDark ? AppColors.border : Colors.transparent,
//                       ),
//                     ),
//                   ),
//                   accountName: Column(
//                     children: [                      
//                       Text(
//                         name.toUpperCase(),                        
//                         style: AppTextStyles.h3.copyWith(
//                           color: isDark ? AppColors.primary : Colors.white,
//                           fontWeight: FontWeight.bold,
//                           letterSpacing: 1.5,
//                         ),
//                       ),       
//                       /// Divider
//                       Container(
//                         height: 1,
//                         width: 60,
//                         color: isDark ? AppColors.border : const Color.fromARGB(255, 255, 255, 255).withOpacity(0.5),
//                       ),
//                       // const SizedBox(height: 6),           
//                     ],
//                   ),

//                   accountEmail: Column(
//                     children: [
//                       // const SizedBox(height: 4),
//                       /// divider
//                       // Container(
//                       //   height: 1,
//                       //   width: 60,
//                       //   color: isDark ? const Color.fromARGB(255, 240, 230, 230) : const Color.fromARGB(255, 241, 239, 239),
//                       // ),
//                       // const SizedBox(height: 4),
//                       // /// email

//                       // Text(
//                       //   email,
//                       //   style: AppTextStyles.bodyMedium.copyWith(
//                       //     color: isDark
//                       //         ? AppColors.textSecondary
//                       //         : Colors.white.withOpacity(0.9),
//                       //   ),
//                       // ),
//                     ],
//                   ),
//                   // currentAccountPicture: CircleAvatar(
//                   //   backgroundColor:
//                   //       isDark ? AppColors.primary : Colors.white,
//                   //   child: avatarUrl != null
//                   //       ? ClipOval(
//                   //           child: Image.network(
//                   //             '${AppLink.baseUrl}$avatarUrl',
//                   //             width: 72,
//                   //             height: 72,
//                   //             fit: BoxFit.cover,
//                   //             errorBuilder: (_, __, ___) => Icon(
//                   //               Icons.person,
//                   //               size: 40,
//                   //               color: isDark
//                   //                   ? Colors.white
//                   //                   : AppColors.primary,
//                   //             ),
//                   //           ),
//                   //         )
//                   //       : Icon(
//                   //           Icons.person,
//                   //           size: 40,
//                   //           color: isDark
//                   //               ? Colors.white
//                   //               : AppColors.primary,
//                           // ),
//                   // ),
//                 );
//               },
//             ),

//           // Drawer Items
//           Expanded(
//             child: ListView(
//               padding: EdgeInsets.zero,
//               children: [
//                 _buildDrawerItem(
//                   context,
//                   icon: Icons.home_outlined,
//                   title: 'Home',
//                   onTap: () {
//                     Get.back();
//                     try {
//                       // Get.find<MainNavigationController>().changeTab(0);
//                     } catch (_) {
//                       Get.toNamed(AppRoutes.mainNavigation);
//                     }
//                   },
//                 ),
//                 _buildDrawerItem(
//                   context,
//                   icon: Icons.shopping_bag_outlined,
//                   title: 'My Orders',
//                   onTap: () {
//                     Get.back();
//                     Get.toNamed(AppRoutes.orders);
//                   },
//                 ),
//                 _buildDrawerItem(
//                   context,
//                   icon: Icons.favorite_border,
//                   title: 'Wishlist',
//                   onTap: () {
//                     Get.back();
//                     try {
//                       // Get.find<MainNavigationController>().changeTab(3);
//                     } catch (_) {
//                       Get.toNamed(AppRoutes.wishlist);
//                     }
//                   },
//                 ),
//                 const Divider(),
//                 _buildDrawerItem(
//                   context,
//                   icon: Icons.settings_outlined,
//                   title: 'Settings',
//                   onTap: () {
//                     Get.back();
//                     Get.toNamed(AppRoutes.settings);
//                   },
//                 ),
//                 _buildDrawerItem(
//                   context,
//                   icon: Icons.help_outline,
//                   title: 'Help & FAQ',
//                   onTap: () {
//                     Get.back();
//                     Get.toNamed(AppRoutes.help);
//                   },
//                 ),
//                 _buildDrawerItem(
//                   context,
//                   icon: Icons.info_outline,
//                   title: 'About Us',
//                   onTap: () {
//                     Get.back();
//                     Get.toNamed(AppRoutes.aboutus);
//                   },
//                 ),
//               ],
//             ),
//           ),

//           // Logout
//           if (profileController != null)
//             Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: InkWell(
//                 onTap: () {
//                   Get.back();
//                   profileController!.logout();
//                 },
//                 borderRadius: BorderRadius.circular(8),
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     vertical: 12,
//                     horizontal: 16,
//                   ),
//                   decoration: BoxDecoration(
//                     color: AppColors.error.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       const Icon(
//                         Icons.logout,
//                         color: AppColors.error,
//                         size: 20,
//                       ),
//                       const SizedBox(width: 8),
//                       Text(
//                         'Logout',
//                         style: AppTextStyles.bodyLarge.copyWith(
//                           color: AppColors.error,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           const SizedBox(height: 16),
//         ],
//       ),
//     );
//   }

//   Widget _buildDrawerItem(
//     BuildContext context, {
//     required IconData icon,
//     required String title,
//     required VoidCallback onTap,
//   }) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     return ListTile(
//       leading: Icon(
//         icon,
//         color: isDark ? AppColors.primary : AppColors.textSecondaryLight,
//       ),
//       title: Text(
//         title,
//         style: AppTextStyles.bodyMedium.copyWith(
//           fontWeight: FontWeight.w600,
//           color: isDark ? AppColors.textPrimary : AppColors.textPrimaryLight,
//         ),
//       ),
//       onTap: onTap,
//       trailing: Icon(
//         Icons.arrow_forward_ios,
//         size: 14,
//         color: isDark ? AppColors.textSecondary : AppColors.textSecondaryLight,
//       ),
//     );
//   }
// }
