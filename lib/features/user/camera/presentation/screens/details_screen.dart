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
              _buildTopBar(controller),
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

  Widget _buildTopBar(ScannedDetailsController controller) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () {
                if (controller.receiptId.value.isNotEmpty) {
                  Get.back();
                } else {
                  if (Get.isRegistered<HomeNavController>()) {
                    Get.find<HomeNavController>().changeIndex(0);
                  }
                  Get.offAll(() => HomeNavScreen(initialIndex: 0));
                }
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
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: controller.onEdit,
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
                child: const Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: Color(0xFF1D61E7),
                ),
              ),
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
          SizedBox(height: 16.h),

          // ── Receipt Details Card ──────────────────────────────────
          _buildDetailsSection(controller),
          SizedBox(height: 18.h),

          // ── Purchase Breakdown ──────────────────────────────────────
          _buildPurchaseBreakdown(controller),
          SizedBox(height: 18.h),

          // ── Totals ──────────────────────────────────────────────────
          _buildTotals(controller),
        ],
      ),
    );
  }

  Widget _buildDetailsSection(ScannedDetailsController controller) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF3F8),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.0),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMerchantHeader(controller),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: const Divider(height: 1, thickness: 1, color: Color(0xFFCBD5E1)),
          ),
          _buildReferenceDate(controller),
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
            GestureDetector(
              onTap: controller.onEdit,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.edit_outlined,
                    size: 14.sp,
                    color: const Color(0xFF008DFE),
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Edit Items',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF008DFE),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
          ...controller.items.asMap().entries.map(
                (entry) => _buildLineItem(entry.value, entry.key),
              ),
      ],
    );
  }

  static const List<_ItemPalette> _itemPalettes = [
    _ItemPalette(
      gradient: [Color(0xFF008DFE), Color(0xFF00D2FB)], // Cyan / Blue
      shadow: Color(0x33008DFE),
      defaultIcon: Icons.shopping_bag_rounded,
    ),
    _ItemPalette(
      gradient: [Color(0xFF8B5CF6), Color(0xFF6366F1)], // Purple / Indigo
      shadow: Color(0x338B5CF6),
      defaultIcon: Icons.local_mall_rounded,
    ),
    _ItemPalette(
      gradient: [Color(0xFF10B981), Color(0xFF059669)], // Emerald / Green
      shadow: Color(0x3310B981),
      defaultIcon: Icons.shopping_cart_rounded,
    ),
    _ItemPalette(
      gradient: [Color(0xFFF59E0B), Color(0xFFF97316)], // Amber / Orange
      shadow: Color(0x33F97316),
      defaultIcon: Icons.inventory_2_rounded,
    ),
    _ItemPalette(
      gradient: [Color(0xFFEC4899), Color(0xFFE11D48)], // Pink / Rose
      shadow: Color(0x33EC4899),
      defaultIcon: Icons.loyalty_rounded,
    ),
    _ItemPalette(
      gradient: [Color(0xFF06B6D4), Color(0xFF0EA5E9)], // Cyan / Sky
      shadow: Color(0x3306B6D4),
      defaultIcon: Icons.storefront_rounded,
    ),
  ];

  IconData _getIconForName(String name, IconData fallback) {
    final lower = name.toLowerCase();

    // Drinks / Beverages
    if (lower.contains('coffee') ||
        lower.contains('tea') ||
        lower.contains('drink') ||
        lower.contains('juice') ||
        lower.contains('water') ||
        lower.contains('beverage') ||
        lower.contains('coke') ||
        lower.contains('beer') ||
        lower.contains('wine')) {
      return Icons.local_cafe_rounded;
    }

    // Food / Meals / Groceries
    if (lower.contains('burger') ||
        lower.contains('pizza') ||
        lower.contains('food') ||
        lower.contains('meal') ||
        lower.contains('bread') ||
        lower.contains('sandwich') ||
        lower.contains('chicken') ||
        lower.contains('meat') ||
        lower.contains('salad') ||
        lower.contains('rice') ||
        lower.contains('noodle') ||
        lower.contains('snack')) {
      return Icons.restaurant_rounded;
    }

    // Clothing / Apparel
    if (lower.contains('shirt') ||
        lower.contains('pant') ||
        lower.contains('shoe') ||
        lower.contains('dress') ||
        lower.contains('jean') ||
        lower.contains('wear') ||
        lower.contains('sock') ||
        lower.contains('cloth') ||
        lower.contains('hat')) {
      return Icons.checkroom_rounded;
    }

    // Tech / Electronics
    if (lower.contains('phone') ||
        lower.contains('cable') ||
        lower.contains('usb') ||
        lower.contains('charge') ||
        lower.contains('battery') ||
        lower.contains('laptop') ||
        lower.contains('headphone') ||
        lower.contains('tech')) {
      return Icons.devices_rounded;
    }

    // Medicine / Health
    if (lower.contains('med') ||
        lower.contains('pill') ||
        lower.contains('pharma') ||
        lower.contains('care') ||
        lower.contains('drug')) {
      return Icons.medication_rounded;
    }

    // Books / Stationery
    if (lower.contains('book') ||
        lower.contains('pen') ||
        lower.contains('paper')) {
      return Icons.menu_book_rounded;
    }

    return fallback;
  }

  Widget _buildLineItem(PurchaseItem item, int index) {
    final palette = _itemPalettes[index % _itemPalettes.length];
    final iconData = _getIconForName(item.name, palette.defaultIcon);

    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF3F8),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.0),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Colorful Item Icon with gradient and matching shadow
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: palette.gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: palette.shadow,
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              iconData,
              size: 20.sp,
              color: Colors.white,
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
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E293B),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 5.h),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 9.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFBFDBFE),
                    borderRadius: BorderRadius.circular(6.r),
                    border: Border.all(color: const Color(0xFF93C5FD), width: 1),
                  ),
                  child: Text(
                    'Qty: ${item.quantity}',
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1D4ED8),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 8.w),

          // Price Chip
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: Text(
              '\$${item.amount.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E293B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotals(ScannedDetailsController controller) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF3F8),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.0),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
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
          SizedBox(height: 12.h),
          const Divider(height: 1, thickness: 1, color: Color(0xFFCBD5E1)),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Paid',
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1E293B),
                ),
              ),
              Text(
                '\$${controller.totalPaid.value.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(ScannedDetailsController controller) {
    final bool isExistingReceipt = controller.receiptId.value.isNotEmpty;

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
            // EDIT Button - stays in the exact same place beside the action button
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

            // Action Button: Delete Receipt (if existing) or Save Receipt (if new)
            Expanded(
              child: isExistingReceipt
                  ? GestureDetector(
                      onTap: controller.isDeleting.value
                          ? null
                          : controller.confirmAndDeleteReceipt,
                      child: Container(
                        height: 52.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Center(
                          child: controller.isDeleting.value
                              ? SizedBox(
                                  width: 20.w,
                                  height: 20.h,
                                  child: const CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.delete_outline_rounded,
                                      color: Colors.white,
                                      size: 20.sp,
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      'Delete Receipt',
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    )
                  : GestureDetector(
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

class _ItemPalette {
  final List<Color> gradient;
  final Color shadow;
  final IconData defaultIcon;

  const _ItemPalette({
    required this.gradient,
    required this.shadow,
    required this.defaultIcon,
  });
}