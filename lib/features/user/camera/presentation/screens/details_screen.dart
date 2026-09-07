import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../common/nav_bar/home_nav_controller.dart';
import '../../../../common/nav_bar/nav_bar.dart';
import '../controller/details_controller.dart';
import '../widget/receipt_expandable_image.dart';

class ScannedDetailsScreen extends StatelessWidget {
  const ScannedDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ScannedDetailsController());
    controller.reloadFromArguments();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value &&
              controller.receiptImageUrl.value.isEmpty &&
              controller.merchantName.value.isEmpty &&
              controller.items.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF008DFE),
              ),
            );
          }

          return Column(
            children: [
              _buildTopBar(),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    children: [
                      SizedBox(height: 8.h),
                      // Expandable Receipt Image (Custom Class)
                      ReceiptExpandableImage(
                        imageUrl: controller.receiptImageUrl.value,
                        height: 200.h,
                      ),
                      SizedBox(height: 16.h),
                      // Details Card or AI Extraction Loader
                      if (controller.isExtractingAi.value)
                        _buildAiLoadingCard()
                      else
                        _buildMainCard(controller),
                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ),
              _buildBottomBar(controller),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () {
                if (Get.isRegistered<HomeNavController>()) {
                  Get.find<HomeNavController>().changeIndex(0);
                }
                Get.offAll(() => HomeNavScreen(initialIndex: 0));
              },
              child: Container(
                width: 38.r,
                height: 38.r,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(Icons.close, size: 18, color: Colors.black87),
              ),
            ),
          ),
          Text(
            'Scanned Details',
            style: TextStyle(
              fontSize: 17.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiLoadingCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 32.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56.r,
            height: 56.r,
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2FE),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: Color(0xFF0284C7),
              size: 28,
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            'Analyzing Receipt with AI...',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            'Extracting text with Google ML Kit & parsing details',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.sp,
              color: const Color(0xFF64748B),
            ),
          ),
          SizedBox(height: 20.h),
          const SizedBox(
            width: 140,
            child: LinearProgressIndicator(
              color: Color(0xFF0094DA),
              backgroundColor: Color(0xFFE2E8F0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainCard(ScannedDetailsController controller) {
    final title = controller.receiptTitle.value.isNotEmpty
        ? controller.receiptTitle.value
        : (controller.merchantName.value.isNotEmpty
            ? '${controller.merchantName.value} Receipt'
            : 'Receipt Details');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Title & UID ───────────────────────────────────────────
          Text(
            title,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
          if (controller.receiptUid.value.isNotEmpty) ...[
            SizedBox(height: 4.h),
            Text(
              'UID: ${controller.receiptUid.value}',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF94A3B8),
              ),
            ),
          ],
          SizedBox(height: 14.h),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          SizedBox(height: 14.h),

          // ── Merchant Header ─────────────────────────────────────────
          _buildMerchantHeader(controller),
          SizedBox(height: 14.h),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          SizedBox(height: 14.h),

          // ── Reference & Date ────────────────────────────────────────
          _buildReferenceDate(controller),
          SizedBox(height: 14.h),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          SizedBox(height: 14.h),

          // ── Purchase Breakdown ──────────────────────────────────────
          _buildPurchaseBreakdown(controller),
          SizedBox(height: 14.h),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          SizedBox(height: 14.h),

          // ── Totals ──────────────────────────────────────────────────
          _buildTotals(controller),
        ],
      ),
    );
  }

  Widget _buildMerchantHeader(ScannedDetailsController controller) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Blue store/receipt icon
        Container(
          width: 44.r,
          height: 44.r,
          decoration: BoxDecoration(
            color: const Color(0xFF0094DA),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Icon(
            Icons.receipt_long_rounded,
            color: Colors.white,
            size: 22.sp,
          ),
        ),
        SizedBox(width: 12.w),

        // Merchant Details
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      controller.merchantName.value.isNotEmpty
                          ? controller.merchantName.value
                          : 'Merchant Name',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E293B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      controller.merchantCategory.value.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF2E7D32),
                      ),
                    ),
                  ),
                ],
              ),
              if (controller.merchantAddress.value.isNotEmpty) ...[
                SizedBox(height: 3.h),
                Text(
                  controller.merchantAddress.value,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
              if (controller.merchantPhone.value.isNotEmpty) ...[
                SizedBox(height: 2.h),
                Text(
                  controller.merchantPhone.value,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReferenceDate(ScannedDetailsController controller) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'REFERENCE',
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF94A3B8),
                letterSpacing: 0.5,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              controller.reference.value.isNotEmpty
                  ? controller.reference.value
                  : 'N/A',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E293B),
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'DATE',
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF94A3B8),
                letterSpacing: 0.5,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              controller.date.value.isNotEmpty
                  ? controller.date.value
                  : 'N/A',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E293B),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPurchaseBreakdown(ScannedDetailsController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PURCHASE BREAKDOWN',
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF94A3B8),
            letterSpacing: 0.6,
          ),
        ),
        SizedBox(height: 12.h),
        if (controller.items.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Text(
              'No items recorded',
              style: TextStyle(fontSize: 13.sp, color: Colors.grey),
            ),
          )
        else
          ...controller.items.map((item) => _buildLineItem(item)),
      ],
    );
  }

  Widget _buildLineItem(PurchaseItem item) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          // Shopping bag icon
          Container(
            width: 36.r,
            height: 36.r,
            decoration: const BoxDecoration(
              color: Color(0xFFE0F2FE),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.shopping_bag_outlined,
              size: 18.sp,
              color: const Color(0xFF0284C7),
            ),
          ),
          SizedBox(width: 12.w),

          // Name and Qty
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E293B),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4.h),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2FE),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    'Qty: ${item.quantity}',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0284C7),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Price
          Text(
            '\$${item.amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotals(ScannedDetailsController controller) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Subtotal',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF64748B),
              ),
            ),
            Text(
              '\$${controller.subtotal.value.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1E293B),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Tax (${controller.taxPercentage.value.toStringAsFixed(3)}%)',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF64748B),
              ),
            ),
            Text(
              '\$${controller.taxAmount.value.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1E293B),
              ),
            ),
          ],
        ),
        SizedBox(height: 14.h),
        const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
        SizedBox(height: 14.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total Paid',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1E293B),
              ),
            ),
            Text(
              '\$${controller.totalPaid.value.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1E293B),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomBar(ScannedDetailsController controller) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // EDIT Button
            GestureDetector(
              onTap: controller.onEdit,
              child: Container(
                width: 52.w,
                height: 52.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.edit_outlined,
                      size: 20.sp,
                      color: const Color(0xFF64748B),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'EDIT',
                      style: TextStyle(
                        fontSize: 9.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF64748B),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 12.w),

            // SAVE RECEIPT Button
            Expanded(
              child: GestureDetector(
                onTap: controller.onSave,
                child: Container(
                  height: 52.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1D61E7),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Center(
                    child: controller.isLoading.value
                        ? SizedBox(
                            width: 20.w,
                            height: 20.h,
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Save Receipt',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}