import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/features/merchant/offer/presentation/controller/offer_controller.dart';
import 'package:rizipt_receipt_app/features/merchant/offer/presentation/widget/offer_card.dart';
import 'package:rizipt_receipt_app/utils/constants/app_colors.dart';
import 'package:rizipt_receipt_app/utils/constants/app_icons.dart';
import 'package:rizipt_receipt_app/component/image/common_image.dart';
import 'package:rizipt_receipt_app/component/shimmer/common_shimmer.dart';
import 'package:rizipt_receipt_app/component/text/common_text.dart';

import '../../../../notifications/presentation/screen/notifications_screen.dart';

class OfferScreen extends StatelessWidget {
  const OfferScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      body: GetBuilder<OfferController>(
        init: OfferController(),
        builder: (controller) => Column(
          children: [
            // ── gradient header ────────────────────────────────────────────
            _Header(),

            // ── offer list ────────────────────────────────────────────────
            Expanded(
              child: controller.isLoading
                  ? ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.only(top: 12.h, bottom: 24.h),
                      itemCount: 4,
                      itemBuilder: (_, __) => const MerchantOfferShimmerCard(),
                    )
                  : controller.offers.isEmpty
                      ? Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 20.w,
                                vertical: 24.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(
                                    color: const Color(0xFFE4E7EC)),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 10,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 52.r,
                                    height: 52.r,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0094DA)
                                          .withOpacity(0.08),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.local_offer_outlined,
                                      size: 26,
                                      color: Color(0xFF0094DA),
                                    ),
                                  ),
                                  SizedBox(height: 12.h),
                                  Text(
                                    'No Active Coupons',
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF101828),
                                    ),
                                  ),
                                  SizedBox(height: 6.h),
                                  Text(
                                    'You haven’t published any promotional coupons yet. Tap "Create Offer" on the Home screen to create discount deals and attract more customers.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFF667085),
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: controller.refreshOffers,
                          child: ListView.builder(
                            controller: controller.scrollController,
                            padding: EdgeInsets.only(top: 12.h, bottom: 24.h),
                            itemCount: controller.offers.length +
                                (controller.isMoreLoading ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index < controller.offers.length) {
                                return OfferCard(
                                    offer: controller.offers[index]);
                              }
                              return Padding(
                                padding: EdgeInsets.symmetric(vertical: 16.h),
                                child: Center(
                                  child: Platform.isIOS
                                      ? const CupertinoActivityIndicator()
                                      : const CircularProgressIndicator(),
                                ),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Header widget  (logo + notification bell + title + subtitle)
// ─────────────────────────────────────────────────────────────────────────────
class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.topRight,
          colors: [
            Color(0xFF008DFE),
            Color(0xFF00BCFC),
            Color(0xFF00D2FB),
            Color(0xFF00D2FB),
          ],
        ),
      ),
      padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 24.h),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 12.h),

            // ── logo + notification ────────────────────────────────────────
            Row(
              children: [
                SizedBox(width: 10.w),
                CommonImage(
                  imageSrc: 'assets/images/rizipt_image_white_icon.png',
                  height: 42,
                  width: 68,
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    Get.to(()=>NotificationScreen());
                  },
                  child: Container(
                    width: 42.w,
                    height: 42.h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(4.w),
                      child: SvgPicture.asset(
                        AppIcons.notificationIcon,
                        width: 28,
                        height: 28,
                        color: const Color(0xff0094DA),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 20.h),

            // ── title ──────────────────────────────────────────────────────
            AppText(
              text: 'Active Coupon',
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),

            SizedBox(height: 4.h),

            // ── subtitle ───────────────────────────────────────────────────
            AppText(
              text: 'Manage and track your merchant promotions',
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.white,
              maxLines: 3,
              textAlign: TextAlign.start,
            ),
          ],
        ),
      ),
    );
  }
}