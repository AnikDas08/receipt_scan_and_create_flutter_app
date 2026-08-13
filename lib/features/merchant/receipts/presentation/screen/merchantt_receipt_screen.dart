import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../../../../component/image/common_image.dart';
import '../../../../../component/text/common_text.dart';
import '../../../../../utils/constants/app_colors.dart';
import '../../../../../utils/constants/app_icons.dart';
import '../../../../notifications/presentation/screen/notifications_screen.dart';
import '../../../home/merchent_home_screen/presentation/controller/merchant_home_controller.dart';
import '../../../home/merchent_home_screen/presentation/widget/activity_cards.dart';
import '../controller/merchant_receipt_controller.dart';

class MerchantReceiptScreen extends StatelessWidget {
  const MerchantReceiptScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F6FB),
      body: GetBuilder<MerchantReceiptController>(
        init: MerchantReceiptController(),
        builder: (controller) {
          return Column(
            children: [
              // ── Gradient header (your existing code, unchanged) ──────────
              _buildHeader(controller),

              // ── Body ─────────────────────────────────────────────────────
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 14.h),

                      // ── Total Sales card ───────────────────────────────
                      _buildTotalSalesCard(controller),

                      SizedBox(height: 12.h),

                      // ── Tab bar ────────────────────────────────────────
                      _buildTabBar(controller),

                      SizedBox(height: 12.h),

                      // ── Results header ─────────────────────────────────
                      _buildResultsHeader(controller),

                      SizedBox(height: 12.h),

                      // ── List ───────────────────────────────────────────
                      Expanded(child: _buildList(controller)),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Gradient header — your existing code, untouched
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildHeader(MerchantReceiptController controller) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.topRight,
          colors: [
            Color(0xFF008DFE),
            Color(0xFF00BCFC),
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

            // Logo + notification row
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

            AppText(
              text: 'Receipts',
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),

          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Total Sales card
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildTotalSalesCard(MerchantReceiptController controller) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF008DFE),
            Color(0xFF00BCFC),
            Color(0xFF00D2FB),
          ],
        ),
        borderRadius: BorderRadius.circular(32.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            text: 'Total Sales (${controller.totalDays}d)',
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
          SizedBox(height: 6.h),
          AppText(
            text: '\$${_formatAmount(controller.totalSales)}',
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ],
      ),
    );
  }

  String _formatAmount(double amount) {
    // Format with commas
    final parts = amount.toStringAsFixed(2).split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
    );
    return '$intPart.${parts[1]}';
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Tab bar — All Receipts | Sent | Draft
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildTabBar(MerchantReceiptController controller) {
    return Obx(() => Row(
      children: [
        _buildTab('All Receipts', ReceiptTab.all, controller),
        SizedBox(width: 10.w),
        _buildTab('Sent', ReceiptTab.sent, controller),
        SizedBox(width: 10.w),
        _buildTab('Draft', ReceiptTab.draft, controller),
      ],
    ));
  }

  Widget _buildTab(
      String label, ReceiptTab tab, MerchantReceiptController controller) {
    final bool isSelected = controller.selectedTab.value == tab;
    return GestureDetector(
      onTap: () => controller.selectTab(tab),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0094DA) : Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF0094DA)
                : const Color(0xFFE4E7EC),
            width: 1,
          ),
        ),
        child: AppText(
          text: label,
          fontSize: 13,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          color: isSelected ? Colors.white : const Color(0xFF667085),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Search field (below tabs — white card style)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildSearchField(MerchantReceiptController controller) {
    return TextField(
      onChanged: controller.onSearchChanged,
      style: TextStyle(fontSize: 13.sp, color: const Color(0xFF101828)),
      decoration: InputDecoration(
        hintText: 'Search here...',
        hintStyle:
        TextStyle(fontSize: 13.sp, color: const Color(0xFFB0B8C1)),
        prefixIcon:
        const Icon(Icons.search, color: Color(0xFFB0B8C1), size: 20),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
        EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide:
          const BorderSide(color: Color(0xFF0094DA), width: 1.5),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Results header
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildResultsHeader(MerchantReceiptController controller) {
    return Obx(() => Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppText(
          text: 'Recent Receipts',
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.textColor,
        ),
        AppText(
          text: '${controller.filteredItems.length} Results',
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: const Color(0xFF667085),
        ),
      ],
    ));
  }

  // ─────────────────────────────────────────────────────────────────────────
  // List — reuses existing RecentActivityCard
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildList(MerchantReceiptController controller) {
    return Obx(() {
      final items = controller.filteredItems;
      if (items.isEmpty) {
        return Center(
          child: AppText(
            text: 'No results found',
            fontSize: 14,
            color: const Color(0xFF98A2B3),
          ),
        );
      }
      return ListView.builder(
        padding: EdgeInsets.zero,
        physics: const BouncingScrollPhysics(),
        itemCount: items.length,
        itemBuilder: (_, index) => RecentActivityCard(activity: items[index]),
      );
    });
  }
}