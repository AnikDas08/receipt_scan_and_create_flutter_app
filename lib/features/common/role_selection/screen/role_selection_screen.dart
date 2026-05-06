import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/config/route/app_routes.dart';

import '../../../../component/button/common_button.dart';
import '../../../../component/image/common_image.dart';
import '../../../../component/text/common_text.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_images.dart';
import '../controller/role_selection_controller.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(RoleSelectionController());

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background with translucent blue shapes
          _buildBackground(),
          
          // Main content
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Scrollable content
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [

                          // Rizipt logo
                          CommonImage(
                            imageSrc: AppImages.riziptImage,
                            width: 143.w,
                            height: 80.h,
                          ),

                          SizedBox(height: 100.h),

                          // Welcome title
                          CommonText(
                            text: 'Welcome to Rizipt',
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: AppColors.titleColor,
                            textAlign: TextAlign.center,
                          ),

                          SizedBox(height: 16.h),

                          // Subtitle
                          CommonText(
                            text: 'Choose your account type to get started\nwith seamless management.',
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textColor,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                          ),

                          SizedBox(height: 48.h),

                          // Account selection cards
                          _buildAccountCards(controller),
                        ],
                      ),
                    ),
                  ),
                  ),
                  
                  // Continue button at bottom
                  SizedBox(height: 20.h),
                  _buildContinueButton(controller),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Stack(
      children: [
        // Top left translucent blue shape
        Positioned(
          top: -100,
          left: -100,
          child: Container(
            width: 200.w,
            height: 200.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF3B82F6).withOpacity(0.1),
            ),
          ),
        ),
        
        // Top right translucent blue shape
        Positioned(
          top: -50,
          right: -80,
          child: Container(
            width: 180.w,
            height: 180.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF3B82F6).withOpacity(0.08),
            ),
          ),
        ),
        
        // Additional decorative elements
        Positioned(
          top: 150,
          left: -60,
          child: Container(
            width: 120.w,
            height: 120.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF3B82F6).withOpacity(0.05),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAccountCards(RoleSelectionController controller) {
    return Column(
      children: [
        // Personal Account Card (Dynamic)
        _buildAccountCard(
          controller,
          'Personal Account',
          'Scan & track expenses',
          Icons.person_outline,
        ),
        
        SizedBox(height: 20.h),
        
        // Merchant Account Card (Dynamic)
        _buildAccountCard(
          controller,
          'Merchant Account',
          'Issue digital receipts',
          Icons.store_outlined,
        ),
      ],
    );
  }

  Widget _buildAccountCard(
    RoleSelectionController controller,
    String title,
    String subtitle,
    IconData icon,
  ) {
    return Obx(
      () {
        final isSelected = controller.selectedRole.value == title;
        
        return GestureDetector(
          onTap: () => controller.selectRole(title),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF3B82F6) : Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              border: isSelected ? null : Border.all(
                color: const Color(0xFFE5E7EB),
                width: 1.w,
              ),
              boxShadow: isSelected ? [
                BoxShadow(
                  color: const Color(0xFF3B82F6).withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ] : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                // Icon
                Container(
                  width: 48.w,
                  height: 48.h,
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? Colors.white.withOpacity(0.2)
                        : const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    icon,
                    color: isSelected ? Colors.white : const Color(0xFF1F2937),
                    size: 24.w,
                  ),
                ),
                
                SizedBox(width: 16.w),
                
                // Text content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CommonText(
                        text: title,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? Colors.white : AppColors.titleColor,
                      ),
                      SizedBox(height: 4.h),
                      CommonText(
                        text: subtitle,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isSelected 
                            ? Colors.white
                            : const Color(0xFF6A7282),
                      ),
                    ],
                  ),
                ),
                
                // Arrow icon
                Icon(
                  Icons.arrow_forward_ios,
                  color: isSelected ? Colors.white : const Color(0xFF1F2937),
                  size: 20.w,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildContinueButton(RoleSelectionController controller) {
    return Obx(
      () => CommonButton(
        titleText: 'Continue',
        titleColor: Colors.white,
        buttonColor: controller.isRoleSelected
            ? AppColors.primaryColor
            : const Color(0xFFD1D5DB),
        onTap: controller.isRoleSelected ? (){
          Get.toNamed(AppRoutes.signIn);
        } : null,
        borderColor: Colors.transparent,
      ),
    );
  }
}
