import 'package:get/get.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/functions/handlingdata.dart';
import 'package:iunudash/data/datasource/remote/onboarding/onboarding_data.dart';

class OnboardingController extends GetxController {
  StatusRequest statusRequest = StatusRequest.none;
  
  int currentStep = 0;
  bool isOnboardingComplete = false;
  dynamic onboardingData;

  @override
  void onInit() {
    // Initialize onboarding state
    super.onInit();
  }

  void nextStep() {
    currentStep++;
    update();
  }

  void previousStep() {
    if (currentStep > 0) {
      currentStep--;
    }
    update();
  }

  void skipOnboarding() {
    isOnboardingComplete = true;
    Get.offAllNamed('/home');
    update();
  }

  void completeOnboarding() {
    isOnboardingComplete = true;
    Get.offAllNamed('/home');
    update();
  }

  void resetOnboarding() {
    currentStep = 0;
    isOnboardingComplete = false;
    update();
  }
}
