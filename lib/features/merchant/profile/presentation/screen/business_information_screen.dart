// lib/features/merchant/business/presentation/screen/business_information_screen.dart

import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/component/appbar/common_app_bar.dart';
import 'package:rizipt_receipt_app/component/button/common_button.dart';
import 'package:rizipt_receipt_app/component/image/common_image.dart';
import 'package:rizipt_receipt_app/component/image/full_screen_image_viewer.dart';
import 'package:rizipt_receipt_app/utils/constants/app_colors.dart';

import '../controller/business_information_controller.dart';

class BusinessInformationScreen extends StatelessWidget {
  const BusinessInformationScreen({super.key});

  static const Color _iconColor = Color(0xFFBDBDBD);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffE6F3FA),
      appBar: const CommonAppBar(title: "Business Information"),
      body: GetBuilder<BusinessInformationController>(
        init: BusinessInformationController(),
        builder: (controller) {
          if (controller.isLoadingData) {
            return Center(
              child: Platform.isIOS
                  ? const CupertinoActivityIndicator()
                  : const CircularProgressIndicator(),
            );
          }

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Owner Name
                      const _FieldLabel(label: 'Owner Name', required: true),
                      SizedBox(height: 6.h),
                      _InputField(
                        controller: controller.ownerNameController,
                        hintText: 'Global Merchant',
                      ),

                      SizedBox(height: 14.h),

                      // Email
                      const _FieldLabel(label: 'Email', required: true),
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

                      // Business Name
                      const _FieldLabel(label: 'Business Name', required: true),
                      SizedBox(height: 6.h),
                      _InputField(
                        controller: controller.businessNameController,
                        hintText: 'Enter business name',
                        prefixIcon: Icon(
                          Icons.storefront_outlined,
                          size: 18.sp,
                          color: _iconColor,
                        ),
                      ),

                      SizedBox(height: 14.h),

                      // Business Type
                      const _FieldLabel(label: 'Business Type', required: true),
                      SizedBox(height: 6.h),
                      _DropdownField(controller: controller),

                      SizedBox(height: 14.h),

                      // Business Description
                      const _FieldLabel(
                        label: 'Business Description',
                        required: false,
                      ),
                      SizedBox(height: 6.h),
                      _InputField(
                        controller: controller.businessDescriptionController,
                        hintText: 'Describe your business...',
                        maxLines: 3,
                      ),

                      SizedBox(height: 14.h),

                      // Address
                      const _FieldLabel(label: 'Address', required: true),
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
                      const _FieldLabel(
                        label: 'Trade License',
                        required: false,
                      ),
                      SizedBox(height: 6.h),
                      _TradeLicenseCard(controller: controller),

                      SizedBox(height: 14.h),

                      // Support Line
                      const _FieldLabel(
                        label: 'Support Line',
                        required: false,
                      ),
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
                        isLoading: controller.isSaving,
                        gradientColors: AppColors.buttonGradient,
                        onTap: () {
                          if (!controller.isSaving) {
                            controller.saveChanges();
                          }
                        },
                      ),

                      SizedBox(height: 24.h),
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
        border: Border.all(color: Colors.transparent),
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
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 22.sp,
            color: const Color(0xFF9E9E9E),
          ),
          style: TextStyle(
            fontSize: 14.sp,
            color: const Color(0xFF1A1A1A),
          ),
          onChanged: controller.onBusinessTypeChanged,
          items: controller.businessTypes
              .map(
                (type) => DropdownMenuItem(
                  value: type,
                  child: Text(type),
                ),
              )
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
    return Container(
      width: double.infinity,
      height: 140.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Stack(
        children: [
          // Trade License Image (clickable to view full screen)
          GestureDetector(
            onTap: () {
              FullScreenImageViewer.open(
                imageFile: controller.tradeLicenseImage,
                imageSrc: controller.tradeLicenseUrl.isNotEmpty
                    ? controller.tradeLicenseUrl
                    : 'assets/images/temp_offer_image.png',
                defaultImage: 'assets/images/temp_offer_image.png',
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: SizedBox(
                height: 140.h,
                width: double.infinity,
                child: controller.tradeLicenseImage != null
                    ? Image.file(
                        controller.tradeLicenseImage!,
                        fit: BoxFit.cover,
                      )
                    : CommonImage(
                        imageSrc: controller.tradeLicenseUrl.isNotEmpty
                            ? controller.tradeLicenseUrl
                            : 'assets/images/temp_offer_image.png',
                        defaultImage: 'assets/images/temp_offer_image.png',
                        fill: BoxFit.cover,
                      ),
              ),
            ),
          ),

          // Edit button on top right corner (only this button triggers image selection)
          Positioned(
            top: 8.h,
            right: 8.w,
            child: GestureDetector(
              onTap: controller.pickTradeLicense,
              child: Container(
                padding: EdgeInsets.all(6.r),
                decoration: BoxDecoration(
                  color: const Color(0xFF0094DA),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.edit,
                  size: 16.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
