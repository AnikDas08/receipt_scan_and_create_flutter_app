
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../component/image/common_image.dart';
import '../../../../component/text/common_text.dart';
import '../../../../utils/constants/app_colors.dart';

class OnboardingPage extends StatelessWidget {
  final String onboardingDescription;
  final String onboardingImage;
  final String onboardingTextImage;

  const OnboardingPage({
    super.key,
    required this.onboardingDescription,
    required this.onboardingImage,
    required this.onboardingTextImage,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
          ),
          child:
          _buildPortraitLayout()
      ),
    );
  }

  Widget _buildPortraitLayout() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Image at the top
          CommonImage(
            imageSrc: onboardingImage,
            width: double.infinity,
            height: 380.h,
            fill: BoxFit.contain,
          ),
          
          // Spacer
          SizedBox(height: 16.h),
          
          // Text image under the main image
          CommonImage(
            imageSrc: onboardingTextImage,
            width: double.infinity,
            height: 85.h,
            fill: BoxFit.contain,
          ),

          
          SizedBox(height: 16.h),
          
          // Description
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: CommonText(
              text: onboardingDescription,
              fontSize: 14,
              maxLines: 3,
              textAlign: TextAlign.center,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF7D848D),
            ),
          ),
          
          // Fixed bottom spacing instead of Spacer
          SizedBox(height: 40.h),
        ],
      ),
    );
  }
}
