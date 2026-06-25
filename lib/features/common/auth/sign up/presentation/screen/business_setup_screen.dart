import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/component/button/common_button.dart';
import 'package:rizipt_receipt_app/features/common/auth/sign%20up/presentation/screen/business_setup_data.dart';
import 'package:rizipt_receipt_app/utils/constants/app_colors.dart';

import '../controller/business_setup_controller.dart';

class BusinessSetupStep1Screen extends StatefulWidget {
  const BusinessSetupStep1Screen({super.key});

  @override
  State<BusinessSetupStep1Screen> createState() =>
      _BusinessSetupStep1ScreenState();
}

class _BusinessSetupStep1ScreenState extends State<BusinessSetupStep1Screen> {
  late final BusinessSetupController _c;

  @override
  void initState() {
    super.initState();
    _c = Get.isRegistered<BusinessSetupController>()
        ? Get.find<BusinessSetupController>()
        : Get.put(BusinessSetupController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 40.h),

                    // ── Title ────────────────────────────────────────────
                    const Text(
                      'Business Setup',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF101828),
                      ),
                    ),

                    SizedBox(height: 10.h),

                    // ── Subtitle ─────────────────────────────────────────
                    const Text(
                      'Set up your event details and make it live for\nyour audience',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF667085),
                        height: 1.5,
                      ),
                    ),

                    SizedBox(height: 28.h),

                    // ── White card with fields ────────────────────────────
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Business Name ─────────────────────────────
                          _buildLabel('Business Name'),
                          SizedBox(height: 8.h),
                          _buildTextField(
                            controller: _c.businessNameController,
                            hintText: 'Enter Business Name',
                          ),

                          SizedBox(height: 20.h),

                          // ── Business Type dropdown ─────────────────────
                          _buildLabel('Business Type'),
                          SizedBox(height: 8.h),
                          _buildDropdown(),

                          SizedBox(height: 20.h),

                          // ── Business Description ───────────────────────
                          _buildLabel('Business Description'),
                          SizedBox(height: 8.h),
                          _buildTextField(
                            controller: _c.businessDescriptionController,
                            hintText: 'Enter Business Description',
                            maxLines: 4,
                          ),

                          SizedBox(height: 20.h),

                          // ── Address ────────────────────────────────────
                          _buildLabel('Address'),
                          SizedBox(height: 8.h),
                          _buildAddressField(),
                        ],
                      ),
                    ),

                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AppButton(
                  titleText: "Save & Next",
                isGradient: true,
                gradientColors: AppColors.buttonGradient,
                onTap: ()=>Get.to(()=>BusinessSetupStep2Screen()),
              ),
            ),
            SizedBox(height: 20,)
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Label with red asterisk
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildLabel(String text) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: text,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF101828),
            ),
          ),
          const TextSpan(
            text: ' *',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.red,
            ),
          ),
        ],
      ),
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
        fillColor: const Color(0xFFF9FAFB),
        contentPadding:
        EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide:
          const BorderSide(color: Color(0xFF0094DA), width: 1.5),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Business Type dropdown
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildDropdown() {
    return Obx(() => Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: _c.selectedBusinessType.value.isEmpty
              ? null
              : _c.selectedBusinessType.value,
          hint: Text(
            'Select Business Type',
            style: TextStyle(
                fontSize: 13.sp, color: const Color(0xFFB0B8C1)),
          ),
          icon: const Icon(Icons.keyboard_arrow_down,
              color: Color(0xFF667085)),
          style: TextStyle(
              fontSize: 13.sp, color: const Color(0xFF101828)),
          items: _c.businessTypes
              .map((type) => DropdownMenuItem(
            value: type,
            child: Text(type),
          ))
              .toList(),
          onChanged: (val) {
            if (val != null) _c.selectedBusinessType.value = val;
          },
        ),
      ),
    ));
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Address field with pin icon
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildAddressField() {
    return TextField(
      controller: _c.addressController,
      style: TextStyle(fontSize: 13.sp, color: const Color(0xFF667085)),
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.location_on_outlined,
            color: Color(0xFFB0B8C1), size: 18),
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        contentPadding:
        EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide:
          const BorderSide(color: Color(0xFF0094DA), width: 1.5),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Save & Next button
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildSaveButton({required VoidCallback onTap}) {
    return GestureDetector(
      onTap: ()=>Get.to(()=>BusinessSetupStep2Screen()),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFF008DFE), Color(0xFF00BCFC), Color(0xFF00D2FB)],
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
        child: const Text(
          'Save & Next',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}