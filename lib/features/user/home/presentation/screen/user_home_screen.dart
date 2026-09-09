import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/features/notifications/presentation/screen/notifications_screen.dart';
import '../../../../../component/image/common_image.dart';
import '../controller/user_home_controller.dart';
import '../widget/curated_offer_card.dart';
import '../widget/recent_archeive_card.dart';
import 'offer_details_screen.dart';
import '../../../../../../../utils/constants/app_colors.dart';
import '../../../../../../../utils/constants/app_string.dart';
import '../../../../../../../utils/constants/app_icons.dart';
import '../../../../../../../component/shimmer/common_shimmer.dart';
import '../../../../../../../component/text/common_text.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6F3FA),
      body: GetBuilder<HomeController>(
        init: HomeController(),
        builder: (controller) {
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ✅ Top 40% blue container — profile + managed card inside
                Container(
                  decoration: BoxDecoration(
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
                  padding: EdgeInsets.only(
                    left: 16.w,
                    right: 16.w,
                    bottom: 24.h,
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 12.h),

                        // ── Profile row ──────────────────────────
                        if (controller.isProfileLoading)
                          const ProfileHeaderShimmer()
                        else
                          Row(
                            children: [
                              // Avatar
                              Container(
                                width: 44.r,
                                height: 44.r,
                                decoration: const BoxDecoration(
                                  color: Colors.white24,
                                  shape: BoxShape.circle,
                                ),
                                child: ClipOval(
                                  child:
                                      (controller.userImage.isEmpty ||
                                          controller.userImage ==
                                              'assets/images/profile.png' ||
                                          !controller.userImage.startsWith(
                                            'http',
                                          ))
                                      ? Padding(
                                          padding: EdgeInsets.all(8.r),
                                          child: CommonImage(
                                            imageSrc:
                                                'assets/images/profile.png',
                                            defaultImage:
                                                'assets/images/profile.png',
                                            fill: BoxFit.contain,
                                          ),
                                        )
                                      : CommonImage(
                                        imageSrc: controller.userImage,
                                        defaultImage:
                                            'assets/images/profile.png',
                                        fill: BoxFit.cover,
                                      ),
                                ),
                              ),
                              SizedBox(width: 10.w),

                              // Welcome text
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppText(
                                    text: AppString.welcomeBack,
                                    fontSize: 12,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                    textAlign: TextAlign.left,
                                  ),
                                  AppText(
                                    text: controller.userName,
                                    fontSize: 16,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    textAlign: TextAlign.left,
                                  ),
                                ],
                              ),

                              const Spacer(),

                              // Notification icon
                              GestureDetector(
                                onTap: () {
                                  Get.to(() => NotificationScreen());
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

                        // ── Total Managed card ───────────────────
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(20.w),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6.r),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.8),
                                  blurRadius: 10.r,
                                  spreadRadius: 0,
                                  offset: Offset(0, 8.h),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppText(
                                  text: AppString.totalManaged,
                                  fontSize: 16,
                                  color: Color(0xff0094DA),
                                  fontWeight: FontWeight.w400,
                                  textAlign: TextAlign.left,
                                ),
                                const SizedBox(height: 6),
                                AppText(
                                  text:
                                      '\$${controller.totalManaged.toStringAsFixed(2)}',
                                  fontSize: 32,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xff0094DA),
                                  textAlign: TextAlign.left,
                                ),
                                SizedBox(height: 10.h),
                                Row(
                                  children: [
                                    // Stacked avatars
                                    SizedBox(
                                      width: 64.w,
                                      height: 24.h,
                                      child: Stack(
                                        children: List.generate(3, (i) {
                                          return Positioned(
                                            left: i * 18.0.w,
                                            child: CircleAvatar(
                                              radius: 12.r,
                                              backgroundColor: [
                                                Colors.orange,
                                                Colors.blue,
                                                Colors.green,
                                              ][i],
                                              child: Icon(
                                                Icons.person,
                                                size: 12,
                                                color: Colors.white,
                                              ),
                                            ),
                                          );
                                        }),
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    AppText(
                                      text:
                                          '+${controller.receiptsThisWeek} ${AppString.receiptsThisWeek}',
                                      fontSize: 12,
                                      color: Color(0xff00D2FB),
                                      fontWeight: FontWeight.w400,
                                      textAlign: TextAlign.left,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ✅ Everything below the blue section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),

                      // ── Curated Offers header ────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppText(
                            text: AppString.curatedCoupons,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                            textAlign: TextAlign.left,
                          ),
                          GestureDetector(
                            onTap: controller.onViewAllOffers,
                            child: AppText(
                              text: AppString.viewAll,
                              fontSize: 14,
                              color: Colors.black54,
                              fontWeight: FontWeight.w500,
                              textAlign: TextAlign.left,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 8.h),

                      // ── Curated Offers horizontal list ───────────
                      if (controller.isCouponsLoading)
                        SizedBox(
                          height: 175.h,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.zero,
                            itemCount: 4,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              return const CuratedOfferShimmerCard();
                            },
                          ),
                        )
                      else if (controller.curatedOffers.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 18.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: const Color(0xFFE4E7EC)),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 42.r,
                                height: 42.r,
                                decoration: BoxDecoration(
                                  color:
                                      const Color(0xFF0094DA).withOpacity(0.08),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.local_offer_outlined,
                                  color: Color(0xFF0094DA),
                                  size: 22,
                                ),
                              ),
                              SizedBox(height: 10.h),
                              Text(
                                "No Curated Coupons Available",
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF101828),
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                "Merchants create special coupons and discounts. When new merchant offers are posted, they will appear here.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF667085),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        SizedBox(
                          height: 175.h,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            // no horizontal padding here since parent already has 16
                            padding: EdgeInsets.zero,
                            itemCount: controller.curatedOffers.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              final offer = controller.curatedOffers[index];
                              return CuratedOfferCard(
                                offer: offer,
                                onTap: () => Get.to(
                                  () => const OfferDetailScreen(),
                                  arguments: offer,
                                ),
                              );
                            },
                          ),
                        ),

                      const SizedBox(height: 12),

                      // ── Recent Archives header ───────────────────
                      AppText(
                        text: AppString.recentArchives,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                        textAlign: TextAlign.left,
                      ),

                      SizedBox(height: 8.h),

                      // ── Recent Archives vertical list ────────────
                      if (controller.isArchivesLoading)
                        Column(
                          children: List.generate(
                            4,
                            (_) => const RecentArchiveShimmerCard(),
                          ),
                        )
                      else if (controller.recentArchives.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 18.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: const Color(0xFFE4E7EC)),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 42.r,
                                height: 42.r,
                                decoration: BoxDecoration(
                                  color:
                                      const Color(0xFF0094DA).withOpacity(0.08),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.receipt_long_outlined,
                                  color: Color(0xFF0094DA),
                                  size: 22,
                                ),
                              ),
                              SizedBox(height: 10.h),
                              Text(
                                "No Receipt Archives",
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF101828),
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                "You haven't scanned or archived any receipts yet. Tap the camera button below to scan a receipt and it will appear here.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF667085),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount: controller.recentArchives.length,
                          itemBuilder: (context, index) {
                            return RecentArchiveCard(
                              archive: controller.recentArchives[index],
                              onTap: () => controller.onArchiveTap(
                                controller.recentArchives[index],
                              ),
                            );
                          },
                        ),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),

      // ✅ Floating camera button
      floatingActionButton: FloatingActionButton(
        onPressed: Get.find<HomeController>().onCameraTap,
        backgroundColor: AppColors.primaryColor,
        shape: const CircleBorder(),
        child: Icon(Icons.camera_alt, color: Colors.white, size: 26),
      ),
    );
  }
}
