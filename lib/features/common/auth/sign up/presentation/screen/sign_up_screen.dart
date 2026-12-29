import 'package:rizipt_receipt_app/services/storage/storage_services.dart';
import 'package:rizipt_receipt_app/utils/app_snackbar.dart';
import 'package:flutter/material.dart';
import '../../../../../../../utils/extensions/extension.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../component/button/common_button.dart';
import '../../../../../../component/text/common_text.dart';
import '../controller/sign_up_controller.dart';
import '../../../../../../../utils/constants/app_colors.dart';
import '../../../../../../../utils/constants/app_string.dart';
import '../widget/already_accunt_rich_text.dart';
import '../widget/sign_up_all_filed.dart';

class SignUpScreen extends StatelessWidget {
  SignUpScreen({super.key});

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: GetBuilder<SignUpController>(
        init: Get.put(SignUpController()),
        builder: (controller) {
          // top: false → blue header still draws behind the status bar.
          // bottom: true → content stays above the Android navigation bar.
          return SafeArea(
            top: false,
            child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ✅ Blue header
                  Container(
                    color: AppColors.primaryColor,
                    height: screenHeight * 0.4,
                    width: double.infinity,
                    child: Stack(
                      children: [
                        // Back button
                        Positioned(
                          top: MediaQuery.of(context).padding.top + 12,
                          left: 16,
                          child: GestureDetector(
                            onTap: () => Get.back(),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(100),
                                border: Border.all(
                                  color: const Color(0xFFAFACAC),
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

                        // Header text + logo centered
                        Center(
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
                                  const AppText(
                                    text: "Sign Up   ",
                                    fontSize: 24,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.white,
                                  ),
                                  const AppText(
                                    text: "as",
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400,
                                    color: Color(0xffDADADA),
                                  ),
                                  AppText(
                                    text: LocalStorage.role.toLowerCase() == 'merchant' ? "  Merchant" : "  User",
                                    fontSize: 24,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.white,
                                  ),
                                ],
                              ),
                              const AppText(
                                text: "Please Sign up to Continue Our App",
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: AppColors.white,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ✅ This negative margin pulls the card UP over the blue header
                  Transform.translate(
                    offset: const Offset(0, -40),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        width: screenWidth - 32,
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
                        child: SignUpAllField(controller: controller),
                      ),
                    ),
                  ),

                  // ✅ Button outside the card, naturally below it
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: AppButton(
                      titleText: AppString.signUp,
                      isLoading: controller.isLoading,
                      isGradient: true,
                      gradientColors: AppColors.buttonGradient,
                      onTap: () {
                        if (!_formKey.currentState!.validate()) return;
                        if (!controller.termsAccepted) {
                          AppSnackbar.error(
                            title: 'Terms & Conditions',
                            message:
                                'Please accept Privacy Policy and Terms & Conditions to proceed',
                          );
                          return;
                        }
                        controller.signUpUser();
                      },
                    ),
                  ),

                  // ✅ Sign-in link outside the card, naturally below button
                  const Center(child: AlreadyAccountRichText()),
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