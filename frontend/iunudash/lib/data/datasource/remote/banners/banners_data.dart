import 'package:iunudash/routes/apilinks.dart';
import 'package:iunudash/core/class/crud.dart';

class BannersData {
  Crud crud;
  BannersData(this.crud);
  // Future<dynamic> getBanners() async {
  //   try {
  //     final response = await ApiLinks.getBanners();
  //     return response;
  //   } catch (e) {
  //     throw Exception('Failed to load banners: $e');
  //   }
  // }
  Future<dynamic> getBanners() async {
    var response = await crud.getData(ApiLinks.banners);
    return response.fold(
      (l) => throw Exception('Failed to load banners: $l'),
      (r) => r,
    );
  }

  Future<dynamic> getBannerDetails(String id) async {
    var response = await crud.getData(ApiLinks.bannerDetails(id));
    return response.fold(
      (l) => throw Exception('Failed to load banner: $l'),
      (r) => r,
    );
  }

  Future<dynamic> createBanners(Map<String, dynamic> bannerData) async {
    var response = await crud.postData(ApiLinks.createBanner, bannerData);
    return response.fold(
      (l) => throw Exception('Failed to create banners: $l'),
      (r) => r,
    );
  }

  Future<dynamic> updateBanners(String id, Map<String, dynamic> bannerData) async {
    var response = await crud.putData(ApiLinks.updateBanner(id),  bannerData);
    return response.fold(
      (l) => throw Exception('Failed to update banners: $l'),
      (r) => r,
    );
  }


  Future<dynamic> deleteBanners(String id) async {
    var response = await crud.deleteData(ApiLinks.deleteBanner(id));
    return response.fold(
      (l) => throw Exception('Failed to delete banners: $l'),
      (r) => r,
    );
  }

  Future<dynamic> activateBanners(String id , Map<String, dynamic> data) async {
    var response = await crud.postData(ApiLinks.bannerActivate(id) , data);
    return response.fold(
      (l) => throw Exception('Failed to activate banners: $l'),
      (r) => r,
    );
  }

  Future<dynamic> deactivateBanners(String id , Map<String, dynamic> data) async {
    var response = await crud.postData(ApiLinks.bannerDeactivate(id) , data);
    return response.fold(
      (l) => throw Exception('Failed to deactivate banners: $l'),
      (r) => r,
    );
  }
}


