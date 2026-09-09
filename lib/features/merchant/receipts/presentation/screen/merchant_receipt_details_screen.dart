import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:rizipt_receipt_app/component/appbar/common_app_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/component/text/common_text.dart';
import '../controller/merchant_recept_details_controller.dart';

class ReceiptDetailsScreen extends StatefulWidget {
  const ReceiptDetailsScreen({super.key});

  @override
  State<ReceiptDetailsScreen> createState() => _ReceiptDetailsScreenState();
}

class _ReceiptDetailsScreenState extends State<ReceiptDetailsScreen> {
  late final ReceiptDetailsController _c;

  @override
  void initState() {
    super.initState();
    _c = Get.isRegistered<ReceiptDetailsController>()
        ? Get.find<ReceiptDetailsController>()
        : Get.put(ReceiptDetailsController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6F3FA),
      appBar: CommonAppBar(title: "Receipt Details"),
      body: Obx(() {
        if (_c.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF0094DA)),
          );
        }

        return Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                    child: Column(
                      children: [
                        // ── Amount + status hero ─────────────────────────────
                        _buildAmountHero(),

                        SizedBox(height: 16.h),

                        // ── Merchant info ────────────────────────────────────
                        _buildMerchantInfo(),

                        SizedBox(height: 12.h),

                        // ── Receipt Title Card ───────────────────────────────
                        _buildTitleCard(),

                        SizedBox(height: 12.h),

                        // ── Customer section
                        _buildCustomerSection(context),

                        SizedBox(height: 12.h),

                        // ── Purchase breakdown ───────────────────────────────
                        _buildPurchaseBreakdown(),

                        SizedBox(height: 12.h),

                        // ── Totals ───────────────────────────────────────────
                        _buildTotals(),

                        SizedBox(height: 24.h),
                      ],
                    ),
                  ),
                ),

                // ── Bottom action bar ──────────────────────────────────────────
                _buildBottomBar(context),
              ],
            ),

            // Customer Modal overlay for draft mode
            _buildCustomerModal(),
          ],
        );
      }),
    );
  }

  Widget _buildCustomerModal() {
    return Obx(() {
      if (!_c.showCustomerModal.value) {
        return const SizedBox.shrink();
      }

      return Positioned.fill(
        child: Container(
          color: Colors.black.withValues(alpha: 0.50),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: SingleChildScrollView(
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: EdgeInsets.all(24.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.20),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Add New Customer',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF101828),
                          ),
                        ),
                        GestureDetector(
                          onTap: _c.hideAddCustomerModal,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFEE2E2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Color(0xFFDC2626),
                              size: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    const Text(
                      'Email',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF374151),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    TextField(
                      controller: _c.customerEmailController,
                      style: const TextStyle(
                          fontSize: 14, color: Color(0xFF101828)),
                      decoration: InputDecoration(
                        hintText: 'your.email@example.com',
                        hintStyle: const TextStyle(
                            fontSize: 12, color: Color(0xFF9CA3AF)),
                        filled: true,
                        fillColor: const Color(0xFFF9FAFB),
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 12.w, vertical: 12.h),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: const BorderSide(
                              color: Color(0xFFE5E7EB), width: 1),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: const BorderSide(
                              color: Color(0xFFE5E7EB), width: 1),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: const BorderSide(
                              color: Color(0xFF0094DA), width: 1.5),
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const Text(
                      'Name',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF374151),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    TextField(
                      controller: _c.customerNameController,
                      style: const TextStyle(
                          fontSize: 14, color: Color(0xFF101828)),
                      decoration: InputDecoration(
                        hintText: 'Enter customer name...',
                        hintStyle: const TextStyle(
                            fontSize: 12, color: Color(0xFF9CA3AF)),
                        filled: true,
                        fillColor: const Color(0xFFF9FAFB),
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 12.w, vertical: 12.h),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: const BorderSide(
                              color: Color(0xFFE5E7EB), width: 1),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: const BorderSide(
                              color: Color(0xFFE5E7EB), width: 1),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: const BorderSide(
                              color: Color(0xFF0094DA), width: 1.5),
                        ),
                      ),
                    ),
                    SizedBox(height: 24.h),
                    GestureDetector(
                      onTap: _c.addNewCustomer,
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0094DA),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        alignment: Alignment.center,
                        child: Obx(
                          () => _c.isCreatingCustomer.value
                              ? Center(
                                  child: Platform.isIOS
                                      ? const CupertinoActivityIndicator(
                                          color: Colors.white)
                                      : const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        ),
                                )
                              : const Text(
                                  'Add Customer',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildAmountHero() {
    return Column(
      children: [
        Align(
          alignment: Alignment.topRight,
          child: Column(
            children: [
              if (_c.isSent)
                Container(
                  margin: EdgeInsets.only(right: 16.w),
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF34A853),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: const AppText(
                    text: 'SENT',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              if (_c.isDraft)
                Container(
                  margin: EdgeInsets.only(right: 16.w),
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE4E7EC),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: const AppText(
                    text: 'DRAFT',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF667085),
                  ),
                ),
            ],
          ),
        ),
        Container(
          width: 56.w,
          height: 56.h,
          decoration: const BoxDecoration(
            color: Color(0xFF34A853),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, color: Colors.white, size: 30),
        ),
        SizedBox(height: 12.h),
        AppText(
          text: '\$${_c.totalPaid.value.toStringAsFixed(2)}',
          fontSize: 32,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF101828),
        ),
      ],
    );
  }

  Widget _buildMerchantInfo() {
    return Column(
      children: [
        AppText(
          text: _c.merchantName.value,
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF0094DA),
        ),
        SizedBox(height: 4.h),
        AppText(
          text: _c.receiptDate.value,
          fontSize: 12,
          color: const Color(0xFF667085),
        ),
        SizedBox(height: 2.h),
        AppText(
          text: 'ID: ${_c.receiptUid.value}',
          fontSize: 12,
          color: const Color(0xFF667085),
        ),
      ],
    );
  }

  Widget _buildTitleCard() {
    if (_c.receiptTitle.value.trim().isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE4E7EC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText(
            text: 'RECEIPT TITLE',
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Color(0xFF98A2B3),
          ),
          SizedBox(height: 6.h),
          AppText(
            text: _c.receiptTitle.value,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF101828),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerSection(BuildContext context) {
    if (_c.isSent) {
      return _buildCustomerInfoCard();
    }
    return _buildCustomerSearchCard(context);
  }

  Widget _buildCustomerInfoCard() {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE4E7EC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText(
            text: 'CUSTOMER INFORMATION',
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Color(0xFF98A2B3),
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              CircleAvatar(
                radius: 18.r,
                backgroundColor: const Color(0xFFE8F4FD),
                child: AppText(
                  text: _c.customerInitials.value.isNotEmpty
                      ? _c.customerInitials.value
                      : 'CU',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0094DA),
                ),
              ),
              SizedBox(width: 10.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    text: _c.customerName.value.isNotEmpty
                        ? _c.customerName.value
                        : 'No Customer Name',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF101828),
                  ),
                  AppText(
                    text: _c.customerEmail.value,
                    fontSize: 11,
                    color: const Color(0xFF667085),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerSearchCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE4E7EC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText(
            text: 'CUSTOMER INFORMATION',
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Color(0xFF98A2B3),
          ),
          SizedBox(height: 10.h),
          Obx(() {
            if (_c.selectedCustomer.value != null) {
              final c = _c.selectedCustomer.value!;
              return Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F6FB),
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: const Color(0xFFE4E7EC), width: 1),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18.r,
                      backgroundColor: const Color(0xFF0094DA),
                      child: AppText(
                        text: c.initials,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            text: c.name,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF101828),
                          ),
                          AppText(
                            text: c.email,
                            fontSize: 11,
                            color: const Color(0xFF667085),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: _c.changeCustomer,
                      child: const AppText(
                        text: 'Change',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0094DA),
                      ),
                    ),
                  ],
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const AppText(
                      text: 'Search Customer',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF667085),
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: _c.showAddCustomerModal,
                          child: const AppText(
                            text: "Can't find customer?  ",
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF667085),
                          ),
                        ),
                        GestureDetector(
                          onTap: _c.showAddCustomerModal,
                          child: const AppText(
                            text: "+ Add New",
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0094DA),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                TextField(
                  controller: _c.searchController,
                  onChanged: _c.onSearchChanged,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: const Color(0xFF101828),
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search customer name or email...',
                    hintStyle: TextStyle(
                      fontSize: 12.sp,
                      color: const Color(0xFFB0B8C1),
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFFB0B8C1),
                      size: 18,
                    ),
                    suffixIcon: Obx(() {
                      if (_c.isSearching.value) {
                        return Padding(
                          padding: EdgeInsets.all(12.w),
                          child: SizedBox(
                            width: 16.w,
                            height: 16.h,
                            child: Platform.isIOS
                                ? const CupertinoActivityIndicator()
                                : const CircularProgressIndicator(
                                    strokeWidth: 2),
                          ),
                        );
                      }
                      if (_c.searchController.text.isNotEmpty) {
                        return IconButton(
                          icon: const Icon(Icons.clear,
                              size: 18, color: Color(0xFF98A2B3)),
                          onPressed: () {
                            _c.searchController.clear();
                            _c.onSearchChanged('');
                          },
                        );
                      }
                      return const SizedBox.shrink();
                    }),
                    filled: true,
                    fillColor: const Color(0xFFF9FAFB),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 10.h,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: const BorderSide(color: Color(0xFFE4E7EC)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: const BorderSide(color: Color(0xFFE4E7EC)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: const BorderSide(
                        color: Color(0xFF0094DA),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                Obx(() {
                  if (_c.searchResults.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Container(
                    margin: EdgeInsets.only(top: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: const Color(0xFFE4E7EC)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: _c.searchResults.map((c) {
                        return InkWell(
                          onTap: () => _c.selectCustomer(c),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 10.h,
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 16.r,
                                  backgroundColor: const Color(0xFF0094DA),
                                  child: AppText(
                                    text: c.initials,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppText(
                                      text: c.name,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF101828),
                                    ),
                                    AppText(
                                      text: c.email,
                                      fontSize: 11,
                                      color: const Color(0xFF667085),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  );
                }),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPurchaseBreakdown() {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE4E7EC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText(
            text: 'PURCHASE BREAKDOWN',
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Color(0xFF98A2B3),
          ),
          SizedBox(height: 12.h),
          ..._c.purchaseItems.map((item) => _buildPurchaseRow(item)),
        ],
      ),
    );
  }

  Widget _buildPurchaseRow(PurchaseItem item) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  text: item.name,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF101828),
                ),
                SizedBox(height: 2.h),
                AppText(
                  text: item.subtitle,
                  fontSize: 11,
                  color: const Color(0xFF98A2B3),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AppText(
                text: '\$${item.amount.toStringAsFixed(2)}',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF101828),
              ),
              SizedBox(height: 2.h),
              AppText(
                text: item.qty,
                fontSize: 11,
                color: const Color(0xFF98A2B3),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTotals() {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE4E7EC)),
      ),
      child: Column(
        children: [
          _buildTotalRow(
            'Subtotal',
            '\$${_c.subtotal.value.toStringAsFixed(2)}',
            false,
          ),
          SizedBox(height: 6.h),
          _buildTotalRow(
            'Tax (${_c.taxPercentage.value.toInt()}%)',
            '\$${_c.taxAmount.value.toStringAsFixed(2)}',
            false,
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: const Divider(height: 1, color: Color(0xFFF2F4F7)),
          ),
          _buildTotalRow(
            'Total Paid',
            '\$${_c.totalPaid.value.toStringAsFixed(2)}',
            true,
          ),
        ],
      ),
    );
  }

  Widget _buildTotalRow(String label, String value, bool isTotal) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppText(
          text: label,
          fontSize: isTotal ? 15 : 13,
          fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
          color: isTotal ? const Color(0xFF101828) : const Color(0xFF667085),
        ),
        AppText(
          text: value,
          fontSize: isTotal ? 20 : 13,
          fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
          color: const Color(0xFF101828),
        ),
      ],
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: _c.isSent
            ? _buildSentBottomBar(context)
            : _buildDraftBottomBar(context),
      ),
    );
  }

  Widget _buildSentBottomBar(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () => Get.snackbar(
              'Share',
              'Sharing...',
              snackPosition: SnackPosition.BOTTOM,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.share_outlined,
                    color: Color(0xFF667085),
                    size: 22,
                  ),
                  SizedBox(height: 4.h),
                  const AppText(
                    text: 'SHARE RECEIPT',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF667085),
                  ),
                ],
              ),
            ),
          ),
        ),
        Container(width: 1, height: 40, color: const Color(0xFFE4E7EC)),
        Expanded(
          child: Obx(
            () => InkWell(
              onTap: _c.isDeleting.value
                  ? null
                  : () => _c.confirmDeleteReceipt(context),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                child: _c.isDeleting.value
                    ? Center(
                        child: SizedBox(
                          width: 20.w,
                          height: 20.h,
                          child: const CircularProgressIndicator(
                            color: Color(0xFFD92D20),
                            strokeWidth: 2,
                          ),
                        ),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.delete_outline_rounded,
                            color: Color(0xFFD92D20),
                            size: 22,
                          ),
                          SizedBox(height: 4.h),
                          const AppText(
                            text: 'DELETE RECEIPT',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFD92D20),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDraftBottomBar(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          // Delete Draft button
          Obx(
            () => InkWell(
              onTap: _c.isDeleting.value
                  ? null
                  : () => _c.confirmDeleteReceipt(context),
              borderRadius: BorderRadius.circular(14.r),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE4E2),
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: const Color(0xFFFDA29B)),
                ),
                child: _c.isDeleting.value
                    ? SizedBox(
                        width: 20.r,
                        height: 20.r,
                        child: const CircularProgressIndicator(
                          color: Color(0xFFD92D20),
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(
                        Icons.delete_outline_rounded,
                        color: const Color(0xFFD92D20),
                        size: 22.sp,
                      ),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          // Send Receipt Button
          Expanded(
            child: GestureDetector(
              onTap: _c.onSendDraft,
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 15.h),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF008DFE), Color(0xFF00D2FB)],
                  ),
                  borderRadius: BorderRadius.circular(50.r),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0094DA).withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Obx(
                  () => _c.isSendingDraft.value
                      ? Center(
                          child: Platform.isIOS
                              ? const CupertinoActivityIndicator(
                                  color: Colors.white)
                              : const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const AppText(
                              text: 'Send Receipt',
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                            SizedBox(width: 8.w),
                            const Icon(Icons.send, color: Colors.white, size: 16),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
