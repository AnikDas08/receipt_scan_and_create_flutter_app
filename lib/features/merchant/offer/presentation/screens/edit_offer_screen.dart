// lib/features/merchant/offer/presentation/screen/edit_offer_screen.dart

import 'dart:io';

import 'package:rizipt_receipt_app/component/appbar/common_app_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/component/button/common_button.dart';
import 'package:rizipt_receipt_app/utils/app_snackbar.dart';
import 'package:rizipt_receipt_app/utils/constants/app_colors.dart';

import '../controller/edit_offer_controller.dart';

class EditOfferScreen extends StatelessWidget {
  const EditOfferScreen({super.key});

  // ── palette ───────────────────────────────────────────────────────────────
  static const Color _bgColor = Color(0xFFEFF6FF);
  static const Color _accentBlue = Color(0xFF007AFF);
  static const Color _accentCyan = Color(0xFF00AEEF);
  static const Color _labelGrey = Color(0xFF9E9E9E);
  static const Color _textDark = Color(0xFF1A1A1A);
  static const Color _fieldBg = Colors.white;
  static const Color _borderColor = Color(0xFFE0E0E0);
  static const Color _deleteRed = Color(0xFFE53935);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffE6F3FA),
      appBar: CommonAppBar(title: "Edit Coupon",),
      body: GetBuilder<EditOfferController>(
        init: EditOfferController(),
        builder: (controller) => Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding:
                EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // title line: "Update your campaign"
                    _HeadlineRow(),

                    SizedBox(height: 6.h),

                    // subtitle
                    Text(
                      'Modify the details of your "Summer Solstice Special" and reach more customers.',
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: AppColors.secondaryText,
                        height: 1.5,
                        fontWeight: FontWeight.w400
                      ),
                    ),

                    SizedBox(height: 20.h),

                    // ── image picker card ─────────────────────────────────
                    _ImagePickerCard(controller: controller),

                    SizedBox(height: 20.h),

                    // ── Offer Title field ─────────────────────────────────
                    _FieldLabel(label: 'Coupon Title'),
                    SizedBox(height: 6.h),
                    _InputField(
                      controller: controller.titleController,
                      hintText: 'e.g. Summer Solstice Special',
                    ),

                    SizedBox(height: 16.h),

                    // ── Description field ─────────────────────────────────
                    _FieldLabel(label: 'Description'),
                    SizedBox(height: 6.h),
                    _InputField(
                      controller: controller.descriptionController,
                      hintText: 'Describe your offer...',
                      maxLines: 3,
                    ),

                    SizedBox(height: 16.h),

                    // ── Discount % + Expiry Date (side by side) ───────────
                    Row(
                      children: [
                        // Discount %
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _FieldLabel(label: 'Discount %'),
                              SizedBox(height: 6.h),
                              _DiscountField(
                                  controller: controller.discountController),
                            ],
                          ),
                        ),

                        SizedBox(width: 12.w),

                        // Expiry Date
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _FieldLabel(label: 'Expiry Date'),
                              SizedBox(height: 6.h),
                              _InputField(
                                controller: controller.expiryController,
                                hintText: 'MM/DD/YYYY',
                                keyboardType: TextInputType.datetime,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 32.h),

                    AppButton(
                        titleText: "Save Change",
                      isGradient: true,
                      gradientColors: AppColors.buttonGradient,
                      onTap: (){
                          Get.back();
                          AppSnackbar.success(title: "Successful", message: "Change you offer here");
                      },
                    ),

                    SizedBox(height: 12.h),

                    // ── Delete Offer button ───────────────────────────────
                    _DeleteButton(controller: controller),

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

class _HeadlineRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: 24.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.titleColor,
        ),
        children: const [
          TextSpan(
              text: 'Update your ',
          ),
          TextSpan(
            text: 'campaign',
            style: TextStyle(color: Color(0xFF00AEEF)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Image picker card
// ─────────────────────────────────────────────────────────────────────────────
class _ImagePickerCard extends StatelessWidget {
  const _ImagePickerCard({required this.controller});
  final EditOfferController controller;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: Stack(
        children: [
          // image
          SizedBox(
            height: 180.h,
            width: double.infinity,
            child: controller.pickedImage != null
                ? Image.file(controller.pickedImage!, fit: BoxFit.cover)
                : Image.asset(
              'assets/images/temp_offer_image.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFF1C1C1E),
                child: Icon(Icons.image_outlined,
                    color: Colors.white38, size: 40.sp),
              ),
            ),
          ),

          // dark overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.10),
                    Colors.black.withOpacity(0.45),
                  ],
                ),
              ),
            ),
          ),

          // "Change Image" pill — bottom-right
          Positioned(
            bottom: 12.h,
            right: 12.w,
            child: GestureDetector(
              onTap: controller.changeImage,
              child: Container(
                padding:
                EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.55),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.camera_alt_outlined,
                        size: 14.sp, color: Colors.white),
                    SizedBox(width: 5.w),
                    Text(
                      'Change Image',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reusable field label
// ─────────────────────────────────────────────────────────────────────────────
class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12.sp,
        color: const Color(0xFF9E9E9E),
        fontWeight: FontWeight.w400,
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
    this.suffixText,
  });

  final TextEditingController controller;
  final String hintText;
  final int maxLines;
  final TextInputType keyboardType;
  final String? suffixText;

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
          suffixText: suffixText,
          suffixStyle: TextStyle(
            fontSize: 14.sp,
            color: const Color(0xFF9E9E9E),
            fontWeight: FontWeight.w500,
          ),
          contentPadding:
          EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          border: InputBorder.none,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Discount field with trailing "%" suffix
// ─────────────────────────────────────────────────────────────────────────────
class _DiscountField extends StatelessWidget {
  const _DiscountField({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: TextStyle(
                fontSize: 14.sp,
                color: const Color(0xFF1A1A1A),
              ),
              decoration: InputDecoration(
                hintText: '0',
                hintStyle: TextStyle(
                  fontSize: 14.sp,
                  color: const Color(0xFFBDBDBD),
                ),
                contentPadding:
                EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                border: InputBorder.none,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(right: 14.w),
            child: Text(
              '%',
              style: TextStyle(
                fontSize: 14.sp,
                color: const Color(0xFF9E9E9E),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Save Changes button
// ─────────────────────────────────────────────────────────────────────────────
class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.controller});
  final EditOfferController controller;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: controller.isSaving ? null : controller.saveChanges,
      child: Container(
        width: double.infinity,
        height: 52.h,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF007AFF), Color(0xFF00AEEF)],
          ),
          borderRadius: BorderRadius.circular(30.r),
        ),
        child: Center(
          child: controller.isSaving
              ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
                strokeWidth: 2, color: Colors.white),
          )
              : Text(
            'Save Changes',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Delete Offer button
// ─────────────────────────────────────────────────────────────────────────────
class _DeleteButton extends StatelessWidget {
  const _DeleteButton({required this.controller});
  final EditOfferController controller;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: controller.isDeleting ? null : controller.deleteOffer,
      child: Container(
        width: double.infinity,
        height: 52.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30.r),
          border: Border.all(color: const Color(0xFFE53935), width: 1.5),
        ),
        child: Center(
          child: controller.isDeleting
              ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
                strokeWidth: 2, color: Color(0xFFE53935)),
          )
              : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.delete_outline_rounded,
                  size: 18.sp, color: const Color(0xFFE53935)),
              SizedBox(width: 6.w),
              Text(
                'Delete Coupon Permanentely',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFE53935),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}