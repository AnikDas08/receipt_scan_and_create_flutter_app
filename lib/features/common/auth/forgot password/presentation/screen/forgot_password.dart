import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../../component/button/common_button.dart';
import '../../../../../../component/text/common_text.dart';
import '../../../../../../component/text_field/common_text_field.dart';
import '../../../../../../utils/helpers/validation.dart';
import '../controller/forget_password_controller.dart';
import '../../../../../../../utils/constants/app_colors.dart';
import '../../../../../../../utils/constants/app_string.dart';

class ForgotPasswordScreen extends StatelessWidget {
  ForgotPasswordScreen({super.key});

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: GetBuilder<ForgetPasswordController>(
        init: Get.put(ForgetPasswordController()),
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
                                text: AppString.forgotPassword,
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                              const SizedBox(height: 6),
                              const AppText(
                                text: "Enter your email account to reset your password",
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
                              text: AppString.email,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                              bottom: 8,
                            ),
                            AppTextField(
                              controller: controller.emailController,
                              hintText: "your.email@example.com",
                              prefixIcon: const Icon(
                                Icons.email_outlined,
                                size: 18,
                                color: Colors.grey,
                              ),
                              validator: AppValidation.email,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 40,),

                  // ✅ Reset Password button outside the card
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
                    child: AppButton(
                      titleText: "Reset Password",
                      isLoading: controller.isLoading,
                      isGradient: true,
                      gradientColors: AppColors.buttonGradient,
                      onTap: () {
                        if (_formKey.currentState!.validate()) {
                          controller.sendForgetPasswordEmail();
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