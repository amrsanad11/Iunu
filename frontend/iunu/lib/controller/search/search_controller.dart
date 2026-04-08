import 'package:iunu/core/class/StatusRequest.dart';
import 'package:iunu/core/functions/handlingdata.dart';
import 'package:iunu/data/datasource/remote/search/search_data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SearchController extends GetxController {
  SearchData searchData = SearchData(Get.find());

  StatusRequest statusRequest = StatusRequest.none;

  List searchResults = [];
  List suggestions = [];

  late TextEditingController searchTextController;

  String currentQuery = '';
  int currentPage = 1;
  bool hasMore = true;

  late ScrollController scrollController;

  @override
  void onInit() {
    super.onInit();
    searchTextController = TextEditingController();
    scrollController = ScrollController();
    scrollController.addListener(_scrollListener);
  }

  void _scrollListener() {
    if (scrollController.position.pixels ==
        scrollController.position.maxScrollExtent) {
      if (hasMore && statusRequest != StatusRequest.loading) {
        loadMore();
      }
    }
  }

  Future<void> search(String query, {bool refresh = false}) async {
    if (query.isEmpty) {
      searchResults.clear();
      statusRequest = StatusRequest.none;
      update();
      return;
    }

    if (refresh) {
      currentPage = 1;
      searchResults.clear();
    }

    currentQuery = query;
    statusRequest = StatusRequest.loading;
    update();

    var response = await searchData.searchProducts(query);
    // print("response $response");
    statusRequest = handlingData(response);
    // print("statusRequest $statusRequest");
    if (statusRequest == StatusRequest.success) {
      if (response['status'] == 'success') {
        List newResults = response['data']['products'] ?? [];
        // print("newResults $newResults");
        if (refresh) {
          searchResults = newResults;
        } else {
          searchResults.addAll(newResults);
        }

        int totalPages = response['data']['total'] ?? 1;
        hasMore = currentPage < totalPages;

        if (searchResults.isEmpty) {
          statusRequest = StatusRequest.empty;
        }
      } else {
        statusRequest = StatusRequest.failure;
      }
    }
    update();
  }

  Future<void> loadMore() async {
    if (hasMore) {
      currentPage++;
      await search(currentQuery);
    }
  }

  Future<void> getSuggestions(String query) async {
    if (query.isEmpty) {
      suggestions.clear();
      update();
      return;
    }

    var response = await searchData.getSearchSuggestions(query);
    var status = handlingData(response);

    if (status == StatusRequest.success) {
      if (response['status'] == 'success') {
        suggestions = response['data']['suggestions'] ?? [];
      }
    }
    update();
  }

  void onSearchChanged(String value) {
    if (value.length >= 2) {
      getSuggestions(value);
    } else {
      suggestions.clear();
      update();
    }
  }

  void onSearchSubmitted(String value) {
    search(value, refresh: true);
    suggestions.clear();
  }

  void selectSuggestion(String productName) {
    searchTextController.text = productName;
    search(productName, refresh: true);
    suggestions.clear();
  }

  void goToProduct(String productId) {
    Get.toNamed('/product', arguments: {'productId': productId});
  }

  void clearSearch() {
    searchTextController.clear();
    searchResults.clear();
    suggestions.clear();
    currentQuery = '';
    statusRequest = StatusRequest.none;
    update();
  }

  @override
  void dispose() {
    searchTextController.dispose();
    scrollController.dispose();
    super.dispose();
  }
}
