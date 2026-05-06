import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/route/app_routes.dart';
import '../../../../utils/constants/app_images.dart';

class OnboardingController extends GetxController {
  final PageController pageController = PageController();
  final RxInt currentPage = 0.obs;

  final List<OnboardingModel> pages = [
    OnboardingModel(
        title: 'Turn Receipts Into\nSmart Records',
        description: 'Scan, store, and manage your receipts\neffortlessly in one place.',
        image: AppImages.firstOnboardingImage,
        textImage: AppImages.firstOnboardingTextImage
    ),
    OnboardingModel(
        title: 'Smart Categorization',
        description: 'Easily scan your receipts and keep everything\nstructured and accessible anytime.',
        image: AppImages.secondOnboardingImage,
        textImage: AppImages.secondOnboardingTextImage
    ),
    OnboardingModel(
        title: 'Insights & Reports',
        description: 'Keep track of your purchases with quick and\neasy receipt scanning.',
        image: AppImages.thirdOnboardingImage,
        textImage: AppImages.thirdOnboardingTextImage
    ),
  ];

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  void nextPage() {
    if (currentPage.value < pages.length - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Get.toNamed(AppRoutes.roleSelection);
    }
  }

  void skipToEnd() {
    pageController.animateToPage(
      pages.length - 1,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}

class OnboardingModel {
  final String title;
  final String description;
  final String image;
  final String textImage;

  OnboardingModel({
    required this.title,
    required this.description,
    required this.image,
    required this.textImage
  });
}