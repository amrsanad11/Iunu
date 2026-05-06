import 'package:flutter/material.dart';
import 'package:iunudash/binding/auth/auth_binding.dart';
import 'package:iunudash/binding/banners/banners_binding.dart';
import 'package:iunudash/binding/categories/categories_binding.dart';
import 'package:iunudash/binding/dashboards/dashboards_binding.dart';
import 'package:iunudash/binding/home/home_binding.dart';
import 'package:iunudash/binding/onboarding/onboarding_binding.dart';
import 'package:iunudash/binding/order/orders_binding.dart';
import 'package:iunudash/binding/payout/payout_binding.dart';
import 'package:iunudash/binding/products/products_binding.dart';
import 'package:iunudash/binding/profile/profile_binding.dart';
import 'package:iunudash/binding/review/reviews_binding.dart';
import 'package:iunudash/binding/users/users_binding.dart';
import 'package:iunudash/core/constant/routes.dart';
import 'package:get/get.dart';
import 'package:iunudash/view/screen/auth/forget_password_screen.dart';
import 'package:iunudash/view/screen/auth/login_screen.dart';
import 'package:iunudash/view/screen/auth/register_screen.dart';
import 'package:iunudash/view/screen/auth/reset_password_screen.dart';
import 'package:iunudash/view/screen/auth/success_reset_password_screen.dart';
import 'package:iunudash/view/screen/auth/success_signup_screen.dart';
import 'package:iunudash/view/screen/auth/verify_code_screen.dart';
import 'package:iunudash/view/screen/banners/banners_screen.dart';
import 'package:iunudash/view/screen/categories/categories_screen.dart';
import 'package:iunudash/view/screen/dashboards/dashboards_screen.dart';
import 'package:iunudash/view/screen/home/home_screen.dart';
import 'package:iunudash/view/screen/onboarding/onboarding_screen.dart';
import 'package:iunudash/view/screen/order/orders_screen.dart';
import 'package:iunudash/view/screen/payout/payout_screen.dart';
import 'package:iunudash/view/screen/products/products_screen.dart';
import 'package:iunudash/view/screen/profile/profile_screen.dart';
import 'package:iunudash/view/screen/review/reviews_screen.dart';
import 'package:iunudash/view/screen/users/users_screen.dart';
import 'package:iunudash/view/screen/users/create_user_screen.dart';
import 'package:iunudash/view/screen/users/edit_user_screen.dart';
import 'package:iunudash/view/screen/banners/create_banner_screen.dart';
import 'package:iunudash/view/screen/banners/edit_banner_screen.dart';
import 'package:iunudash/view/screen/categories/create_category_screen.dart';
import 'package:iunudash/view/screen/categories/edit_category_screen.dart';
import 'package:iunudash/view/screen/products/create_product_screen.dart';
import 'package:iunudash/view/screen/products/edit_product_screen.dart';
import 'package:iunudash/view/screen/order/order_status_screen.dart';
 
