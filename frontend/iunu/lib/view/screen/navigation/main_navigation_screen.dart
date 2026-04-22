import 'package:iunu/controller/navigation/main_navigation_controller.dart';
import 'package:iunu/core/constant/routes.dart';
import 'package:iunu/core/theme/app_colors.dart';
import 'package:iunu/view/screen/cart/cart_screen.dart';
import 'package:iunu/view/screen/categories/categories_screen.dart';
import 'package:iunu/view/screen/home/home_screen.dart';
import 'package:iunu/view/screen/profile/profile_screen.dart';
import 'package:iunu/view/screen/wishlist/wishlist_screen.dart';
import 'package:iunu/view/widget/common/custom_drawer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MainNavigationScreen extends StatelessWidget {
  const MainNavigationScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MainNavigationController>(
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,

              children: [

                // CircleAvatar(
                //   radius: 18,
                //   backgroundImage: AssetImage('assets/images/amro.png'),
                //   backgroundColor: Colors.white,
                // ),
                // const SizedBox(width: 8),
                Text('𓂀',  style: TextStyle(
                  fontSize: 35),
                // style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Theme.of(context).brightness == Brightness.dark
                //       ? AppColors.surfaceLight
                //       : AppColors.surface,
                //   fontWeight: FontWeight.bold,
                // )
                ),
                const SizedBox(width: 8),
              ],
            ),

            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications),
                onPressed: () => Get.toNamed(AppRoutes.notifications),
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.surfaceLight
                    : AppColors.surface,
              ),
              // IconButton(
              //   icon: const Icon(Icons.shopping_cart),
              //   onPressed: () => Get.toNamed(AppRoutes.cart),
              // ),
              IconButton(
                icon: const Icon(Icons.search),
                onPressed: () => Get.toNamed(AppRoutes.search),
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.surfaceLight
                    : AppColors.surface,
              ),
            ],
          ),
          body: IndexedStack(
            index: controller.currentIndex,
            children: const [
              HomeScreen(),
              CategoriesScreen(),
              CartScreen(),
              WishlistScreen(),
              ProfileScreen(),
            ],
          ),
          drawer: CustomDrawer(),
          bottomNavigationBar: _buildBottomNavigationBar(controller),
        );
      },
    );
  }

  Widget _buildBottomNavigationBar(MainNavigationController controller) {
    return Builder(
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.surface
              : AppColors.surfaceLight,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: BottomNavigationBar(
            currentIndex: controller.currentIndex,
            onTap: controller.changeTab,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Theme.of(context).brightness == Brightness.dark
                ? AppColors.surface
                : AppColors.surfaceLight,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.textSecondary,
            showUnselectedLabels: true,
            elevation: 0,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.category_outlined),
                activeIcon: Icon(Icons.category),
                label: 'Categories',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.shopping_cart_outlined),
                activeIcon: Icon(Icons.shopping_cart),
                label: 'Cart',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.favorite_border),
                activeIcon: Icon(Icons.favorite),
                label: 'Wishlist',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
