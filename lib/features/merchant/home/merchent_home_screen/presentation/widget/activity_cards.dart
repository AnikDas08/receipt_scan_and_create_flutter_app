import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/utils/constants/app_colors.dart';

import '../../../../../../component/text/common_text.dart';
import '../../../../receipts/presentation/screen/merchant_receipt_details_screen.dart';
import '../controller/merchant_home_controller.dart';

class RecentActivityCard extends StatelessWidget {
  final RecentActivityModel activity;

  const RecentActivityCard({super.key, required this.activity});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: (){
        Get.to(() => ReceiptDetailsScreen(),arguments: activity);
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14.r),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Left green icon section ──────────────────────────────
                Container(
                  width: 72.w,
                  color: _getIconBackgroundColor(activity.status),
                  child: Center(
                    child: Icon(
                      Icons.receipt_long_outlined,
                      color: _getIconColor(activity.status),
                      size: 32,
                    ),
                  ),
                ),

                // ── Right content section ────────────────────────────────
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: 14.w, vertical: 14.h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // ID + date
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppText(
                                text: 'ID: ${activity.id}',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.titleColor,
                              ),
                              SizedBox(height: 4.h),
                              AppText(
                                text: activity.date,
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF98A2B3),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(width: 8.w),

                        // Amount + badge
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AppText(
                              text: '\$${activity.amount.toStringAsFixed(2)}',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.titleColor,
                            ),
                            SizedBox(height: 5.h),
                            _buildStatusBadge(activity.status),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(ActivityStatus status) {
    Color bgColor;
    Color textColor;
    String label;

    switch (status) {
      case ActivityStatus.sent:
        bgColor = const Color(0xFF34A853);
        textColor = Colors.white;
        label = 'SENT';
        break;
      case ActivityStatus.draft:
        bgColor = const Color(0xFFE4E7EC);
        textColor = const Color(0xFF667085);
        label = 'DRAFT';
        break;
      case ActivityStatus.pending:
        bgColor = const Color(0xFFFFF3CD);
        textColor = const Color(0xFF856404);
        label = 'PENDING';
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: AppText(
        text: label,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
    );
  }

  Color _getIconBackgroundColor(ActivityStatus status) {
    switch (status) {
      case ActivityStatus.sent:
        return const Color(0xFFE8F5E9);
      case ActivityStatus.draft:
        return const Color(0xFFF3F4F6);
      case ActivityStatus.pending:
        return const Color(0xFFFFF8E1);
    }
  }

  Color _getIconColor(ActivityStatus status) {
    switch (status) {
      case ActivityStatus.sent:
        return const Color(0xFF2E7D32);
      case ActivityStatus.draft:
        return const Color(0xFF6B7280);
      case ActivityStatus.pending:
        return const Color(0xFFBF8B00);
    }
  }
}