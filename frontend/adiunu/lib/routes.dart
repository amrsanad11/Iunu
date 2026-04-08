import 'package:adiunu/binding/auth/auth_binding.dart';
import 'package:adiunu/binding/admin/admin_bindings.dart';
import 'package:adiunu/core/constant/routes.dart';
import 'package:adiunu/view/screen/auth/forget_password_screen.dart';
import 'package:adiunu/view/screen/auth/login_screen.dart';
import 'package:adiunu/view/screen/auth/reset_password_screen.dart';
import 'package:adiunu/view/screen/auth/verify_code_screen.dart';
import 'package:adiunu/view/screen/admin/admin_home_screen.dart';
import 'package:adiunu/view/screen/admin/admin_orders_screen.dart';
import 'package:adiunu/view/screen/admin/admin_products_screen.dart';
import 'package:adiunu/view/screen/admin/admin_categories_screen.dart';
import 'package:adiunu/view/screen/admin/admin_users_screen.dart';
import 'package:adiunu/view/screen/admin/admin_banners_screen.dart';
import 'package:adiunu/view/screen/admin/admin_reviews_screen.dart';
import 'package:get/get.dart';

final AppPages = [
  // ==================== AUTH ROUTES ====================
  GetPage(
    name: AppRoutes.login,
    page: () => const LoginScreen(),
    binding: LoginBinding(),
  ),
  GetPage(
    name: AppRoutes.forgetpassword,
    page: () => const ForgetPasswordScreen(),
    binding: ForgetPasswordBinding(),
  ),
  GetPage(
    name: AppRoutes.verifycode,
    page: () => const VerifyCodeScreen(),
    binding: VerifyCodeBinding(),
  ),
  GetPage(
    name: AppRoutes.resetpassword,
    page: () => const ResetPasswordScreen(),
    binding: ResetPasswordBinding(),
  ),

  // ==================== ADMIN ROUTES ====================
  GetPage(
    name: '/admin/home',
    page: () => const AdminHomeScreen(),
    binding: AdminDashboardBinding(),
  ),
  GetPage(
    name: '/admin/dashboard',
    page: () => const AdminHomeScreen(),
    binding: AdminDashboardBinding(),
  ),
  GetPage(
    name: '/admin/orders',
    page: () => const AdminOrdersScreen(),
    binding: AdminOrdersBinding(),
  ),
  GetPage(
    name: '/admin/products',
    page: () => const AdminProductsScreen(),
    binding: AdminProductsBinding(),
  ),
  GetPage(
    name: '/admin/categories',
    page: () => const AdminCategoriesScreen(),
    binding: AdminCategoriesBinding(),
  ),
  GetPage(
    name: '/admin/users',
    page: () => const AdminUsersScreen(),
    binding: AdminUsersBinding(),
  ),
  GetPage(
    name: '/admin/banners',
    page: () => const AdminBannersScreen(),
    binding: AdminBannersBinding(),
  ),
  GetPage(
    name: '/admin/reviews',
    page: () => const AdminReviewsScreen(),
    binding: AdminReviewsBinding(),
  ),
];
