import 'package:adiunu/core/class/StatusRequest.dart';
import 'package:adiunu/core/functions/handlingdata.dart';
import 'package:adiunu/data/datasource/remote/home/home_data.dart';
import 'package:get/get.dart';

class HomeController extends GetxController {
  HomeData homeData = HomeData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;

  List banners = [];
  Map<String, dynamic>? bannersData;

  List categories = [];
  Map<String, dynamic>? categoriesData;

  List featuredProducts = [];
  Map<String, dynamic>? featuredProductsData;

  int currentBannerIndex = 0;

  bool _isLoading = false;
  bool _hasLoadedOnce = false; // ✅ prevent duplicate API calls

  @override
  void onInit() {
    super.onInit();
    loadHomeData();
  }

  Future<void> loadHomeData() async {
    // ✅ prevent duplicate calls
    if (_isLoading || _hasLoadedOnce) return;

    _isLoading = true;
    _hasLoadedOnce = true;

    try {
      statusRequest = StatusRequest.loading;
      update(['home']); // optional ID-based update

      await Future.wait([
        loadBanners(),
        loadCategories(),
        loadFeaturedProducts(),
      ]);

      statusRequest = StatusRequest.success;
      update(['home']);
    } catch (e) {
      print('Home error: $e');
      statusRequest = StatusRequest.failure;
      update(['home']);
    } finally {
      _isLoading = false;
    }
  }

  Future<void> loadBanners() async {
    try {
      final response = await homeData.getBanners();

      if (handlingData(response) == StatusRequest.success &&
          response['status'] == 'success') {
        banners = response['data']['banners'] ?? [];
        bannersData = response['data'];
      }
    } catch (e) {
      print('Error loading banners: $e');
    }
  }

  Future<void> loadCategories() async {
    try {
      final response = await homeData.getCategories();

      if (handlingData(response) == StatusRequest.success &&
          response['status'] == 'success') {
        categories = response['data']['categories'] ?? [];
      }
    } catch (e) {
      print('Error loading categories: $e');
    }
  }

  Future<void> loadFeaturedProducts() async {
    try {
      final response = await homeData.getFeaturedProducts(limit: 10);

      if (handlingData(response) == StatusRequest.success &&
          response['status'] == 'success') {
        featuredProducts = response['data'] ?? [];
      }
    } catch (e) {
      print('Error loading products: $e');
    }
  }

  void onBannerChanged(int index) {
    currentBannerIndex = index;
    update(['home']);
  }

  void goToCategory(String categoryId) {
    // Get.to(CategroesFromHome(), arguments: {'categoryId': categoryId});
  }

  void goToProduct(String productId, Map<String, dynamic>? product) {
    Get.toNamed(
      '/product',
      arguments: {'productId': productId, 'product': product},
    );
  }

  void goToSearch() => Get.toNamed('/search');

  void goToCart() => Get.toNamed('/cart');

  Future<void> refresh() async {
    // reset state for manual refresh
    _hasLoadedOnce = false;
    _isLoading = false;
    await loadHomeData();
  }
}
