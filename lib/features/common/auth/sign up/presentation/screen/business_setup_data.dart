import 'package:rizipt_receipt_app/component/appbar/common_app_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/features/common/auth/sign%20up/presentation/screen/business_complete_screen.dart';

import '../../../../../../component/button/common_button.dart';
import '../../../../../../utils/constants/app_colors.dart';
import '../controller/business_setup_controller.dart';

class BusinessSetupStep2Screen extends StatefulWidget {
  const BusinessSetupStep2Screen({super.key});

  @override
  State<BusinessSetupStep2Screen> createState() =>
      _BusinessSetupStep2ScreenState();
}

class _BusinessSetupStep2ScreenState extends State<BusinessSetupStep2Screen> {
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
      appBar: CommonAppBar(title: "",),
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
                    SizedBox(height: 16.h),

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
                          // ── Business Logo ──────────────────────────────
                          _buildLabel('Business Logo'),
                          SizedBox(height: 8.h),
                          _buildImageUploadBox(
                            imageFile: _c.businessLogo,
                            onTap: _c.pickBusinessLogo,
                          ),

                          SizedBox(height: 20.h),

                          // ── Trade License ──────────────────────────────
                          _buildLabel('Trade License'),
                          SizedBox(height: 8.h),
                          _buildImageUploadBox(
                            imageFile: _c.tradeLicense,
                            onTap: _c.pickTradeLicense,
                          ),

                          SizedBox(height: 20.h),

                          // ── Support Line ───────────────────────────────
                          _buildLabel('Support Line'),
                          SizedBox(height: 8.h),
                          _buildSupportLineField(),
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
              child: GetBuilder<BusinessSetupController>(
                builder: (controller) {
                  return AppButton(
                    titleText: "Save & Next",
                    isLoading: controller.isLoading,
                    isGradient: true,
                    gradientColors: AppColors.buttonGradient,
                    onTap: controller.submitMerchantProfile,
                  );
                },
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
  // Image upload box — dashed border, image icon, shows image when picked
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildImageUploadBox({
    required Rx<dynamic> imageFile,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Obx(() {
        final file = imageFile.value;
        return Container(
          width: double.infinity,
          height: 100.h,
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: const Color(0xFFD0D5DD),
              width: 1.2,
              // Use solid border to simulate dashed feel
            ),
          ),
          child: file != null
              ? ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: Image.file(
              file,
              fit: BoxFit.cover,
              width: double.infinity,
            ),
          )
              : Center(
            child: Icon(
              Icons.image_outlined,
              size: 32,
              color: const Color(0xFFD0D5DD),
            ),
          ),
        );
      }),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Support line field with phone placeholder
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildSupportLineField() {
    return TextField(
      controller: _c.supportLineController,
      keyboardType: TextInputType.phone,
      style: TextStyle(fontSize: 13.sp, color: const Color(0xFF667085)),
      decoration: InputDecoration(
        hintText: '+1 (555) 942-0129',
        hintStyle:
        TextStyle(fontSize: 13.sp, color: const Color(0xFFB0B8C1)),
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
      onTap: ()=>Get.to(()=>BusinessCompleteScreen()),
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