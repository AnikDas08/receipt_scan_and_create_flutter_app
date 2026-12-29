import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../../../utils/extensions/extension.dart';
import '../../../../../../component/button/common_button.dart';
import '../../../../../../component/password/password_requirements.dart';
import '../../../../../../component/text/common_text.dart';
import '../../../../../../component/text_field/common_text_field.dart';
import '../../../../../../utils/helpers/validation.dart';
import '../controller/change_password_controller.dart';
import '../../../../../../../utils/constants/app_colors.dart';
import '../../../../../../../utils/constants/app_string.dart';

class ChangePasswordScreen extends StatelessWidget {
  ChangePasswordScreen({super.key});

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: GetBuilder<ChangePasswordController>(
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

                        // Logo + title + subtitle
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
                                text: "Change you password",
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                              const SizedBox(height: 6),
                              const AppText(
                                text: "Enter you new password",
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

                  // ✅ Floating white card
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
                            // New Password
                            const AppText(
                              text: AppString.currentPassword,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                              bottom: 8,
                            ),
                            AppTextField(
                              controller: controller.currentPasswordController,
                              hintText: AppString.currentPassword,
                              isPassword: true,
                              prefixIcon: const Icon(
                                Icons.lock_outline,
                                size: 18,
                                color: Colors.grey,
                              ),
                              //validator: AppValidation.password,
                            ),
                            SizedBox(height: 12.h,),
                            const AppText(
                              text: AppString.newPassword,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                              bottom: 8,
                            ),
                            AppTextField(
                              controller: controller.newPasswordController,
                              hintText: AppString.newPassword,
                              isPassword: true,
                              prefixIcon: const Icon(
                                Icons.lock_outline,
                                size: 18,
                                color: Colors.grey,
                              ),
                              validator: AppValidation.strongPassword,
                            ),
                            PasswordRequirements(
                              controller: controller.newPasswordController,
                            ),
                            SizedBox(height: 12.h,),

                            // "Password must be 8 character" hint
                            /*const Padding(
                              padding: EdgeInsets.only(top: 6, bottom: 12),
                              child: AppText(
                                text: "Password must be 8 character",
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: Colors.grey,
                              ),
                            ),*/

                            // Confirm Password
                            const AppText(
                              text: AppString.confirmPassword,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                              bottom: 8,
                            ),
                            AppTextField(
                              controller: controller.confirmPasswordController,
                              hintText: AppString.confirmPassword,
                              isPassword: true,
                              prefixIcon: const Icon(
                                Icons.lock_outline,
                                size: 18,
                                color: Colors.grey,
                              ),
                              validator: (value) =>
                                  AppValidation.confirmPassword(
                                    value,
                                    controller.newPasswordController,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // ✅ Confirm button outside the card
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
                    child: AppButton(
                      titleText: AppString.confirm,
                      isLoading: controller.isLoading,
                      isGradient: true,
                      gradientColors: AppColors.buttonGradient,
                      onTap: () {
                        if (_formKey.currentState!.validate()) {
                          controller.changePasswordRepo();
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