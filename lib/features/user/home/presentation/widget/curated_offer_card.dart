import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/utils/constants/app_colors.dart';
import '../controller/user_home_controller.dart';
import '../../../../../../component/text/common_text.dart';
import '../screen/offer_details_screen.dart';

class CuratedOfferCard extends StatelessWidget {
  final CuratedOffer offer;
  final VoidCallback? onTap;

  const CuratedOfferCard({
    super.key,
    required this.offer,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: ()=>Get.to(() => const OfferDetailScreen(), arguments: offer),
      child: Container(
        width: 170.w,
        margin: EdgeInsets.only(top: 4.h),
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8.r,
                offset: Offset(0, -2.h),
              ),
            ],
          ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category chip
            Row(
              children: [
                Container(
                  padding:
                  EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: offer.categoryColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CommonText(
                        text: offer.categoryIcon,
                        fontSize: 12,
                        color: offer.categoryColor,
                        fontWeight: FontWeight.w400,
                      ),
                      SizedBox(width: 4.w),
                      CommonText(
                        text: offer.category,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: offer.categoryColor,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            SizedBox(height: 10.h),

            // Title
            CommonText(
              text: offer.title,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.titleColor,
              maxLines: 2,
              textAlign: TextAlign.left,
            ),

            SizedBox(height: 6.h),

            // Valid until
            CommonText(
              text: offer.validUntil,
              fontSize: 12,
              color: Colors.black45,
              fontWeight: FontWeight.w400,
              textAlign: TextAlign.left,
            ),

            SizedBox(height: 12.h),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: onTap,
                child: Container(
                  width: 32.w,
                  height: 32.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F4FF),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: const Icon(
                    Icons.arrow_outward_rounded,
                    size: 16,
                    color: Color(0xFF2196F3),
                  ),
                ),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }
}