// lib/features/merchant/offer/presentation/screen/edit_offer_screen.dart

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

import '../controller/edit_offer_controller.dart';

class EditOfferScreen extends StatelessWidget {
  const EditOfferScreen({super.key, this.couponId});

  final String? couponId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffE6F3FA),
      appBar: const CommonAppBar(title: "Edit Coupon"),
      body: GetBuilder<EditOfferController>(
        init: EditOfferController()..initCoupon(couponId),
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
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // headline line
                      const _HeadlineRow(),

                      SizedBox(height: 6.h),

                      // subtitle
                      Text(
                        'Modify the details of your campaign and reach more customers.',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.secondaryText,
                          height: 1.5,
                          fontWeight: FontWeight.w400,
                        ),
                      ),

                      SizedBox(height: 20.h),

                      // ── image picker card ─────────────────────────────────
                      _ImagePickerCard(controller: controller),

                      SizedBox(height: 20.h),

                      // ── Coupon Title field ────────────────────────────────
                      const _FieldLabel(label: 'Coupon Title'),
                      SizedBox(height: 6.h),
                      _InputField(
                        controller: controller.titleController,
                        hintText: 'e.g. Summer Solstice Special',
                      ),

                      SizedBox(height: 16.h),

                      // ── Description field ─────────────────────────────────
                      const _FieldLabel(label: 'Description'),
                      SizedBox(height: 6.h),
                      _InputField(
                        controller: controller.descriptionController,
                        hintText: 'Describe your offer...',
                        maxLines: 3,
                      ),

                      SizedBox(height: 16.h),

                      // ── Coupon Code field ─────────────────────────────────
                      const _FieldLabel(label: 'Coupon Code'),
                      SizedBox(height: 6.h),
                      _InputField(
                        controller: controller.codeController,
                        hintText: 'e.g. SUMMER20',
                      ),

                      SizedBox(height: 16.h),

                      // ── Discount Percentage slider ─────────────────────────
                      _DiscountSlider(controller: controller),

                      SizedBox(height: 16.h),

                      // ── Start Date ─────────────────────────────────────────
                      const _FieldLabel(label: 'Start Date'),
                      SizedBox(height: 6.h),
                      _DateField(
                        controller: controller.startDateController,
                        onTap: () => controller.pickStartDate(context),
                      ),

                      SizedBox(height: 16.h),

                      // ── Expiry Date ────────────────────────────────────────
                      const _FieldLabel(label: 'Expiry Date'),
                      SizedBox(height: 6.h),
                      _DateField(
                        controller: controller.expiryController,
                        onTap: () => controller.pickExpiryDate(context),
                      ),

                      SizedBox(height: 32.h),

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

                      SizedBox(height: 12.h),

                      // ── Delete Offer button ───────────────────────────────
                      _DeleteButton(controller: controller),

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

class _HeadlineRow extends StatelessWidget {
  const _HeadlineRow();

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
          // image (tappable for full screen)
          GestureDetector(
            onTap: () {
              FullScreenImageViewer.open(
                imageFile: controller.pickedImage,
                imageSrc: controller.imageUrl.isNotEmpty
                    ? controller.imageUrl
                    : 'assets/images/temp_offer_image.png',
                defaultImage: 'assets/images/temp_offer_image.png',
              );
            },
            child: SizedBox(
              height: 180.h,
              width: double.infinity,
              child: controller.pickedImage != null
                  ? Image.file(controller.pickedImage!, fit: BoxFit.cover)
                  : CommonImage(
                      imageSrc: controller.imageUrl.isNotEmpty
                          ? controller.imageUrl
                          : 'assets/images/temp_offer_image.png',
                      defaultImage: 'assets/images/temp_offer_image.png',
                      fill: BoxFit.cover,
                    ),
            ),
          ),

          // dark overlay
          Positioned.fill(
            child: IgnorePointer(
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
  });

  final TextEditingController controller;
  final String hintText;
  final int maxLines;
  final TextInputType keyboardType;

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
          contentPadding:
              EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          border: InputBorder.none,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Discount percentage slider (matching Create Coupon style)
// ─────────────────────────────────────────────────────────────────────────────
class _DiscountSlider extends StatelessWidget {
  const _DiscountSlider({required this.controller});
  final EditOfferController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: const Color(0xff8AEAFD).withOpacity(0.4),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Discount Percentage',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF344054),
                  ),
                ),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text:
                            '${controller.discountPercentage.value.toInt()}',
                        style: TextStyle(
                          fontSize: 28.sp,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF101828),
                        ),
                      ),
                      TextSpan(
                        text: ' %',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF101828),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: const Color(0xFF0094DA),
                inactiveTrackColor: const Color(0xFFB6D9F0),
                thumbColor: const Color(0xFF0094DA),
                thumbShape:
                    const RoundSliderThumbShape(enabledThumbRadius: 10),
                overlayShape:
                    const RoundSliderOverlayShape(overlayRadius: 18),
                trackHeight: 4,
              ),
              child: Slider(
                value: controller.discountPercentage.value,
                min: 5,
                max: 75,
                onChanged: (val) {
                  controller.discountPercentage.value = val;
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '5% Min',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: const Color(0xFF667085),
                    ),
                  ),
                  Text(
                    '75% Max',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: const Color(0xFF667085),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Date field with icon
// ─────────────────────────────────────────────────────────────────────────────
class _DateField extends StatelessWidget {
  const _DateField({
    required this.controller,
    required this.onTap,
  });

  final TextEditingController controller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AbsorbPointer(
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: Colors.transparent),
          ),
          child: TextField(
            controller: controller,
            style: TextStyle(
              fontSize: 13.sp,
              color: const Color(0xFF1A1A1A),
            ),
            decoration: InputDecoration(
              hintText: 'dd/mm/yyyy',
              hintStyle: TextStyle(
                fontSize: 13.sp,
                color: const Color(0xFFBDBDBD),
              ),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              suffixIcon: Icon(
                Icons.calendar_today_outlined,
                size: 16.sp,
                color: const Color(0xFF9E9E9E),
              ),
              border: InputBorder.none,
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
                      'Delete Coupon Permanently',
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