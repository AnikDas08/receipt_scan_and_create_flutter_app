import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../../../config/route/app_routes.dart';
import '../../../../../../../utils/constants/app_colors.dart';
import '../../../../../../component/button/common_button.dart';
import '../../../../../../component/text/common_text.dart';

class SuccessPopup extends StatelessWidget {
  const SuccessPopup({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Success Image
            Container(
              width: 80.w,
              height: 80.w,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E8),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle,
                size: 40.w,
                color: const Color(0xFF4CAF50),
              ),
            ),
            
            SizedBox(height: 24.h),
            
            // Success Message
            const AppText(
              text: "Successfully!",
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
              textAlign: TextAlign.center,
            ),
            
            SizedBox(height: 8.h),
            
            const AppText(
              text: "Your password has been updated successfully.",
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Colors.grey,
              textAlign: TextAlign.center,
              maxLines: 3,
            ),
            
            SizedBox(height: 32.h),
            
            // Back to Profile Button
            AppButton(
              titleText: "Back to Profile",
              isGradient: true,
              gradientColors: AppColors.buttonGradient,
              onTap: () {
                Get.back(); // close dialog
                Get.back(); // return to profile screen
              },
            ),
          ],
        ),
      ),
    );
  }
}
