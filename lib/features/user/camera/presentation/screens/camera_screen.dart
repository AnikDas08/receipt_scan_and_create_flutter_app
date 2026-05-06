import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/component/image/common_image.dart';
import 'package:rizipt_receipt_app/features/user/camera/presentation/controller/camera_controller.dart';
import 'package:rizipt_receipt_app/utils/constants/app_colors.dart';
import '../../../../../component/text/common_text.dart';
import '../../../home/presentation/controller/user_home_controller.dart';
import '../../../home/presentation/widget/recent_archeive_card.dart';


class CameraScreen extends StatelessWidget {
  const CameraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F4FB),
      body: GetBuilder<CameraControllerHere>(
        init: CameraControllerHere(),
        builder: (controller) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ✅ Blue gradient container — ONLY logo, notification,
                //    title, subtitle. Nothing else.
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.topRight,
                      colors: [
                        Color(0xFF008DFE),
                        Color(0xFF00BCFC),
                        Color(0xFF00D2FB),
                        Color(0xFF00D2FB),
                      ],
                    ),
                  ),
                  padding: EdgeInsets.only(
                      left: 16.w, right: 16.w, bottom: 24.h),
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        SizedBox(height: 12.h),

                        // Logo + notification row
                        Row(
                          children: [
                            SizedBox(width: 10.w),
                            CommonImage(
                              imageSrc:
                              "assets/images/rizipt_image_white_icon.png",
                              height: 42,
                              width: 68,
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () {},
                              child: Container(
                                width: 42.w,
                                height: 42.h,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: const Icon(
                                  Icons.notifications_outlined,
                                  color: Color(0xff0094DA),
                                  size: 24,
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 20.h),

                        // Title
                        CommonText(
                          text: "Upload Receipt",
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                        ),

                        SizedBox(height: 4.h),

                        // Subtitle
                        CommonText(
                          text:
                          "Choose a method to curate your digital expenses.",
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: AppColors.white,
                          maxLines: 3,
                          textAlign: TextAlign.start,
                        ),
                      ],
                    ),
                  ),
                ),

                // ✅ Camera Capture card — OUTSIDE the blue container
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      color: Color(0xff00D2FB).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [

                        // Blue camera icon circle
                        Container(
                          width: 52.w,
                          height: 52.h,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt_outlined,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),

                        SizedBox(height: 12.h),

                        CommonText(
                          text: "Camera Capture",
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),

                        SizedBox(height: 6.h),

                        CommonText(
                          text:
                          "Snap a high-definition photo of your physical receipt. Our AI will automatically extract merchant data and totals.",
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF6A7282),
                          maxLines: 3,
                          textAlign: TextAlign.center,
                        ),

                        SizedBox(height: 16.h),

                        // Open Camera button
                        GestureDetector(
                          onTap: (){

                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 24.w, vertical: 12.h),
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor,
                              borderRadius: BorderRadius.circular(30.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CommonText(
                                  text: "Open Camera",
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 8.w),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ✅ Upload from Gallery card — OUTSIDE the blue container
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [

                        // Gray file icon circle
                        Container(
                          width: 52.w,
                          height: 52.h,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF0F0F0),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.file_copy_outlined,
                            color: Color(0xFF9E9E9E),
                            size: 24,
                          ),
                        ),

                        SizedBox(height: 12.h),

                        CommonText(
                          text: "Upload from Gallery",
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),

                        SizedBox(height: 6.h),

                        CommonText(
                          text:
                          "Select a file from your device. We support JPEG, PNG, and PDF formats for seamless digital archiving.",
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF6A7282),
                          maxLines: 3,
                          textAlign: TextAlign.center,
                        ),

                        SizedBox(height: 16.h),

                        // Choose File button
                        GestureDetector(
                          onTap: (){

                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 24.w, vertical: 12.h),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0F0F0),
                              borderRadius: BorderRadius.circular(30.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CommonText(
                                  text: "Choose File",
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF9E9E9E),
                                ),
                                SizedBox(width: 8.w),
                                const Icon(
                                  Icons.file_copy_outlined,
                                  color: Color(0xFF9E9E9E),
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 24.h),

                // ✅ Recent Captures header
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: CommonText(
                    text: "Recent Captures",
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),

                SizedBox(height: 12.h),

                // ✅ Recent archives list using existing card
                GetBuilder<HomeController>(
                  init: HomeController(),
                  builder: (homeController) {
                    return ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      itemCount: homeController.recentArchives.length,
                      itemBuilder: (context, index) {
                        return RecentArchiveCard(
                          archive: homeController.recentArchives[index],
                          onTap: () => homeController.onArchiveTap(
                              homeController.recentArchives[index]),
                        );
                      },
                    );
                  },
                ),

                SizedBox(height: 30.h),
              ],
            ),
          );
        },
      ),
    );
  }
}