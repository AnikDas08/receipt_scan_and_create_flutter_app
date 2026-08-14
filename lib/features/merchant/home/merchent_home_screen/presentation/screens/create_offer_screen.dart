import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:rizipt_receipt_app/component/appbar/common_app_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/create_offercontroller.dart';

class CreateOfferScreen extends StatefulWidget {
  const CreateOfferScreen({super.key});

  @override
  State<CreateOfferScreen> createState() => _CreateOfferScreenState();
}

class _CreateOfferScreenState extends State<CreateOfferScreen> {
  late final CreateOfferController _c;

  @override
  void initState() {
    super.initState();
    _c = Get.isRegistered<CreateOfferController>()
        ? Get.find<CreateOfferController>()
        : Get.put(CreateOfferController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6F3FA),
      appBar: CommonAppBar(title: "Create Coupon",),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Upload Image ─────────────────────────────────────────────
            _buildLabel('Upload Image'),
            SizedBox(height: 8.h),
            _buildImageUpload(),

            SizedBox(height: 18.h),

            // ── Offer Title ──────────────────────────────────────────────
            _buildLabel('Coupon Title'),
            SizedBox(height: 8.h),
            _buildTextField(
              controller: _c.offerTitleController,
              hintText: 'Enter the offer title',
            ),

            SizedBox(height: 18.h),

            // ── Description ──────────────────────────────────────────────
            _buildLabel('Description'),
            SizedBox(height: 8.h),
            _buildTextField(
              controller: _c.descriptionController,
              hintText: 'Tell customers about the offer',
              maxLines: 4,
            ),

            SizedBox(height: 18.h,),

            _buildLabel('Coupon Code'),
            SizedBox(height: 8.h),
            _buildTextField(
              controller: _c.couponcode,
              hintText: 'Enter the offer title',
            ),

            SizedBox(height: 18.h),

            // ── Discount Percentage slider ────────────────────────────────
            _buildDiscountSlider(),

            SizedBox(height: 18.h),

            _buildLabel('Start Date'),
            SizedBox(height: 8.h),
            _buildDateField(
              controller: _c.startDateController,
              onTap: () => _c.pickStartDate(context),
            ),
            SizedBox(height: 12.h),

            // ── Expiry Date ──────────────────────────────────────────────
            _buildLabel('Expiry Date'),
            SizedBox(height: 8.h),
            _buildDateField(
              controller: _c.expiryDateController,
              onTap: () => _c.pickExpiryDate(context),
            ),

            SizedBox(height: 32.h),

            // ── Publish button ───────────────────────────────────────────
            _buildPublishButton(),

            SizedBox(height: 14.h),

            // ── Disclaimer ───────────────────────────────────────────────
            Center(
              child: Text(
                'Your Coupon will be live immediately after\npublishing',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF98A2B3),
                  letterSpacing: 0.3,
                ),
              ),
            ),

            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }


  // ─────────────────────────────────────────────────────────────────────────
  // Section label
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13.sp,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF344054),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Image upload box
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildImageUpload() {
    return GestureDetector(
      onTap: _c.pickImage,
      child: Obx(() {
        final file = _c.uploadedImage.value;
        return Container(
          width: double.infinity,
          height: 110.h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFE4E7EC), width: 1),
          ),
          child: file != null
              ? ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: Image.file(
              file,
              fit: BoxFit.cover,
              width: double.infinity,
            ),
          )
              : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.image_outlined,
                        size: 32.sp,
                        color: const Color(0xFFD0D5DD),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        'Upload Image',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF667085),
                        ),
                      ),
                    ],
                  ),
                ),
        );
      }),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Generic text field
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: TextStyle(fontSize: 13.sp, color: const Color(0xFF101828)),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(fontSize: 13.sp, color: const Color(0xFFB0B8C1)),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
        EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(color: Color(0xFFE4E7EC), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(color: Color(0xFFE4E7EC), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(color: Color(0xFF0094DA), width: 1.5),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Discount percentage slider
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildDiscountSlider() {
    return Obx(() => Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Color(0xff8AEAFD).withOpacity(0.4),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label + value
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
                      text: '${_c.discountPercentage.value.toInt()}',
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

          // Slider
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
              value: _c.discountPercentage.value,
              min: 5,
              max: 75,
              onChanged: (val) {
                _c.discountPercentage.value = val;
              },
            ),
          ),

          // Min / Max labels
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
    ));
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Date field
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildDateField({
    required TextEditingController controller,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AbsorbPointer(
        child: TextField(
          controller: controller,
          style: TextStyle(fontSize: 13.sp, color: const Color(0xFF101828)),
          decoration: InputDecoration(
            hintText: 'dd/mm/yyyy',
            hintStyle:
            TextStyle(fontSize: 13.sp, color: const Color(0xFFB0B8C1)),
            filled: true,
            fillColor: Colors.white,
            contentPadding:
            EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
            suffixIcon: const Icon(
              Icons.calendar_today_outlined,
              size: 18,
              color: Color(0xFFB0B8C1),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: const BorderSide(color: Color(0xFFE4E7EC), width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: const BorderSide(color: Color(0xFFE4E7EC), width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide:
              const BorderSide(color: Color(0xFF0094DA), width: 1.5),
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Publish offer button
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildPublishButton() {
    return GestureDetector(
      onTap: _c.onPublishOffer,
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
        child: Obx(
          () => _c.isLoading.value
              ? Center(
                  child: Platform.isIOS
                      ? const CupertinoActivityIndicator(color: Colors.white)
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
                  children: const [
                    Text(
                      'Publish Coupon',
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
      ),
    );
  }
}