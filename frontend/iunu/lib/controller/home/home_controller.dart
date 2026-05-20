import 'package:iunu/apilinks.dart';
import 'package:iunu/core/class/StatusRequest.dart';
import 'package:iunu/core/functions/handlingdata.dart';
import 'package:iunu/data/datasource/remote/home/home_data.dart';
import 'package:iunu/data/datasource/remote/mainimage/main_image.dart';
import 'package:iunu/data/datasource/remote/products/products_data.dart';
import 'package:iunu/view/screen/categories/category_products_screen.dart';
import 'package:get/get.dart';

// class HomeController extends GetxController {
//   final HomeData homeData = HomeData(Get.find());

//   StatusRequest statusRequest = StatusRequest.none;

//   List banners = [];
//   List categories = [];
//   List featuredProducts = [];

//   Map<String, dynamic>? bannersData;
//   Map<String, dynamic>? categoriesData;
//   Map<String, dynamic>? featuredProductsData;

//   int currentBannerIndex = 0;
//   bool _isLoading = false;

//   @override
//   void onInit() {
//     super.onInit();
//     loadHomeData();
//   }

//   /// Load all home API data in parallel safely
//   Future<void> loadHomeData() async {
//     if (_isLoading) return;

//     _isLoading = true;
//     statusRequest = StatusRequest.loading;
//     update();

//     try {
//       await Future.wait([
//         _safeLoad(loadBanners),
//         _safeLoad(loadCategories),
//         _safeLoad(loadFeaturedProducts),
//       ], eagerError: false).timeout(const Duration(seconds: 30));

//       statusRequest = StatusRequest.success;
//     } catch (e) {
//       statusRequest = StatusRequest.failure;
//     } finally {
//       _isLoading = false;
//       update();
//     }
//   }

//   /// Wrap any API loader to avoid throwing exceptions
//   Future<void> _safeLoad(Future<void> Function() loader) async {
//     try {
//       await loader();
//     } catch (_) {
//       // ignore individual errors, main loader handles final result
//     }
//   }

//   /// ---------------------- Load Banners ----------------------
//   Future<void> loadBanners() async {
//     var response = await homeData.getBanners();
//     var status = handlingData(response);

//     if (status == StatusRequest.success && response['status'] == 'success') {
//       banners = response['data']['banners'] ?? [];
//       bannersData = response['data'];
//     }
//   }

//   /// ---------------------- Load Categories ----------------------
//   Future<void> loadCategories() async {
//     var response = await homeData.getCategories();
//     var status = handlingData(response);

//     if (status == StatusRequest.success && response['status'] == 'success') {
//       categories = response['data']['categories'] ?? [];
//       categoriesData = response['data'];
//     }
//   }

//   /// ---------------------- Load Featured Products ----------------------
//   Future<void> loadFeaturedProducts() async {
//     var response = await homeData.getFeaturedProducts(limit: 10);
//     var status = handlingData(response);

//     if (status == StatusRequest.success && response['status'] == 'success') {
//       featuredProducts = response['data'] ?? [];
//     }
//   }

//   /// UI Actions
//   void onBannerChanged(int index) {
//     currentBannerIndex = index;
//     update();
//   }

//   void goToCategory(String categoryId) {
//     Get.toNamed('/categories', arguments: {'categoryId': categoryId});
//   }

//   void goToProduct(String productId, Map<String, dynamic>? product) {
//     Get.toNamed(
//       '/product',
//       arguments: {'productId': productId, 'product': product},
//     );
//   }

//   void goToSearch() => Get.toNamed('/search');
//   void goToCart() => Get.toNamed('/cart');

//   Future<void> refresh() async {
//     await loadHomeData();
//   }
// }

// class HomeController extends GetxController {
//   HomeData homeData = HomeData(Get.find());

//   StatusRequest statusRequest = StatusRequest.none;

//   List banners = [];
//   Map<String, dynamic>? bannersData;
//   List categories = [];
//   Map<String, dynamic>? categoriesData;
//   List featuredProducts = [];
//   Map<String, dynamic>? featuredProductsData;

//   int currentBannerIndex = 0;
//   bool _isLoading = false;

//   @override
//   void onInit() {
//     super.onInit();
//     loadHomeData();
//     update();
//   }

//   Future<void> loadHomeData() async {
//     // Prevent recursive calls
//     if (_isLoading) {
//       print('Already loading home data, skipping...');
//       return;
//     }

//     try {
//       _isLoading = true;
//       statusRequest = StatusRequest.loading;
//       update();

