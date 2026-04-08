import 'package:iunu/apilinks.dart';
import 'package:iunu/core/class/crud.dart';

class HomeData {
  Crud crud;
  HomeData(this.crud);

  // Get home page data (banners, featured products, categories)
  // Future<dynamic> getHomeData() async {
  //   var response = await crud.getData(AppLink.home);
  //   return response.fold((l) => l, (r) => r);
  // }

  // Get all banners
  Future<dynamic> getBanners() async {
    var response = await crud.getData(AppLink.banners);
    return response.fold((l) => l, (r) => r);
  }

  // Get banners by type
  Future<dynamic> getBannersByType(String type) async {
    var response = await crud.getData(AppLink.bannerByType(type));
    return response.fold((l) => l, (r) => r);
  }

  // Get categories
  Future<dynamic> getCategories() async {
    var response = await crud.getData(AppLink.categories);
    return response.fold((l) => l, (r) => r);
  }

  // Get featured/popular products (using search with filters)
  Future<dynamic> getFeaturedProducts({int page = 1, int limit = 10}) async {
    var response = await crud.getData(AppLink.products);
    return response.fold((l) => l, (r) => r);
  }
}
