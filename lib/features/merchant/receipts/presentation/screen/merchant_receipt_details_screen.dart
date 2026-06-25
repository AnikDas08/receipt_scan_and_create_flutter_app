import 'package:rizipt_receipt_app/component/appbar/common_app_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/component/text/common_text.dart';
import 'package:rizipt_receipt_app/features/merchant/home/merchent_home_screen/presentation/controller/merchant_home_controller.dart';
import '../../../../../../utils/constants/app_colors.dart';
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
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              child: Column(
                children: [
                  // ── Amount + status hero ─────────────────────────────
                  _buildAmountHero(),

                  SizedBox(height: 16.h),

                  // ── Merchant info ────────────────────────────────────
                  _buildMerchantInfo(),

                  SizedBox(height: 12.h),

                  // ── Customer section (search for draft, info for sent)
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
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Amount hero — green check icon + amount
  // ─────────────────────────────────────────────────────────────────────────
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
          text: '\$${_c.totalPaid.toStringAsFixed(2)}',
          fontSize: 32,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF101828),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Merchant info — name, date, ID
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildMerchantInfo() {
    return Column(
      children: [
        AppText(
          text: _c.merchantName,
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF0094DA),
        ),
        SizedBox(height: 4.h),
        AppText(
          text: _c.receiptDate,
          fontSize: 12,
          color: const Color(0xFF667085),
        ),
        SizedBox(height: 2.h),
        AppText(
          text: 'ID: ${_c.receiptId}',
          fontSize: 12,
          color: const Color(0xFF667085),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Customer section
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildCustomerSection(BuildContext context) {
    if (_c.isSent) {
      return _buildCustomerInfoCard();
    }
    return _buildCustomerSearchCard(context);
  }

  // Sent — static customer info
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
                  text: 'JA',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0094DA),
                ),
              ),
              SizedBox(width: 10.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppText(
                    text: 'Julian Alexander',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF101828),
                  ),
                  const AppText(
                    text: 'julian.a@designcorp.com',
                    fontSize: 11,
                    color: Color(0xFF667085),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Draft — searchable customer picker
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
              return Row(
                children: [
                  CircleAvatar(
                    radius: 18.r,
                    backgroundColor: const Color(0xFFE8F4FD),
                    child: AppText(
                      text: c.initials,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0094DA),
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
                    onTap: () => _c.selectedCustomer.value = null,
                    child: const Icon(
                      Icons.close,
                      size: 16,
                      color: Color(0xFF667085),
                    ),
                  ),
                ],
              );
            }

            return Column(
              children: [
                // Search + Add New row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const AppText(
                      text: 'Search Customer',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF667085),
                    ),
                    GestureDetector(
                      onTap: () => _c.showAddNewCustomerPopup(context),
                      child: const AppText(
                        text: '+ Add New',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0094DA),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),

                // Search field
                TextField(
                  controller: _c.searchController,
                  onChanged: _c.onSearchChanged,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: const Color(0xFF101828),
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search here...',
                    hintStyle: TextStyle(
                      fontSize: 13.sp,
                      color: const Color(0xFFB0B8C1),
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFFB0B8C1),
                      size: 18,
                    ),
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

                // Results dropdown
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
                          color: Colors.black.withOpacity(0.05),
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

  // ─────────────────────────────────────────────────────────────────────────
  // Purchase breakdown
  // ─────────────────────────────────────────────────────────────────────────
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

  // ─────────────────────────────────────────────────────────────────────────
  // Totals
  // ─────────────────────────────────────────────────────────────────────────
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
            '\$${_c.subtotal.toStringAsFixed(2)}',
            false,
          ),
          SizedBox(height: 6.h),
          _buildTotalRow(
            'Tax (${(_c.taxRate * 100).toInt()}%)',
            '\$${_c.taxAmount.toStringAsFixed(2)}',
            false,
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: const Divider(height: 1, color: Color(0xFFF2F4F7)),
          ),
          _buildTotalRow(
            'Total Paid',
            '\$${_c.totalPaid.toStringAsFixed(2)}',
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

  // ─────────────────────────────────────────────────────────────────────────
  // Bottom action bar
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildBottomBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: _c.isSent ? _buildSentBottomBar() : _buildDraftBottomBar(),
      ),
    );
  }

  // Sent: Share Receipt | Print PDF
  Widget _buildSentBottomBar() {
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
          child: InkWell(
            onTap: _c.onPrintPdf,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.print_outlined,
                    color: Color(0xFF667085),
                    size: 22,
                  ),
                  SizedBox(height: 4.h),
                  const AppText(
                    text: 'PRINT PDF',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF667085),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Draft: Send Receipt button
  Widget _buildDraftBottomBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: GestureDetector(
        onTap: _c.onSendDraft,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 15.h),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF008DFE), Color(0xFF00D2FB)],
            ),
            borderRadius: BorderRadius.circular(50.r),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0094DA).withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Row(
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
    );
  }
}
