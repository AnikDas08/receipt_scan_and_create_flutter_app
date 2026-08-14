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
import 'package:rizipt_receipt_app/component/text/common_text.dart';

import '../../../../notifications/presentation/screen/notifications_screen.dart';

class OfferScreen extends StatelessWidget {
  const OfferScreen({super.key});

  // ── gradient colours (matches existing header) ───────────────────────────
  static const List<Color> _headerGradient = [
    Color(0xFF008DFE),
    Color(0xFF00BCFC),
    Color(0xFF00D2FB),
    Color(0xFF00D2FB),
  ];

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
                  ? Center(
                      child: Platform.isIOS
                          ? const CupertinoActivityIndicator()
                          : const CircularProgressIndicator(),
                    )
                  : controller.offers.isEmpty
                      ? const Center(child: Text('No coupons available'))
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