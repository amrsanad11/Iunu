import 'package:iunu/core/class/StatusRequest.dart';
import 'package:iunu/core/functions/handlingdata.dart';
import 'package:iunu/data/datasource/remote/wishlist/wishlist_data.dart';
import 'package:get/get.dart';

class ApiResponse {
  final StatusRequest status;
  final Map<String, dynamic>? data;

  ApiResponse({required this.status, this.data});
}

ApiResponse handlingData(dynamic response) {
  if (response is StatusRequest) {
    return ApiResponse(status: response);
  }

  if (response is Map<String, dynamic>) {
    if (response['status'] == 'success') {
      return ApiResponse(status: StatusRequest.success, data: response);
    } else {
      return ApiResponse(status: StatusRequest.failure, data: response);
    }
  }

  return ApiResponse(status: StatusRequest.failure);
}

class WishlistController extends GetxController {
  final WishlistData wishlistData = WishlistData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;

  List<Map<String, dynamic>> wishlistItems = [];

  // ------------------ Helpers ------------------
  bool isWishlist(String productId) {
    return wishlistItems.any((item) => item['product_id'] == productId);
  }

  void _updateWishlist(List items) {
    wishlistItems = items
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    statusRequest = wishlistItems.isEmpty
        ? StatusRequest.empty
        : StatusRequest.success;
  }

  void _showSnackbar(String message) {
    Get.snackbar('Success', message);
  }

  // ------------------ Lifecycle ------------------
  @override
  void onInit() {
    super.onInit();
    loadWishlist();
  }

  // ------------------ Core Handler ------------------
  void _handleResponse(ApiResponse apiResponse, {String? successMessage}) {
    statusRequest = apiResponse.status;

    if (apiResponse.status == StatusRequest.success &&
        apiResponse.data != null) {
      final data = apiResponse.data!;

      if (data['data'] != null && data['data']['items'] != null) {
        _updateWishlist(data['data']['items']);
      } else {
        wishlistItems = [];
        statusRequest = StatusRequest.empty;
      }

      if (successMessage != null) {
        _showSnackbar(successMessage);
      }
    } else {
      wishlistItems = [];
    }

    update();
  }

  // ------------------ Wishlist Actions ------------------
  Future<void> loadWishlist() async {
    statusRequest = StatusRequest.loading;
    update();

    final response = await wishlistData.getWishlist();
    final apiResponse = handlingData(response);

    _handleResponse(apiResponse);
  }

  Future<void> addToWishlist(String productId) async {
    statusRequest = StatusRequest.loading;
    update();

    final response = await wishlistData.addToWishlist(productId);
    final apiResponse = handlingData(response);

    _handleResponse(apiResponse, successMessage: 'Added to wishlist');
  }

  Future<void> removeFromWishlist(String productId) async {
    statusRequest = StatusRequest.loading;
    update();

    final response = await wishlistData.removeFromWishlist(productId);
    final apiResponse = handlingData(response);

    _handleResponse(apiResponse, successMessage: 'Removed from wishlist');
  }

  Future<void> toggleWishlist(String productId) async {
    statusRequest = StatusRequest.loading;
    update();

    final response = await wishlistData.toggleWishlist(productId);
    final apiResponse = handlingData(response);

    _handleResponse(apiResponse, successMessage: 'Wishlist updated');
  }

  // ------------------ Navigation ------------------
  void goToProduct(String productId) {
    Get.toNamed('/product', arguments: {'productId': productId});
  }
}


// class WishlistController extends GetxController {
//   final WishlistData wishlistData = WishlistData(Get.find());

//   StatusRequest statusRequest = StatusRequest.none;

//   // Use typed list for safety
//   List<Map<String, dynamic>> wishlistItems = [];

//   // ------------------ Helpers ------------------
//   bool isWishlist(String productId) {
//     return wishlistItems.any((item) => item['product_id'] == productId);
//   }

//   void _updateWishlistFromResponse(Map<String, dynamic>? response) {
//     if (response != null &&
//         response['status'] == 'success' &&
//         response['data'] != null &&
//         response['data']['items'] != null) {
//       // Convert each item to Map<String, dynamic>
//       wishlistItems = (response['data']['items'] as List)
//           .map((item) => Map<String, dynamic>.from(item))
//           .toList();

//       statusRequest = wishlistItems.isEmpty
//           ? StatusRequest.empty
//           : StatusRequest.success;
//     } else {
//       wishlistItems = [];
//       statusRequest = StatusRequest.failure;
//     }
//   }

//   void _showSnackbar(String message) {
//     Get.snackbar('Success', message);
//   }

//   // ------------------ Lifecycle ------------------
//   @override
//   void onInit() {
//     super.onInit();
//     loadWishlist();
//   }

//   // ------------------ Wishlist Actions ------------------
//   Future<void> loadWishlist() async {
//     statusRequest = StatusRequest.loading;
//     update();

//     final response = await wishlistData.getWishlist();
//     statusRequest = handlingData(response);
//     _updateWishlistFromResponse(response);

