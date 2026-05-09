import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../../config/route/app_routes.dart';
import '../../../../../../utils/constants/app_colors.dart';
import '../../../../../../utils/constants/app_string.dart';

class AlreadyAccountRichText extends StatelessWidget {
  const AlreadyAccountRichText({super.key});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          /// Already Have Account
          TextSpan(
            text: AppString.alreadyHaveAccount,
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.titleColor,
              fontSize: 16,
              fontWeight: .w400,
            ),
          ),

          /// Sign In Button Here
          TextSpan(
            text: AppString.signIn,
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                Get.offNamed(AppRoutes.signIn);
              },
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.titleColor,
              fontSize: 16,
              fontWeight: .w700,
            ),
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
