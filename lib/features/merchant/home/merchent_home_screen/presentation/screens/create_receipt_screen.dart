import 'package:rizipt_receipt_app/component/appbar/common_app_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/utils/constants/app_colors.dart';
import 'package:rizipt_receipt_app/component/text/common_text.dart';

import '../controller/create_receipt_controller.dart';

class CreateReceiptScreen extends StatefulWidget {
  const CreateReceiptScreen({super.key});

  @override
  State<CreateReceiptScreen> createState() => _CreateReceiptScreenState();
}

class _CreateReceiptScreenState extends State<CreateReceiptScreen> {
  late final CreateReceiptController _c;

  @override
  void initState() {
    super.initState();
    _c = Get.isRegistered<CreateReceiptController>()
        ? Get.find<CreateReceiptController>()
        : Get.put(CreateReceiptController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CommonAppBar(title: "Create Receipt",),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Customer Details ─────────────────────────────────────────
                _buildCustomerSection(),

                SizedBox(height: 20.h),

                // ── Line Items ───────────────────────────────────────────────
                _buildLineItemsSection(),

                SizedBox(height: 16.h),

                // ── Add Line Item button ─────────────────────────────────────
                _buildAddLineItemButton(),

                SizedBox(height: 20.h),

                // ── Total Calculation ────────────────────────────────────────
                _buildTotalCalculation(),

                SizedBox(height: 24.h),

                // ── Send Receipt button ──────────────────────────────────────
                _buildSendButton(),

                SizedBox(height: 32.h),
              ],
            ),
          ),
          // Customer Modal
          _buildCustomerModal(),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Customer Modal
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildCustomerModal() {
    return Obx(() {
      if (!_c.showCustomerModal.value) {
        return const SizedBox.shrink();
      }

      return Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Container(
          padding: EdgeInsets.all(20.w),
          width: 320.w,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Add New Customer',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF101828),
                    ),
                  ),
                  GestureDetector(
                    onTap: _c.hideAddCustomerModal,
                    child: Container(
                      width: 24,
                      height: 24,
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

              // Email field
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
                style: const TextStyle(fontSize: 14, color: Color(0xFF101828)),
                decoration: InputDecoration(
                  hintText: 'your.email@example.com',
                  hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
                  filled: true,
                  fillColor: const Color(0xFFF9FAFB),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: const BorderSide(color: Color(0xFF0094DA), width: 1.5),
                  ),
                ),
              ),

              SizedBox(height: 16.h),

              // Name field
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
                style: const TextStyle(fontSize: 14, color: Color(0xFF101828)),
                decoration: InputDecoration(
                  hintText: 'Hong Kong',
                  hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
                  filled: true,
                  fillColor: const Color(0xFFF9FAFB),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: const BorderSide(color: Color(0xFF0094DA), width: 1.5),
                  ),
                ),
              ),

              SizedBox(height: 24.h),

              // Add button
              GestureDetector(
                onTap: _c.addNewCustomer,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0094DA),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'Add',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // ─────────────────────────────────────────────────────────────────────────
  // AppBar
  // ─────────────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFF2F6FB),
      elevation: 0,
      centerTitle: true,
      leading: GestureDetector(
        onTap: () => Get.back(),
        child: Container(
          margin: EdgeInsets.only(left: 16.w),
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE4E7EC), width: 1),
          ),
          child: const Icon(Icons.chevron_left, color: Color(0xFF344054), size: 22),
        ),
      ),
      leadingWidth: 60.w,
      title: const AppText(
        text: 'Create Receipt',
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Color(0xFF101828),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Customer section
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildCustomerSection() {
    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const AppText(
                text: 'Customer Details',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.titleColor,
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Color(0xFF09760D).withOpacity(0.09),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const AppText(
                  text: 'Required',
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Color(0xff09760D),
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),

          // Search + Add New row
          Obx(() {
            if (_c.selectedCustomer.value != null) {
              return _buildSelectedCustomerTile();
            }
            return Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const AppText(
                      text: 'Search Customer',
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.secondaryText,
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: _c.showAddCustomerModal,
                          child: const AppText(
                            text: "Can't find customer?  ",
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: AppColors.secondaryText,
                          ),
                        ),
                        GestureDetector(
                          onTap: _c.showAddCustomerModal,
                          child: const AppText(
                            text: "Add New",
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xff09760D),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                _buildSearchField(),
                SizedBox(height: 8.h),
                _buildSearchResults(),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _c.searchController,
      onChanged: _c.onSearchChanged,
      style: const TextStyle(fontSize: 14, color: Color(0xFF101828)),
      decoration: InputDecoration(
        hintText: 'Search here...',
        hintStyle: const TextStyle(fontSize: 12, color: Color(0xFFB0B8C1)),
        prefixIcon: const Icon(Icons.search, color: Color(0xFFB0B8C1), size: 20),
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.r),
          borderSide: const BorderSide(color: Color(0xFFE4E7EC), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.r),
          borderSide: const BorderSide(color: Color(0xFFE4E7EC), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.r),
          borderSide: const BorderSide(color: Color(0xFF0094DA), width: 1.5),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    return Obx(() {
      if (!_c.isSearching.value || _c.searchResults.isEmpty) {
        return const SizedBox.shrink();
      }
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: const Color(0xFFE4E7EC), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: _c.searchResults.map((customer) {
            return InkWell(
              onTap: () => _c.selectCustomer(customer),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18.r,
                      backgroundColor: const Color(0xFF0094DA),
                      child: Text(
                        customer.initials,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(customer.name,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF101828))),
                        AppText(
                          text: customer.email,
                          fontSize: 11,
                          color: Color(0xFF667085),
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
    });
  }

  Widget _buildSelectedCustomerTile() {
    final customer = _c.selectedCustomer.value!;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F6FB),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: const Color(0xFFE4E7EC), width: 1),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20.r,
            backgroundColor: const Color(0xFF0094DA),
            child: AppText(
              text: customer.initials,
              fontSize: 13,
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
                  text: customer.name,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF101828),
                ),
                AppText(
                  text: customer.email,
                  fontSize: 11,
                  color: Color(0xFF667085),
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

  // ─────────────────────────────────────────────────────────────────────────
  // Line items section
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildLineItemsSection() {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const AppText(
                text: 'Line Items',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF101828),
              ),
              AppText(
                text: '${_c.lineItems.length} items added',
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Color(0xFF667085),
              ),
            ],
          ),

          SizedBox(height: 10.h),

          // Items
          ...List.generate(
            _c.lineItems.length,
                (index) => _buildLineItemCard(index),
          ),
        ],
      );
    });
  }

  Widget _buildLineItemCard(int index) {
    final item = _c.lineItems[index];

    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Color(0xff0094DA).withOpacity(0.6),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFE4E7EC), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Item name label + remove
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const AppText(
                text: 'Item Name',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.secondaryText,
              ),
              if (_c.lineItems.length > 1)
                GestureDetector(
                  onTap: () => _c.removeLineItem(index),
                  child: const Icon(Icons.close, size: 16, color: Color(0xFF667085)),
                ),
            ],
          ),

          SizedBox(height: 6.h),

          // Item name field
          Obx(() => _buildInputField(
            initialValue: item.itemName.value,
            hintText: 'Enter item name...',
            onChanged: (v) => _c.updateItemName(index, v),
          )),

          SizedBox(height: 10.h),

          // Qty + Price row
          Row(
            children: [
              // Qty
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppText(
                      text: 'Qty',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF667085),
                    ),
                    SizedBox(height: 6.h),
                    Obx(() => _buildInputField(
                      initialValue: item.qty.value == 0 ? '' : '${item.qty.value}',
                      hintText: '0',
                      keyboardType: TextInputType.number,
                      onChanged: (v) => _c.updateQty(index, v),
                    )),
                  ],
                ),
              ),

              SizedBox(width: 12.w),

              // Price
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppText(
                      text: 'Price',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF667085),
                    ),
                    SizedBox(height: 6.h),
                    Obx(() => _buildInputField(
                      initialValue: item.price.value == 0.0 ? '' : item.price.value.toStringAsFixed(2),
                      hintText: '\$ 00.00',
                      keyboardType: TextInputType.number,
                      onChanged: (v) => _c.updatePrice(index, v),
                      prefix: '\$ ',
                    )),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required String initialValue,
    required String hintText,
    required Function(String) onChanged,
    TextInputType keyboardType = TextInputType.text,
    String? prefix,
  }) {
    return TextFormField(
      initialValue: initialValue.isEmpty ? null : initialValue,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 13, color: Color(0xFF101828)),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFB0B8C1)),
        prefixText: prefix,
        prefixStyle: const TextStyle(fontSize: 13, color: Color(0xFF101828)),
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: const BorderSide(color: Color(0xFFE4E7EC), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: const BorderSide(color: Color(0xFFE4E7EC), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: const BorderSide(color: Color(0xFF0094DA), width: 1.5),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Add Line Item button
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildAddLineItemButton() {
    return GestureDetector(
      onTap: _c.addLineItem,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 14.h),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: AppColors.titleColor,
            width: 1.5,
            // dashed effect via strokeAlign
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                color: AppColors.titleColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 14),
            ),
            SizedBox(width: 8.w),
            const Text(
              'Add Line Item',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.titleColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildData(){
    return Obx(() {
      final customer = _c.selectedCustomer.value;
      if (customer == null) {
        return const SizedBox.shrink();
      }

      return Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar circle with initials
            Container(
              width: 44.w,
              height: 44.h,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F4FD),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                customer.initials,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0094DA),
                ),
              ),
            ),

            SizedBox(width: 12.w),

            // Name + email
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    customer.name,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF101828),
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    customer.email,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF98A2B3),
                    ),
                  ),
                ],
              ),
            ),

            // Change button
            GestureDetector(
              onTap: _c.changeCustomer,
              child: Text(
                'Change',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFF5A623),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Total calculation card
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildTotalCalculation() {
    return Obx(() => Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.primaryColor,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Calculation',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),

          SizedBox(height: 14.h),

          // Subtotal
          _buildTotalRow(
            label: 'Subtotal',
            value: '\$${_c.subtotal.toStringAsFixed(2)}',
            isGrand: false,
          ),

          SizedBox(height: 8.h),

          // Tax
          _buildTotalRow(
            label: 'Tax (${(_c.taxRate * 100).toInt()}%)',
            value: '\$${_c.taxAmount.toStringAsFixed(2)}',
            isGrand: false,
          ),

          Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: const Divider(height: 1, color: Color(0xFFF2F4F7)),
          ),

          // Grand total
          const Text(
            'Grand Total',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${_c.grandTotal.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    ));
  }

  Widget _buildTotalRow({
    required String label,
    required String value,
    required bool isGrand,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isGrand ? 15 : 14,
            fontWeight: isGrand ? FontWeight.w700 : FontWeight.w400,
            color: isGrand ? AppColors.white : Colors.white,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isGrand ? 15 : 14,
            fontWeight: isGrand ? FontWeight.w700 : FontWeight.w600,
            color: isGrand ? Colors.white : Colors.white,
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Send receipt button
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildSendButton() {
    return GestureDetector(
      onTap: _c.onSendReceipt,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFF008DFE),
              Color(0xFF00BCFC),
              Color(0xFF00D2FB),
            ],
          ),
          borderRadius: BorderRadius.circular(50.r),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0094DA).withOpacity(0.30),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Text(
              'Send Receipt',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.send, color: Colors.white, size: 18),
          ],
        ),
      ),
    );
  }
}
