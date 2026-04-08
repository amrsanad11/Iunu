import 'package:get/get.dart';

class MainNavigationController extends GetxController {
  int currentIndex = 0;

  void changeTab(int index) {
    currentIndex = index;
    update();
  }

  void goToHome() {
    currentIndex = 0;
    update();
  }

  void goToCategories() {
    currentIndex = 1;
    update();
  }

  void goToCart() {
    currentIndex = 2;
    update();
  }

  void goToWishlist() {
    currentIndex = 3;
    update();
  }

  void goToProfile() {
    currentIndex = 4;
    update();
  }
}