//     update();
//   }

//   Future<void> addToWishlist(String productId) async {
//     statusRequest = StatusRequest.loading;
//     update();

//     final response = await wishlistData.addToWishlist(productId);
//     statusRequest = handlingData(response);

//     if (statusRequest == StatusRequest.success) {
//       _updateWishlistFromResponse(response);
//       _showSnackbar('Added to wishlist');
//     }

//     update();
//   }

//   Future<void> removeFromWishlist(String productId) async {
//     statusRequest = StatusRequest.loading;
//     update();

//     final response = await wishlistData.removeFromWishlist(productId);
//     statusRequest = handlingData(response);

//     if (statusRequest == StatusRequest.success) {
//       _updateWishlistFromResponse(response);
//       _showSnackbar('Removed from wishlist');
//     }

//     update();
//   }

//   Future<void> toggleWishlist(String productId) async {
//     statusRequest = StatusRequest.loading;
//     update();

//     final response = await wishlistData.toggleWishlist(productId);
//     statusRequest = handlingData(response);

//     if (statusRequest == StatusRequest.success) {
//       _updateWishlistFromResponse(response);
//       _showSnackbar('Wishlist updated');
//     }

//     update();
//   }

//   // ------------------ Navigation ------------------
//   void goToProduct(String productId) {
//     Get.toNamed('/product', arguments: {'productId': productId});
//   }
// }

// import 'package:iunu/core/class/StatusRequest.dart';
// import 'package:iunu/core/functions/handlingdata.dart';
// import 'package:iunu/data/datasource/remote/wishlist/wishlist_data.dart';
// import 'package:get/get.dart';

// class WishlistController extends GetxController {
//   WishlistData wishlistData = WishlistData(Get.find());

//   StatusRequest statusRequest = StatusRequest.none;

//   List<Map<String, dynamic>> wishlistItems = [];

//   bool isWishlist(String productId) {
//     return wishlistItems.any((item) => item['product_id'] == productId);
//   }

//   @override
//   void onInit() {
//     super.onInit();
//     loadWishlist();
//   }

//   Future<void> loadWishlist() async {
//   statusRequest = StatusRequest.loading;
//   update();

//   final response = await wishlistData.getWishlist();
//   statusRequest = handlingData(response);

//   if (statusRequest == StatusRequest.success &&
//       response != null &&
//       response['status'] == 'success' &&
//       response['data'] != null &&
//       response['data']['items'] != null) {

//     wishlistItems = response['data']['items'] ;

//     if (wishlistItems.isEmpty) {
//       statusRequest = StatusRequest.empty;
//     } else {
//       statusRequest = StatusRequest.success;
//     }
//   } else {
//     wishlistItems = [];
//     statusRequest = StatusRequest.failure;
//   }

//   update();
// }


//   Future<void> removeFromWishlist(String productId) async {
//     statusRequest = StatusRequest.loading;
//     update();

//     var response = await wishlistData.removeFromWishlist(productId);
//     var status = handlingData(response);

//     if (status == StatusRequest.success) {
//       if (response['status'] == 'success') {
//         wishlistItems.removeWhere((item) => item['product_id'] == productId);

//         if (wishlistItems.isEmpty) {
//           statusRequest = StatusRequest.empty;
//         } else {
//           statusRequest = StatusRequest.success;
//         }

//         Get.snackbar('Success', 'Removed from wishlist');
//       }
//     }
//     update();
//   }

//   Future<void> addToWishlist(String productId) async {
//     statusRequest = StatusRequest.loading;
//     update();

//     var response = await wishlistData.addToWishlist(productId);
//     var status = handlingData(response);

//     if (status == StatusRequest.success) {
//       if (response['status'] == 'success') {
//         final items = response['data']['items'] as List<dynamic>;
//         wishlistItems.add(items.last); // safer

//         if (wishlistItems.isEmpty) {
//           statusRequest = StatusRequest.empty;
//         } else {
//           statusRequest = StatusRequest.success;
//         }

//         Get.snackbar('Success', 'Added to wishlist');
//       }
//     }
//     update();
//   }

//   Future<void> toggleWishlist(String productId) async {
//   statusRequest = StatusRequest.loading;
//   update();

//   final response = await wishlistData.toggleWishlist(productId);
//   statusRequest = handlingData(response);

//   if (statusRequest == StatusRequest.success &&
//       response != null &&
//       response['status'] == 'success' &&
//       response['data'] != null &&
//       response['data']['items'] != null) {

//     wishlistItems = response['data']['items'] ;

//     if (wishlistItems.isEmpty) {
//       statusRequest = StatusRequest.empty;
//     } else {
//       statusRequest = StatusRequest.success;
//     }

//     Get.snackbar('Success', 'Wishlist updated');
//   } else {
//     statusRequest = StatusRequest.failure;
//   }

//   update();
// }


//   void goToProduct(String productId) {
//     Get.toNamed('/product', arguments: {'productId': productId});
//   }

//   // Future<void> refresh() async {
//   //   await loadWishlist();
//   // }
// }
