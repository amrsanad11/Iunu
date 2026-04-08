import 'package:adiunu/apilinks.dart';
import 'package:adiunu/core/class/crud.dart';

class BannerData {
  Crud crud;
  BannerData(this.crud);

  // Get all banners
  Future<dynamic> getBanners() async {
    var response = await crud.getData(AppLink.adminBannersList);
    return response.fold((l) => l, (r) => r);
  }

  // Get banner details
  Future<dynamic> getBannerDetails(String bannerId) async {
    var response = await crud.getData(AppLink.adminBannerDetails(bannerId));
    return response.fold((l) => l, (r) => r);
  }


  // // Get banner by type
  // Future<dynamic> getBannerByType(String type) async {
  //   var response = await crud.getData(AppLink.adminBannerByType(type));
  //   return response.fold((l) => l, (r) => r);
  // }

  // Create banner
  Future<dynamic> createBanner(Map<String, dynamic> bannerData) async {
    var response = await crud.postData(AppLink.adminCreateBanner, bannerData);
    return response.fold((l) => l, (r) => r);
  }
  // Update banner
  Future<dynamic> updateBanner(String bannerId, Map<String, dynamic> bannerData) async {
    var response = await crud.putData(AppLink.adminUpdateBanner(bannerId), bannerData);
    return response.fold((l) => l, (r) => r);
  }

  // Activate banner
  Future<dynamic> activateBanner(String bannerId) async {
    var response = await crud.putData(AppLink.adminActivateBanner(bannerId), {});
    return response.fold((l) => l, (r) => r);
  }

  // Deactivate banner
  Future<dynamic> deactivateBanner(String bannerId) async {
    var response = await crud.putData(AppLink.adminDeactivateBanner(bannerId), {});
    return response.fold((l) => l, (r) => r);
  }

  // Delete banner
  Future<dynamic> deleteBanner(String bannerId) async { 
    var response = await crud.deleteData(AppLink.adminDeleteBanner(bannerId));
    return response.fold((l) => l, (r) => r);
  } 

    // Bulk update banner status  
  Future<dynamic> bulkUpdateBannerStatus(String bannerId, Map<String, dynamic> statusData) async {
    var response = await crud.putData(AppLink.adminBulkupdatestatusBanner(bannerId), statusData);
    return response.fold((l) => l, (r) => r);
  }
}
