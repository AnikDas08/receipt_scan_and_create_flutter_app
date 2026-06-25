
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../component/button/common_button.dart';
import '../../../../component/text/common_text.dart';
import '../../../../utils/constants/app_colors.dart';
import '../controller/onboarding_controller.dart';
import 'on_boarding_page.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OnboardingController());

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SafeArea(
          child: Column(
            children: [
              // Skip Button
              Padding(
                padding: EdgeInsets.only(right: 20.w, top: 16.h),
                child: Align(
                  alignment: Alignment.topRight,
                  child: Obx(
                    () => Visibility(
                      visible: controller.currentPage.value < controller.pages.length - 1,
                      maintainSize: true,
                      maintainAnimation: true,
                      maintainState: true,
                      child: TextButton(
                        onPressed: controller.skipToEnd,
                        child: AppText(
                          text: 'Skip',
                          fontSize: 16,
                          color: const Color(0xFF3B82F6),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // PageView
              Expanded(
                child: PageView.builder(
                  controller: controller.pageController,
                  onPageChanged: controller.onPageChanged,
                  itemCount: controller.pages.length,
                  itemBuilder: (context, index) {
                    return OnboardingPage(
                      onboardingDescription: controller.pages[index].description,
                      onboardingImage: controller.pages[index].image,
                      onboardingTextImage: controller.pages[index].textImage,
                    );
                  },
                ),
              ),

              // Page Indicators
              Obx(
                    () => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    controller.pages.length,
                        (index) {
                      bool isActive = controller.currentPage.value == index;

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: EdgeInsets.symmetric(horizontal: 4.w),
                        width: isActive ? 24.w : 8.w,
                        height: 8.h,
                        decoration: BoxDecoration(
                          gradient: isActive ? AppColors.primaryGradient : null,
                          color: isActive ? null : Colors.grey[300],
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      );
                    },
                  ),
                ),
              ),

              SizedBox(height: 24.h),

              // Next/Get Started Button
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Obx(
                      () => SizedBox(
                    width: double.infinity,
                    height: 56.h,
                    child: AppButton(
                      titleText: controller.currentPage.value < controller.pages.length - 1
                          ? 'Next'
                          : 'Get Started',
                      titleColor: Colors.white,
                      buttonColor: const Color(0xFF3B82F6),
                      onTap: () {
                        // Ensure the tap is handled cleanly
                        controller.nextPage();
                      },
                    ),

                  ),
                ),
              ),

              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }
}
