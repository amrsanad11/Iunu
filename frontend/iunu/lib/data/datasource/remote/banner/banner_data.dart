import 'package:iunu/apilinks.dart';
import 'package:iunu/core/class/crud.dart';

class BannerData {
  Crud crud;
  BannerData(this.crud);

  // Get all banners
  Future<dynamic> getBanners() async {
    var response = await crud.getData(AppLink.banners);
    return response.fold((l) => l, (r) => r);
  }

  // Get banner details
  Future<dynamic> getBannerDetails(String bannerId) async {
    var response = await crud.getData(AppLink.bannerDetails(bannerId));
    return response.fold((l) => l, (r) => r);
  }


  // Get banner by type
  Future<dynamic> getBannerByType(String type) async {
    var response = await crud.getData(AppLink.bannerByType(type));
    return response.fold((l) => l, (r) => r);
  }
}