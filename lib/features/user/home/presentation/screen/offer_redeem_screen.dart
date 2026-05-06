import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../../../../component/button/common_button.dart';
import '../../../../../component/appbar/common_app_bar_screen.dart';
import '../../../../../../../utils/constants/app_colors.dart';
import '../../../../../../../component/text/common_text.dart';
import '../controller/offer_redeemt_controller.dart';

class OfferRedeemedScreen extends StatelessWidget {
  const OfferRedeemedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F4FB),
      appBar: CommonAppBar(
        title: "Offer Details",
        backgroundColor: Colors.transparent,
      ),
      body: GetBuilder<OfferRedeemedController>(
        init: OfferRedeemedController(),
        builder: (controller) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [

                const SizedBox(height: 32),

                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                ),

                const SizedBox(height: 20),


                // ✅ Title
                CommonText(
                  text: "Offer Redeemed!",
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.titleColor,
                ),

                const SizedBox(height: 8),

                // ✅ Subtitle
                CommonText(
                  text: "Show this code at the checkout",
                  fontSize: 16,
                  color: Color(0xff6A7282),
                  fontWeight: FontWeight.w400,
                ),

                const SizedBox(height: 28),

                // ✅ White card — brand + QR + code
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [

                      const SizedBox(height: 24),

                      // Brand logo + name row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: Colors.black,
                            child: ClipOval(
                              child: controller.brandLogo.isNotEmpty
                                  ? Image.asset(
                                controller.brandLogo,
                                fit: BoxFit.cover,
                                width: 40,
                                height: 40,
                              )
                                  : const Text(
                                "ZW",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          CommonText(
                            text: controller.brandName,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.titleColor,
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // ✅ QR code
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: QrImageView(
                          data: controller.couponCode,
                          version: QrVersions.auto,
                          size: 160,
                          backgroundColor: Colors.transparent,
                          eyeStyle: const QrEyeStyle(
                            eyeShape: QrEyeShape.square,
                            color: Colors.black54,
                          ),
                          dataModuleStyle: const QrDataModuleStyle(
                            dataModuleShape: QrDataModuleShape.square,
                            color: Colors.black54,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ✅ Coupon code row with copy icon
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(12),
                            border: Border(
                              bottom: BorderSide(
                                color: AppColors.primaryColor,
                                width: 2,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: CommonText(
                                  text: controller.couponCode,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              GestureDetector(
                                onTap: controller.copyCode,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  child: controller.isCopied
                                      ? const Icon(
                                    Icons.check_circle_outline,
                                    key: ValueKey('copied'),
                                    color: Colors.green,
                                    size: 20,
                                  )
                                      : const Icon(
                                    Icons.copy_outlined,
                                    key: ValueKey('copy'),
                                    color: Colors.black45,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Valid duration text
                      CommonText(
                        text: controller.validDuration,
                        fontSize: 12,
                        color: Colors.black38,
                        fontWeight: FontWeight.w400,
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),

                // ✅ Replaced Spacer() with SizedBox
                const SizedBox(height: 32),

                // ✅ Back to Home button
                CommonButton(
                  titleText: "Back to Home",
                  isLoading: controller.isLoading,
                  isGradient: true,
                  gradientColors: AppColors.buttonGradient,
                  onTap: controller.onBackToHome,
                ),

                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }
}