//       // Load all home data in parallel with timeout protection
//       await Future.wait(
//         [loadBanners(), loadCategories(), loadFeaturedProducts()],
//         eagerError: true, // Stop on first error
//       ).timeout(
//         const Duration(seconds: 30),
//         onTimeout: () {
//           print('Home data loading timed out');
//           statusRequest = StatusRequest.timeout;
//           update();
//           return <void>[];
//         },
//       );

//       statusRequest = StatusRequest.success;
//       update();
//     } catch (e) {
//       print('Error loading home data');
//       statusRequest = StatusRequest.failure;
//       update();
//     } finally {
//       _isLoading = false;
//       // update();
//     }
//     // update();
//   }

//   Future<void> loadBanners() async {
//     try {
//       var response = await homeData.getBanners();
//       // print("response: $response");
//       var status = handlingData(response);
//       // print("status: $status");
//       if (status == StatusRequest.success) {
//         if (response['status'] == 'success') {
//           banners = response['data']['banners'] ?? [];
//           bannersData = response['data'];
//           // print("banners: $banners");
//           // print('${AppLink.baseUrl}${banners[1]['image_url']}');
//         }
//       } else {
//         print('Failed to load banners: $status');
//       }
//     } catch (e) {
//       print('Error loading banners: $e');
//       // Don't throw - let the app continue with empty banners
//     }
//   }

//   Future<void> loadCategories() async {
//     try {
//       var response = await homeData.getCategories();
//       var status = handlingData(response);
//       if (status == StatusRequest.success) {
//         if (response['status'] == 'success') {
//           categories = response['data']['categories'] ?? [];
//         }
//       } else {
//         print('Failed to load categories: $status');
//       }
//     } catch (e) {
//       print('Error loading categories: $e');
//       // Don't throw - let the app continue with empty categories
//     }
//   }

//   Future<void> loadFeaturedProducts() async {
//     try {
//       var response = await homeData.getFeaturedProducts(limit: 10);
//       var status = handlingData(response);

//       if (status == StatusRequest.success) {
//         if (response['status'] == 'success') {
//           featuredProducts = response['data'] ?? [];
//           // print("featuredProducts: $featuredProducts");
//         }
//       } else {
//         print('Failed to load featured products: $status');
//       }
//     } catch (e) {
//       print('Error loading featured products: $e');
//       // Don't throw - let the app continue with empty products
//     }
//   }

//   void onBannerChanged(int index) {
//     currentBannerIndex = index;
//     update();
//   }

//   void goToCategory(String categoryId) {
//     Get.to(CategroesFromHome(), arguments: {'categoryId': categoryId});
//   }

//   void goToProduct(String productId, Map<String, dynamic>? product) {
//     Get.toNamed(
//       '/product',
//       arguments: {'productId': productId, 'product': product},
//     );
//   }

//   void goToSearch() {
//     Get.toNamed('/search');
//   }

//   void goToCart() {
//     Get.toNamed('/cart');
//   }

//   Future<void> refresh() async {
//     await loadHomeData();
//   }
// }

class HomeController extends GetxController {
  HomeData homeData = HomeData(Get.find());
  ProductsData productsData = ProductsData(Get.find());
  MainImageData mainImageData = MainImageData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;

  List banners = [];
  Map<String, dynamic>? bannersData;

  List categories = [];
  Map<String, dynamic>? categoriesData;

  List featuredProducts = [];
  Map<String, dynamic>? featuredProductsData;
  
  List categoryProducts = [];

  Map<String, dynamic>? mainImageDataMap;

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
        loadMainImage(),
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

  Future<void> loadMainImage() async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await mainImageData.getMainImage();
    statusRequest = handlingData(response);

    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        mainImageDataMap = response['image'];
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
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

  Future<void> goToCategory(String categoryId) async {
    // Find category data from loaded categories
    Map<String, dynamic>? selectedCategory;
    String categoryName = 'Category';
    
    try {
      selectedCategory = categories.firstWhere(
        (c) => c['id'].toString() == categoryId,
        orElse: () => {},
      );
      categoryName = selectedCategory?['name'] ?? 'Category';
    } catch (e) {
      print('Category not found: $e');
    }

    // Fetch products for this category
    await loadProductsByCategory(categoryId);

    // Navigate to category products screen
    Get.to(
      () => const CategoryProductsScreen(),
      arguments: {
        'categoryId': categoryId,
        'categoryName': categoryName,
        'category': selectedCategory,
        'products': categoryProducts,
      },
    );
  }

  Future<void> loadProductsByCategory(String categoryId) async {
    try {
      var response = await productsData.getProductsByCategory(categoryId);
      if (handlingData(response) == StatusRequest.success &&
          response['status'] == 'success') {
        categoryProducts = response['data'] ?? [];
      }
    } catch (e) {
      print('Error loading category products: $e');
      categoryProducts = [];
    }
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
