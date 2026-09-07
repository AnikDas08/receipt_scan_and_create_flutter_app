import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/utils/constants/app_colors.dart';
import '../../../../../../component/image/common_image.dart';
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
    void handleTap() {
      if (onTap != null) {
        onTap!();
      } else {
        Get.to(() => const OfferDetailScreen(), arguments: offer);
      }
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: handleTap,
      child: Container(
        width: 170.w,
        margin: EdgeInsets.only(top: 4.h, bottom: 4.h),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8.r,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Small Coupon Image
                const CommonImage(
                  imageSrc: "assets/images/cupon_image.png",
                  height: 22,
                  width: 22,
                ),

                SizedBox(height: 6.h),

                // Title
                AppText(
                  text: offer.title,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.titleColor,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.left,
                ),

                SizedBox(height: 4.h),

                // Description / Subtitle
                AppText(
                  text: offer.description.isNotEmpty
                      ? offer.description
                      : offer.validUntil,
                  fontSize: 11,
                  color: Colors.black45,
                  fontWeight: FontWeight.w400,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.left,
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: 30.w,
                height: 30.h,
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
          ],
        ),
      ),
    );
  }
}