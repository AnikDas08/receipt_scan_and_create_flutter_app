import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../../../../component/image/common_image.dart';
import '../../../../../component/shimmer/common_shimmer.dart';
import '../../../../../component/text/common_text.dart';
import '../../../../../utils/constants/app_colors.dart';
import '../../../../../utils/constants/app_icons.dart';
import '../../../../notifications/presentation/screen/notifications_screen.dart';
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
              // ── Gradient header ──────────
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

                      // ── Search Field ───────────────────────────────────
                      _buildSearchField(controller),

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
          Obx(
            () => AppText(
              text: '\$${_formatAmount(controller.totalSales.value)}',
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  String _formatAmount(double amount) {
    final parts = amount.toStringAsFixed(2).split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '$intPart.${parts[1]}';
  }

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

  Widget _buildSearchField(MerchantReceiptController controller) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Obx(
        () => TextField(
          controller: controller.searchController,
          onChanged: controller.onSearchChanged,
          style: TextStyle(fontSize: 13.sp, color: const Color(0xFF101828)),
          decoration: InputDecoration(
            hintText: 'Search here...',
            hintStyle:
                TextStyle(fontSize: 13.sp, color: const Color(0xFFB0B8C1)),
            prefixIcon:
                const Icon(Icons.search, color: Color(0xFFB0B8C1), size: 20),
            suffixIcon: controller.searchQuery.value.isNotEmpty
                ? GestureDetector(
                    onTap: controller.clearSearch,
                    child: const Icon(Icons.close,
                        color: Color(0xFF667085), size: 18),
                  )
                : null,
            filled: false,
            fillColor: Colors.transparent,
            contentPadding:
                EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
        ),
      ),
    );
  }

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
            controller.isLoading.value
                ? CommonShimmer(
                    width: 55.w,
                    height: 14.h,
                    borderRadius: 4.r,
                  )
                : AppText(
                    text: '${controller.filteredItems.length} Results',
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF667085),
                  ),
          ],
        ));
  }

  Widget _buildList(MerchantReceiptController controller) {
    return Obx(() {
      if (controller.isLoading.value) {
        return ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.only(bottom: 20.h),
          itemCount: 6,
          itemBuilder: (_, __) => const RecentActivityShimmerCard(),
        );
      }

      final items = controller.filteredItems;
      if (items.isEmpty) {
        final bool isSearching =
            controller.searchQuery.value.trim().isNotEmpty;
        final tab = controller.selectedTab.value;

        String emptyTitle = 'No Receipts Yet';
        String emptyDesc =
            'You haven’t issued any digital receipts to customers yet. Create a receipt to get started.';

        if (isSearching) {
          emptyTitle = 'No receipts found';
          emptyDesc =
              'Try searching with a different receipt ID or customer name.';
        } else if (tab == ReceiptTab.sent) {
          emptyTitle = 'No Sent Receipts';
          emptyDesc =
              'You haven’t sent any receipts to customers yet.';
        } else if (tab == ReceiptTab.draft) {
          emptyTitle = 'No Draft Receipts';
          emptyDesc =
              'You don’t have any saved draft receipts.';
        }

        return RefreshIndicator(
          color: const Color(0xFF0094DA),
          onRefresh: () => controller.fetchReceipts(isRefresh: true),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Container(
              padding: EdgeInsets.only(top: 24.h, bottom: 20.h),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: 20.w,
                  vertical: 24.h,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: const Color(0xFFE4E7EC)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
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
                        color: const Color(0xFF0094DA).withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isSearching
                            ? Icons.search_off_rounded
                            : Icons.receipt_long_outlined,
                        size: 26.sp,
                        color: const Color(0xFF0094DA),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      emptyTitle,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF101828),
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      emptyDesc,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF667085),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }

      return RefreshIndicator(
        color: const Color(0xFF0094DA),
        onRefresh: () => controller.fetchReceipts(isRefresh: true),
        child: ListView.builder(
          controller: controller.scrollController,
          padding: EdgeInsets.only(bottom: 20.h),
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          itemCount: items.length + (controller.isLoadingMore.value ? 1 : 0),
          itemBuilder: (_, index) {
            if (index < items.length) {
              return RecentActivityCard(activity: items[index]);
            } else {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                child: const Center(
                  child: CircularProgressIndicator(color: Color(0xFF0094DA)),
                ),
              );
            }
          },
        ),
      );
    });
  }
}