import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/config/route/app_routes.dart';
import 'package:rizipt_receipt_app/utils/app_snackbar.dart';
import '../../../../../../component/button/common_button.dart';
import '../../../../../../component/password/password_requirements.dart';
import '../../../../../../component/text/common_text.dart';
import '../../../../../../component/text_field/common_text_field.dart';
import '../../../../../../utils/constants/app_colors.dart';
import '../../../../../../utils/constants/app_string.dart';
import '../../../../../../utils/helpers/validation.dart';
import '../controller/forget_password_controller.dart';

class CreatePassword extends StatelessWidget {
  CreatePassword({super.key});

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: GetBuilder<ForgetPasswordController>(
        init: Get.isRegistered<ForgetPasswordController>()
            ? Get.find<ForgetPasswordController>()
            : Get.put(ForgetPasswordController()),
        builder: (controller) {
          return SingleChildScrollView(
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

                        // Logo + title centered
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
                              const AppText(
                                text: "Create Password",
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                              const SizedBox(height: 6),
                              const AppText(
                                text: "Create your new password to login",
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: Color(0xffDADADA),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ✅ Floating white card with negative offset
                  Transform.translate(
                    offset: const Offset(0, -40),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        width: screenWidth - 32,
                        padding: const EdgeInsets.symmetric(
                            vertical: 20, horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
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
                              text: "New Password",
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textColor,
                              bottom: 8,
                            ),
                            AppTextField(
                              controller: controller.passwordController,
                              hintText: "Enter new password",
                              isPassword: true,
                              prefixIcon: const Icon(
                                Icons.lock_open_outlined,
                                color: Color(0xFF6A7282),
                                size: 18,
                              ),
                              validator: AppValidation.strongPassword,
                              paddingVertical: 12,
                              paddingHorizontal: 16,
                            ),
                            PasswordRequirements(
                              controller: controller.passwordController,
                            ),
                            const SizedBox(height: 16),
                            const AppText(
                              text: "Confirm Password",
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textColor,
                              bottom: 8,
                            ),
                            AppTextField(
                              controller: controller.confirmPasswordController,
                              hintText: "Re-enter new password",
                              isPassword: true,
                              prefixIcon: const Icon(
                                Icons.lock_open_outlined,
                                color: Color(0xFF6A7282),
                                size: 18,
                              ),
                              validator: (value) => AppValidation.confirmPassword(
                                value,
                                controller.passwordController,
                              ),
                              paddingVertical: 12,
                              paddingHorizontal: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ✅ Confirm button outside the card
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
                    child: AppButton(
                      titleText: "Confirm",
                      isLoading: controller.isLoading,
                      isGradient: true,
                      gradientColors: AppColors.buttonGradient,
                      onTap: () {
                        if (_formKey.currentState!.validate()) {
                          controller.resetPassword();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