final AppPages = [
  
  GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingScreen(),
      binding: OnboardingBinding(),
  ),
  GetPage(
    name: AppRoutes.login,
    page: () => const LoginScreen(),
    binding: LoginBinding(),
  ),
  GetPage(
    name: AppRoutes.register,
    page: () => const RegisterScreen(),
    binding: RegisterBinding(),
  ),
  GetPage(
    name: AppRoutes.successsignup,
    page: () => const SuccessSignupScreen(),
  ),
  GetPage(
    name: AppRoutes.verifycode,
    page: () => const VerifyCodeScreen(),
    binding: VerifyCodeBinding(),
  ),
  GetPage(
    name: AppRoutes.verifycodesignup,
    page: () => const VerifyCodeScreen(),
    binding: VerifyCodeBinding(),
  ),
  GetPage(
    name: AppRoutes.forgetpassword,
    page: () => const ForgetPasswordScreen(),
    binding: ForgetPasswordBinding(),
  ),
  GetPage(
    name: AppRoutes.resetpassword,
    page: () => const ResetPasswordScreen(),
    binding: ResetPasswordBinding(),
  ),
  GetPage(
    name: AppRoutes.successreserpass,
    page: () => const SuccessResetPasswordScreen(),
  ),
  GetPage(
    name: AppRoutes.banners,
    page: () => const BannersScreen(),
    binding: BannersBinding(),
  ),
  GetPage(
    name: AppRoutes.home,
    page: () => const HomeScreen(),
    binding: HomeBinding(),
  ),



  // GetPage(
  //   name: AppRoutes.mainNavigation,
  //   page: () => const MainNavigationScreen(),
  //   bindings: [
  //     MainNavigationBinding(),
  //     HomeBinding(),
  //     CategoriesBinding(),
  //     CartBinding(),
  //     WishlistBinding(),
  //     ProfileBinding(),
  //   ],
  // ),
  // GetPage(
  //   name: AppRoutes.home,
  //   page: () => const HomeScreen(),
  //   binding: HomeBinding(),
  // ),
  // GetPage(
  //   name: AppRoutes.products,
  //   page: () => const ProductsListScreen(),
  //   binding: ProductsBinding(),
  // ),
  // GetPage(
  //   name: AppRoutes.product,
  //   page: () => const ProductDetailsScreen(),
  //   binding: ProductDetailsBinding(),
  // ),
  GetPage(
    name: AppRoutes.categories,
    page: () => const CategoriesScreen(),
    binding: CategoriesBinding(),
  ),
  GetPage(
    name: AppRoutes.dashboards,
    page: () => const DashboardsScreen(),
    binding: DashboardsBinding(),
  ),
  GetPage(
    name: AppRoutes.orders,
    page: () => const OrdersScreen(),
    binding: OrdersBinding(),
  ),
  GetPage(
    name: AppRoutes.payouts,
    page: () => const PayoutScreen(),
    binding: PayoutBinding(),
  ),
  GetPage(
    name: AppRoutes.products,
    page: () => const ProductsScreen(),
    binding: ProductsBinding(),
  ),
  GetPage(
    name: AppRoutes.profile,
    page: () => const ProfileScreen(),
    binding: ProfileBinding(),
  ),
  GetPage(
    name: AppRoutes.reviews,
    page: () => const ReviewsScreen(),
    binding: ReviewsBinding(),
  ),
  
  GetPage(
    name: AppRoutes.users,
    page: () => const UsersScreen(),
    binding: UsersBinding(),
  ),
  GetPage(
    name: AppRoutes.createUser,
    page: () => const CreateUserScreen(),
    binding: UsersBinding(),
  ),
  GetPage(
    name: AppRoutes.editUser,
    page: () => const EditUserScreen(user: {}),
    binding: UsersBinding(),
  ),
  GetPage(
    name: AppRoutes.createBanner,
    page: () => const CreateBannerScreen(),
    binding: BannersBinding(),
  ),
  GetPage(
    name: AppRoutes.editBanner,
    page: () => const EditBannerScreen(banner: {}),
    binding: BannersBinding(),
  ),
  GetPage(
    name: AppRoutes.createCategory,
    page: () => const CreateCategoryScreen(),
    binding: CategoriesBinding(),
  ),
  GetPage(
    name: AppRoutes.editCategory,
    page: () => const EditCategoryScreen(category: {}),
    binding: CategoriesBinding(),
  ),
  GetPage(
    name: AppRoutes.createProduct,
    page: () => const CreateProductScreen(),
    binding: ProductsBinding(),
  ),
  GetPage(
    name: AppRoutes.editProduct,
    page: () => const EditProductScreen(product: {}),
    binding: ProductsBinding(),
  ),
  GetPage(
    name: AppRoutes.orderStatus,
    page: () => const OrderStatusScreen(order: {}),
    binding: OrdersBinding(),
  ),
  
];
