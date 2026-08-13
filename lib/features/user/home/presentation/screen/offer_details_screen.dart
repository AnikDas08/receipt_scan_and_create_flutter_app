import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../component/appbar/common_app_bar_screen.dart';
import '../../../../../../../component/button/common_button.dart';
import '../../../../../../../utils/constants/app_colors.dart';
import '../../../../../component/image/common_image.dart';
import '../../../../../utils/constants/app_images.dart';
import '../controller/offer_details_controller.dart';

class OfferDetailScreen extends StatelessWidget {
  const OfferDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: GetBuilder<OfferDetailController>(
        init: OfferDetailController(),
        builder: (controller) {
          if (controller.isLoading) {
            return Center(
              child: Platform.isIOS
                  ? const CupertinoActivityIndicator(radius: 16)
                  : const CircularProgressIndicator(color: AppColors.primaryColor),
            );
          }
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                ///Stack — image behind, white card overlapping on top
                Stack(
                  clipBehavior: Clip.none,
                  children: [

                    /// Top image section
                    SizedBox(
                      height: screenHeight * 0.42,
                      width: double.infinity,
                      child: Stack(
                        children: [                          // Full bleed image
                          Positioned.fill(
                            child: CommonImage(
                              imageSrc: controller.offerImage.isNotEmpty
                                  ? controller.offerImage
                                  : AppImages.noImage,
                              defaultImage: AppImages.noImage,
                              fill: BoxFit.cover,
                            ),
                          ),

                          /// Dark gradient overlay at bottom
                          Positioned.fill(
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.transparent,
                                    Colors.black54,
                                  ],
                                  stops: [0.0, 0.45, 1.0],
                                ),
                              ),
                            ),
                          ),

                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black45,
                                    Colors.transparent,
                                    Colors.transparent,
                                    Colors.black54,
                                  ],
                                  stops: [0.0, 0.25, 0.45, 1.0],
                                ),
                              ),
                            ),
                          ),

                          // AppBar on top of image
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black45,
                                    Colors.transparent,
                                  ],
                                  stops: [0.0, 1.0],
                                ),
                              ),
                              height: 180,
                              child: SafeArea(
                                child: CustomAppBar(
                                  title: "Coupon Details",
                                  backgroundColor: Colors.transparent,
                                  titleColor: Colors.white,
                                  buttonColor: Colors.white,
                                ),
                              ),
                            ),
                          ),

                          /// Brand info at bottom of image
                          Positioned(
                            bottom: 36,
                            left: 16,
                            right: 16,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [

                                /// Brand logo circle
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.15),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: controller.brandLogo.isNotEmpty
                                      ? ClipOval(
                                          child: CommonImage(
                                            imageSrc: controller.brandLogo,
                                            fill: BoxFit.cover,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.store_outlined,
                                          color: Colors.black45,
                                          size: 26,
                                        ),
                                ),

                                const SizedBox(width: 10),

                                // Brand name + subtitle
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        controller.brandName,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        controller.brandSubtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.white70,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Ends in badge
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFF3B5C),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    controller.endsIn,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ✅ White card overlapping the image — no horizontal margin
                    Positioned(
                      top: screenHeight * 0.42 - 24,
                      left: 0,
                      right: 0,
                      child: Container(
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(24),
                            topRight: Radius.circular(24),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 16,
                              offset: Offset(0, -4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            const SizedBox(height: 20),

                            // Discount + Expiry row
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16),
                              child: Row(
                                children: [

                                  // Discount box
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF5F8FF),
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(6),
                                                decoration: BoxDecoration(
                                                  color: AppColors.primaryColor
                                                      .withOpacity(0.12),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Icon(
                                                  Icons.local_offer_outlined,
                                                  size: 18,
                                                  color:
                                                      AppColors.primaryColor,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              const Text(
                                                "DISCOUNT\nPERCENTAGE",
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xff6A7282),
                                                  height: 1.4,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            controller.discountPercentage,
                                            style: const TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.titleColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 12),

                                  // Expiry box
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF5F8FF),
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(6),
                                                decoration: BoxDecoration(
                                                  color: AppColors.primaryColor
                                                      .withOpacity(0.12),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Icon(
                                                  Icons.calendar_today_outlined,
                                                  size: 18,
                                                  color:
                                                      AppColors.primaryColor,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              const Text(
                                                "EXPIRY\nDATE",
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xff6A7282),
                                                  height: 1.4,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            controller.expiryDate,
                                            style: const TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.titleColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Divider
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: Color(0xFFF0F0F0)),
                            ),

                            // Title & Description
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (controller.title.isNotEmpty) ...[
                                    Text(
                                      controller.title,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.titleColor,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                  Text(
                                    controller.description,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: Color(0xFF667085),
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Redeem button
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                  16, 0, 16, 30),
                              child: AppButton(
                                titleText: "Redeem Now",
                                isLoading: controller.isRedeeming,
                                isGradient: true,
                                gradientColors: AppColors.buttonGradient,
                                /*prefixIcon: const Icon(
                                  Icons.local_offer_outlined,
                                  color: Colors.white,
                                  size: 18,
                                ),*/
                                onTap: controller.onRedeemNow,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // ✅ Spacer so SingleChildScrollView knows the full height
                    SizedBox(height: screenHeight * 0.42 - 24 + 420),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}