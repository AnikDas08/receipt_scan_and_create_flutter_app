import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/features/notifications/presentation/screen/notifications_screen.dart';
import '../controller/user_home_controller.dart';
import '../widget/curated_offer_card.dart';
import '../widget/recent_archeive_card.dart';
import '../../../../../../../utils/constants/app_colors.dart';
import '../../../../../../../utils/constants/app_string.dart';
import '../../../../../../../utils/constants/app_icons.dart';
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
            physics: ClampingScrollPhysics(),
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
                      left: 16.w, right: 16.w, bottom: 24.h),
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        SizedBox(height: 12.h),

                        // ── Profile row ──────────────────────────
                        Row(
                          children: [
                            // Avatar
                            CircleAvatar(
                              radius: 22.r,
                              backgroundColor: Colors.white24,
                              backgroundImage: controller.userImage.isNotEmpty
                                  ? AssetImage(controller.userImage)
                                  : null,
                              child: controller.userImage.isEmpty
                                  ? const Icon(Icons.person,
                                  color: Colors.white, size: 24)
                                  : null,
                            ),
                            SizedBox(width: 10.w),

                            // Welcome text
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppText(
                                  text: AppString.welcomeBack,
                                  fontSize: 16,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w400,
                                  textAlign: TextAlign.left,
                                ),
                                AppText(
                                  text: controller.userName,
                                  fontSize: 12,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  textAlign: TextAlign.left,
                                ),
                              ],
                            ),

                            const Spacer(),

                            // Notification icon
                            GestureDetector(
                              onTap: (){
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
                                  text: '\$${controller.totalManaged.toStringAsFixed(2)}',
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
                                      text: '+${controller.receiptsThisWeek} ${AppString.receiptsThisWeek}',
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
                            color: AppColors.titleColor,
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

                      SizedBox(height: 12.h),

                      // ── Curated Offers horizontal list ───────────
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
                            return CuratedOfferCard(
                              offer: controller.curatedOffers[index],
                              onTap: () {},
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── Recent Archives header ───────────────────
                      AppText(
                        text: AppString.recentArchives,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                        textAlign: TextAlign.left,
                      ),

                      SizedBox(height: 12.h),

                      // ── Recent Archives vertical list ────────────
                      ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: controller.recentArchives.length,
                        itemBuilder: (context, index) {
                          return RecentArchiveCard(
                            archive: controller.recentArchives[index],
                            onTap: () => controller.onArchiveTap(
                                controller.recentArchives[index]),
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