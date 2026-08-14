import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/features/merchant/home/merchent_home_screen/presentation/screens/create_offer_screen.dart';
import 'package:rizipt_receipt_app/features/merchant/home/merchent_home_screen/presentation/screens/create_receipt_screen.dart';
import 'package:rizipt_receipt_app/features/merchant/home/merchent_home_screen/presentation/screens/recent_activity_screen.dart';

import '../../../../../../component/image/common_image.dart';
import '../../../../../../component/text/common_text.dart';
import '../../../../../../utils/constants/app_colors.dart';
import '../../../../../../utils/constants/app_icons.dart';
import '../../../../../../utils/constants/app_string.dart';
import '../../../../../notifications/presentation/screen/notifications_screen.dart';
import '../controller/merchant_home_controller.dart';
import '../widget/activity_cards.dart';

class MerchantHomeScreen extends StatelessWidget {
  const MerchantHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6F3FA),
      body: GetBuilder<MerchantHomeController>(
        init: MerchantHomeController(),
        builder: (controller) {
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              children: [
                // ── Gradient header (Fixed at top) ──────────────────────────
                _buildHeader(controller),

                // ── Scrollable Body content ─────────────────────────────────
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 20.h),

                      // ── Quick action cards ─────────────────────────────
                      _buildQuickActions(controller),

                      SizedBox(height: 24.h),

                      // ── Performance overview ───────────────────────────
                      _buildSectionTitle('Performance Overview'),
                      SizedBox(height: 12.h),
                      _buildPerformanceOverview(controller),

                      SizedBox(height: 24.h),

                      // ── Recent activity ────────────────────────────────
                      _buildRecentActivityHeader(controller),
                      SizedBox(height: 12.h),
                      _buildRecentActivityList(controller),

                      SizedBox(height: 32.h),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Gradient header (your existing code, unchanged)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildHeader(MerchantHomeController controller) {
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
      padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 20.h),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 12.h),

            // Profile row
            Row(
              children: [
                // Avatar (Merchant Logo or profile default)
                ClipOval(
                  child: SizedBox(
                    width: 44.w,
                    height: 44.h,
                    child: CommonImage(
                      imageSrc: controller.userLogoUrl.isNotEmpty
                          ? controller.userLogoUrl
                          : 'assets/images/profile.png',
                      defaultImage: 'assets/images/profile.png',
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
                      fontSize: 14,
                      color: Colors.white,
                      fontWeight: FontWeight.w400,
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

            SizedBox(height: 12.h),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Quick action cards — Create Receipt + Create Offer
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildQuickActions(MerchantHomeController controller) {
    return Row(
      children: [
        Expanded(
          child: _buildActionCard(
            icon: Icons.receipt_long_outlined,
            iconColor: Color(0xFF0094DA),
            iconBg: const Color(0xFF0094DA).withOpacity(0.08),
            label: 'Create Receipt',
            onTap: (){
              Get.to(()=>const CreateReceiptScreen());
            },
          ),
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: _buildActionCard(
            icon: Icons.local_offer_outlined,
            iconColor: const Color(0xFF00D2FB),
            iconBg: const Color(0xFF00D2FB).withOpacity(0.08),
            label: 'Create Coupon',
            onTap: (){
              Get.to(()=>CreateOfferScreen());
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 18.h, horizontal: 16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42.w,
              height: 42.h,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            SizedBox(height: 12.h),
            AppText(
              text: label,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryColor,
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Section title
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildSectionTitle(String title) {
    return AppText(
      text: title,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: AppColors.textColor,
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Performance overview — two stat cards
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildPerformanceOverview(MerchantHomeController controller) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            iconPath: AppIcons.moneyIcon,
            iconColor: const Color(0xFF0094DA),
            iconBg: const Color(0xFFE8F4FD),
            label: 'Total Receipts Sent',
            value:
            '\$${controller.totalReceiptsSent.toStringAsFixed(2)}',
            subtitle: null,
          ),
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: _buildStatCard(
            iconPath: AppIcons.peopleIcon,
            iconColor: const Color(0xFF34A853),
            iconBg: const Color(0xFFE8F8EE),
            label: 'Total Customers',
            value: '${controller.totalCustomers}',
            subtitle: '+${controller.newCustomers} new',
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String iconPath,
    required Color iconColor,
    required Color iconBg,
    required String label,
    required String value,
    required String? subtitle,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Align(
            alignment: Alignment.topRight,
            child: Container(
              child: SvgPicture.asset(
                iconPath,
                color: iconColor,
                width: 18,
                height: 18,
              ),
            ),
          ),

          SizedBox(height: 12.h),

          // Label
          AppText(
            text: label,
            fontSize: 11,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF6A7282),
          ),

          SizedBox(height: 4.h),

          // Value and Subtitle Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AppText(
                text: value,
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.titleColor,
              ),
              if (subtitle != null) ...[
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6A7282).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.people_outline,
                          size: 14, color: const Color(0xFF6A7282)),
                      SizedBox(width: 4.w),
                      AppText(
                        text: subtitle,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6A7282),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Recent activity header
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildRecentActivityHeader(MerchantHomeController controller) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildSectionTitle('Recent Activity'),
        GestureDetector(
          onTap: (){
            Get.to(()=>
                RecentActivityScreen());
          },
          child: AppText(
            text: 'View All >',
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF09760D),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Recent activity list
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildRecentActivityList(MerchantHomeController controller) {
    return Column(
      children: controller.recentActivities
          .map((activity) => RecentActivityCard(activity: activity))
          .toList(),
    );
  }
}