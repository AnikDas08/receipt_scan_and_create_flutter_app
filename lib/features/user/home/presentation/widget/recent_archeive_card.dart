import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rizipt_receipt_app/component/image/common_image.dart';
import 'package:rizipt_receipt_app/utils/constants/app_colors.dart';
import '../controller/user_home_controller.dart';
import '../../../../../../component/text/common_text.dart';

class RecentArchiveCard extends StatelessWidget {
  final RecentArchive archive;
  final VoidCallback? onTap;

  const RecentArchiveCard({
    super.key,
    required this.archive,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8.r,
              offset: Offset(0, 2.h),
            ),
          ],
        ),
        child: Row(
          children: [
            // Receipt thumbnail
            /*Container(
              width: 56.w,
              height: 68.h,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                color: Colors.black38,
                size: 28,
              ),
            ),*/

            Container(
              width: 56.w,
              height: 68.h,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: CommonImage(
                  imageSrc: "assets/images/temp_image.png",
                fill: BoxFit.fill,
              )
            ),

            SizedBox(width: 12.w),

            // Middle info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + amount
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CommonText(
                        text: archive.title,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.titleColor,
                        textAlign: TextAlign.left,
                      ),
                      CommonText(
                        text: '\$${archive.amount.toStringAsFixed(2)}',
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryColor,
                        textAlign: TextAlign.left,
                      ),
                    ],
                  ),

                  SizedBox(height: 4.h),

                  // Date
                  CommonText(
                    text: archive.date,
                    fontSize: 12,
                    color: Color(0xff6A7282),
                    textAlign: TextAlign.left,
                    fontWeight: FontWeight.w400,
                  ),

                  SizedBox(height: 8.h),

                  // Tag + qty + items + arrow
                  Row(
                    children: [
                      // Tag chip
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 8.w, vertical: 3.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFB300),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: CommonText(
                          text: archive.tag,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),

                      SizedBox(width: 6.w),

                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 8.w, vertical: 3.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F6F7),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: CommonText(
                          text: 'Total Qty: ${archive.totalQty}',
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xff6A7282),
                        ),
                      ),

                      SizedBox(width: 6.w),

                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 8.w, vertical: 3.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F6F7),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: CommonText(
                          text: 'Items: ${archive.items}',
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xff6A7282),
                        ),
                      ),

                      const Spacer(),

                      // Arrow
                      const Icon(
                        Icons.arrow_forward,
                        size: 24,
                        color: AppColors.titleColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}