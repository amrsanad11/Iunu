import 'package:adiunu/apilinks.dart';
import 'package:adiunu/core/class/crud.dart';

class SearchData {
  Crud crud;
  SearchData(this.crud);

  Future<dynamic> searchProducts(String query) async {
    var response = await crud.getDataparam(
      AppLink.searchProduct,
      params: {"q": query, "page": 1, "limit": 10},
    );
    return response.fold((l) => l, (r) => r);
  }

  Future<dynamic> getSearchSuggestions(String query) async {
    var response = await crud.getDataparam(
      AppLink.searchSuggestions,
      params: {"q": query, "page": 1, "limit": 10},
    );
    return response.fold((l) => l, (r) => r);
  }

  Future<dynamic> getPopularSearches() async {
    var response = await crud.getDataparam(
      AppLink.popularSearches,
      params: {"page": 1, "limit": 10},
    );
    return response.fold((l) => l, (r) => r);
  }
}
