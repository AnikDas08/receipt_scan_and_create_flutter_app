import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/features/common/auth/forgot%20password/presentation/controller/forget_password_controller.dart';
import '../../../../../../component/button/common_button.dart';
import '../../../../../../component/text/common_text.dart';
import '../../../../../../../utils/constants/app_colors.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../../../../../../../utils/constants/app_string.dart';

class VerifyScreen extends StatefulWidget {
  const VerifyScreen({super.key});

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    try {
      ForgetPasswordController.instance.startTimer();
    } catch (_) {
      Get.put(ForgetPasswordController()).startTimer();
    }
  }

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
          // Parse "MM:SS" from controller.time
          final timeParts = controller.time.split(':');
          final minutes = timeParts.isNotEmpty ? timeParts[0] : '00';
          final seconds = timeParts.length > 1 ? timeParts[1] : '00';
          final isExpired = controller.time == '00:00';

          return SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // ✅ Blue header
                  Container(
                    color: AppColors.primaryColor,
                    height: screenHeight * 0.38,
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
                                text: "OTP Verification",
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                              const SizedBox(height: 6),
                              const AppText(
                                text: "Check your email to see the verification code",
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

                  // ✅ Floating white card with OTP fields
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
                              text: "OTP code",
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textColor,
                              bottom: 14,
                            ),

                            // ✅ 4-box OTP field
                            PinCodeTextField(
                              cursorColor: AppColors.black,
                              onChanged: (value) {
                                controller.otp = value;
                              },
                              appContext: context,
                              autoFocus: true,
                              pinTheme: PinTheme(
                                shape: PinCodeFieldShape.box,
                                borderRadius: BorderRadius.circular(12.r),
                                fieldHeight: 60.h,
                                fieldWidth: 60.w,
                                activeFillColor: const Color(0xFFE6F3FA),
                                selectedFillColor: const Color(0xFFE6F3FA),
                                inactiveFillColor: const Color(0xFFE6F3FA),
                                borderWidth: 0,
                                selectedColor: Colors.transparent,
                                activeColor: Colors.transparent,
                                inactiveColor: Colors.transparent,
                              ),
                              length: 4,
                              keyboardType: TextInputType.number,
                              autovalidateMode: AutovalidateMode.onUnfocus,
                              enableActiveFill: true,
                              textStyle: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                              validator: (value) {
                                if (value != null && value.length == 4) {
                                  return null;
                                }
                                return AppString.otpIsInValid;
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // ✅ "Don't receive the code?" + timer boxes + Resend — outside card
                  Transform.translate(
                    offset: const Offset(0, -24),
                    child: Column(
                      children: [
                        const AppText(
                          text: "Don't receive the code?",
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textColor,
                          bottom: 12,
                        ),

                        // Timer row: Show timer when active, resend text when expired
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            if (isExpired) ...[
                              // Show only resend text when timer is 0
                              GestureDetector(
                                onTap: () {
                                  controller.startTimer();
                                  controller.sendForgetPasswordEmail();
                                },
                                child: AppText(
                                  text: "Resend",
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryColor,
                                ),
                              ),
                            ] else ...[
                              // Show timer boxes when timer is counting down
                              _TimerBox(value: minutes, label: "minutes"),
                              const SizedBox(width: 8),
                              _TimerBox(value: seconds, label: "seconds"),
                              const SizedBox(width: 12),
                              // Disabled resend text
                              AppText(
                                text: "Resend",
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // ✅ Verify OTP button at the bottom
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
                    child: AppButton(
                      titleText: AppString.verify,
                      isLoading: controller.isLoading,
                      isGradient: true,
                      gradientColors: AppColors.buttonGradient,
                      onTap: () {
                        if (_formKey.currentState!.validate()) {
                          controller.verifyOtp();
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

// ✅ Reusable timer box widget matching the screenshot style
class _TimerBox extends StatelessWidget {
  final String value;
  final String label;

  const _TimerBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F0FE),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w400,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}