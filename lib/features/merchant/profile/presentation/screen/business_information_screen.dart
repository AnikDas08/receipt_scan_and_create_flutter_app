// lib/features/merchant/business/presentation/screen/business_information_screen.dart

import 'dart:io';

import 'package:rizipt_receipt_app/component/appbar/common_app_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/component/button/common_button.dart';
import 'package:rizipt_receipt_app/utils/app_snackbar.dart';
import 'package:rizipt_receipt_app/utils/constants/app_colors.dart';

import '../controller/business_information_controller.dart';

class BusinessInformationScreen extends StatelessWidget {
  const BusinessInformationScreen({super.key});

  static const Color _bgColor = Color(0xFFEFF6FF);
  static const Color _fieldBg = Colors.white;
  static const Color _borderColor = Color(0xFFE8E8E8);
  static const Color _labelColor = Color(0xFF1A1A1A);
  static const Color _requiredRed = Color(0xFFE53935);
  static const Color _hintColor = Color(0xFFBDBDBD);
  static const Color _iconColor = Color(0xFFBDBDBD);
  static const Color _textColor = Color(0xFF1A1A1A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffE6F3FA),
      appBar: CommonAppBar(title: "Business Information",),
      body: GetBuilder<BusinessInformationController>(
        init: BusinessInformationController(),
        builder: (controller) => Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding:
                EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Owner Name
                    _FieldLabel(label: 'Ownar Name', required: true),
                    SizedBox(height: 6.h),
                    _InputField(
                      controller: controller.ownerNameController,
                      hintText: 'Global Merchant',
                    ),

                    SizedBox(height: 14.h),

                    // Email
                    _FieldLabel(label: 'Email', required: true),
                    SizedBox(height: 6.h),
                    _InputField(
                      controller: controller.emailController,
                      hintText: 'your.email@example.com',
                      prefixIcon: Icon(
                        Icons.mail_outline_rounded,
                        size: 18.sp,
                        color: _iconColor,
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),

                    SizedBox(height: 14.h),

                    // Business Type
                    _FieldLabel(label: 'Business Type', required: true),
                    SizedBox(height: 6.h),
                    _DropdownField(controller: controller),

                    SizedBox(height: 14.h),

                    // Business Description
                    _FieldLabel(label: 'Business Description', required: false),
                    SizedBox(height: 6.h),
                    _InputField(
                      controller: controller.businessDescriptionController,
                      hintText: 'Describe your business...',
                      maxLines: 3,
                    ),

                    SizedBox(height: 14.h),

                    // Address
                    _FieldLabel(label: 'Address', required: true),
                    SizedBox(height: 6.h),
                    _InputField(
                      controller: controller.addressController,
                      hintText: 'Enter your address',
                      prefixIcon: Icon(
                        Icons.location_on_outlined,
                        size: 18.sp,
                        color: _iconColor,
                      ),
                    ),

                    SizedBox(height: 14.h),

                    // Trade License
                    _FieldLabel(label: 'Trade License', required: false),
                    SizedBox(height: 6.h),
                    _TradeLicenseCard(controller: controller),

                    SizedBox(height: 14.h),

                    // Support Line
                    _FieldLabel(label: 'Support Line', required: false),
                    SizedBox(height: 6.h),
                    _InputField(
                      controller: controller.supportLineController,
                      hintText: '+1 (555) 000-0000',
                      keyboardType: TextInputType.phone,
                    ),

                    SizedBox(height: 28.h),

                    AppButton(
                        titleText: "Save Change",
                      isGradient: true,
                      gradientColors: AppColors.buttonGradient,
                      onTap: (){
                          Get.back();
                          AppSnackbar.success(title: "Success", message: "Business Information Updated Successfully");
                      },
                    ),

                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// App Bar
// ─────────────────────────────────────────────────────────────────────────────
class _AppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFEFF6FF),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8.h,
        bottom: 12.h,
        left: 16.w,
        right: 16.w,
      ),
      child: Row(
        children: [
          // back button
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              width: 36.w,
              height: 36.h,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.chevron_left_rounded,
                size: 22.sp,
                color: const Color(0xFF1A1A1A),
              ),
            ),
          ),

          // centred title
          Expanded(
            child: Text(
              'Business Information',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1A1A1A),
              ),
            ),
          ),

          // balance spacer
          SizedBox(width: 36.w),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Field Label  (with optional red asterisk)
// ─────────────────────────────────────────────────────────────────────────────
class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, required this.required});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF1A1A1A),
        ),
        children: [
          TextSpan(text: label),
          if (required)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: Color(0xFFE53935)),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reusable input field
// ─────────────────────────────────────────────────────────────────────────────
class _InputField extends StatelessWidget {
  const _InputField({
    required this.controller,
    this.hintText = '',
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
    this.prefixIcon,
  });

  final TextEditingController controller;
  final String hintText;
  final int maxLines;
  final TextInputType keyboardType;
  final Widget? prefixIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all
          (color: Colors.transparent
        ),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: TextStyle(
          fontSize: 14.sp,
          color: const Color(0xFF1A1A1A),
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            fontSize: 14.sp,
            color: const Color(0xFFBDBDBD),
          ),
          prefixIcon: prefixIcon,
          prefixIconConstraints:
          prefixIcon != null ? BoxConstraints(minWidth: 42.w) : null,
          contentPadding: EdgeInsets.symmetric(
            horizontal: prefixIcon != null ? 0 : 14.w,
            vertical: 13.h,
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Business Type Dropdown
// ─────────────────────────────────────────────────────────────────────────────
class _DropdownField extends StatelessWidget {
  const _DropdownField({required this.controller});

  final BusinessInformationController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: controller.selectedBusinessType,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down_rounded,
              size: 22.sp, color: const Color(0xFF9E9E9E)),
          style: TextStyle(
            fontSize: 14.sp,
            color: const Color(0xFF1A1A1A),
          ),
          onChanged: controller.onBusinessTypeChanged,
          items: controller.businessTypes
              .map((type) => DropdownMenuItem(
            value: type,
            child: Text(type),
          ))
              .toList(),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Trade License image card
// ─────────────────────────────────────────────────────────────────────────────
class _TradeLicenseCard extends StatelessWidget {
  const _TradeLicenseCard({required this.controller});

  final BusinessInformationController controller;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: controller.pickTradeLicense,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10.r),
        child: SizedBox(
          height: 140.h,
          width: double.infinity,
          child: controller.tradeLicenseImage != null
              ? Image.file(controller.tradeLicenseImage!, fit: BoxFit.cover)
              : Image.asset(
            'assets/images/temp_offer_image.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              color: const Color(0xFFD9D9D9),
              child: Center(
                child: Icon(
                  Icons.image_outlined,
                  color: Colors.white54,
                  size: 36.sp,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
