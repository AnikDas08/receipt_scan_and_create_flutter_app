import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/component/button/common_button.dart';
import 'package:rizipt_receipt_app/component/image/common_image.dart';
import 'package:rizipt_receipt_app/component/text/common_text.dart';
import 'package:rizipt_receipt_app/config/route/app_routes.dart';
import 'package:rizipt_receipt_app/utils/constants/app_colors.dart';

class BusinessCompleteScreen extends StatelessWidget {
  const BusinessCompleteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CommonImage(
                imageSrc: "assets/images/success_image.png",
              height: 85,
              width: 76,
            ),
            SizedBox(height: 20,),
            AppText(
                text: "Great Job!",
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.titleColor,
            ),
            AppText(
              text: "Your setup is completed. Start your WORK",
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.secondaryText,
            ),

            SizedBox(height: 40.h),
            AppButton(
                titleText: "Go to Home",
              isGradient: true,
              gradientColors: AppColors.buttonGradient,
              onTap: (){
                  Get.toNamed(AppRoutes.homeNav);
              },
            )
          ],
        ),
      ),
    );
  }
}
