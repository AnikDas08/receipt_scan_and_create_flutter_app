import 'package:flutter/material.dart';
import 'package:rizipt_receipt_app/services/storage/storage_services.dart';
import '../../../../../../../config/route/app_routes.dart';
import '../../../../../../../utils/extensions/extension.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../component/button/common_button.dart';
import '../../../../../../component/text/common_text.dart';
import '../../../../../../component/text_field/common_text_field.dart';
import '../../../../../../utils/helpers/validation.dart';
import '../../../sign up/presentation/screen/business_setup_screen.dart';
import '../controller/sign_in_controller.dart';

import '../../../../../../../utils/constants/app_colors.dart';
import '../../../../../../../utils/constants/app_string.dart';
import '../widgets/do_not_account.dart';

class SignInScreen extends StatelessWidget {
  SignInScreen({super.key});

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: GetBuilder<SignInController>(
        init: Get.put(SignInController()),
        builder: (controller) {
          // top: false → blue header still draws behind the status bar.
          // bottom: true → content stays above the Android navigation bar.
          return SafeArea(
            top: false,
            child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Top blue header section
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      /// Blue background container
                      Container(
                        color: AppColors.primaryColor,
                        height: screenHeight * 0.4,
                        width: double.infinity,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/rizipt_image_white_icon.png',
                              width: 91,
                              height: 62,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AppText(
                                  text: "Sign In   ",
                                  fontSize: 24,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.white,
                                ),
                                AppText(
                                  text: "as",
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xffDADADA),
                                ),
                                AppText(
                                  text: LocalStorage.role.toLowerCase() == 'merchant' ? "  Merchant" : "  User",
                                  fontSize: 24,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.white,
                                ),
                              ],
                            ),
                            AppText(
                              text: "Please Sign in to Continue Our App",
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: AppColors.white,
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        top: MediaQuery.of(context).padding.top + 12,
                        left: 16,
                        child: GestureDetector(
                          onTap: () {
                            // Only go back if there's a previous route
                            if (Navigator.canPop(context)) {
                              Get.back();
                            }
                          },
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(
                                color: Color(0xFFAFACAC),
                                width: 1,
                              ),
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ),

                      /// ✅ Floating white card — now has explicit width
                      Positioned(
                        top: screenHeight * 0.35,
                        left: 16,
                        right: 16,
                        child: Container(
                          width: screenWidth - 32, // explicit width fix
                          padding: const EdgeInsets.symmetric(
                              vertical: 16, horizontal: 16),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const AppText(
                                text: AppString.email,
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textColor,
                              ),
                              const SizedBox(height: 8),
                              AppTextField(
                                prefixIcon: const Icon(
                                  Icons.email_outlined,
                                  color: Color(0xFF6A7282),
                                  size: 18,
                                ),
                                controller: controller.emailController,
                                hintText: "Enter your email address",
                                validator: AppValidation.email,
                                paddingVertical: 12,
                                paddingHorizontal: 16,
                              ),

                              const AppText(
                                text: AppString.password,
                                bottom: 8,
                                top: 24,
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textColor,
                              ),
                              AppTextField(
                                controller: controller.passwordController,
                                isPassword: true,
                                prefixIcon: const Icon(
                                  Icons.lock_open_outlined,
                                  color: Color(0xFF6A7282),
                                  size: 18,
                                ),
                                hintText: AppString.password,
                                validator: AppValidation.password,
                                paddingVertical: 12,
                                paddingHorizontal: 16,
                              ),

                              /// Remember me & Forgot Password
                              Padding(
                                padding: const EdgeInsets.only(
                                    top: 16, bottom: 24),
                                child: Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        GetBuilder<SignInController>(
                                          builder: (controller) {
                                            return GestureDetector(
                                              onTap: () =>
                                                  controller.toggleRememberMe(),
                                              child: Container(
                                                width: 20,
                                                height: 20,
                                                decoration: BoxDecoration(
                                                  border: Border.all(
                                                    color: const Color(
                                                        0xFF0082CE),
                                                    width: 1.5,
                                                  ),
                                                  borderRadius:
                                                  BorderRadius.circular(4),
                                                  color: controller.rememberMe
                                                      ? const Color(0xFF0082CE)
                                                      : Colors.transparent,
                                                ),
                                                child: controller.rememberMe
                                                    ? const Icon(
                                                  Icons.check,
                                                  size: 14,
                                                  color: Colors.white,
                                                )
                                                    : null,
                                              ),
                                            );
                                          },
                                        ),
                                        const SizedBox(width: 8),
                                        const Text(
                                          "Remember me",
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w400,
                                            color: Color(0xFF0082CE),
                                          ),
                                        ),
                                      ],
                                    ),
                                    GestureDetector(
                                      onTap: () => Get.toNamed(
                                          AppRoutes.forgotPassword),
                                      child: const Text(
                                        "Forgot Password?",
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                          color: Color(0xFF0082CE),
                                          decoration:
                                          TextDecoration.underline,
                                          decorationColor:
                                          Color(0xFF0082CE),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      /// ✅ Spacer so the Stack has enough height to show the card
                      SizedBox(height: screenHeight * 0.3 + 420),
                    ],
                  ),

                  /// Submit Button
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: AppButton(
                      titleText: AppString.signIn,
                      isLoading: controller.isLoading,
                      isGradient: true,
                      gradientColors: AppColors.buttonGradient,
                      onTap: () {
                        if (_formKey.currentState!.validate()) {
                          controller.signInUser();
                        }
                      },
                    ),
                  ),

                  /// Sign Up link
                  const Center(child: DoNotHaveAccount()),
                  const SizedBox(height: 30),
                ],
              ),
            ),
            ),
          );
        },
      ),
    );
  }
}