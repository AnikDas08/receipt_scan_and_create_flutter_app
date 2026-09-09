import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/component/image/common_image.dart';
import 'package:rizipt_receipt_app/features/user/camera/presentation/controller/camera_controller.dart';
import 'package:rizipt_receipt_app/utils/constants/app_colors.dart';
import 'package:rizipt_receipt_app/utils/constants/app_icons.dart';
import '../../../../../component/shimmer/common_shimmer.dart';
import '../../../../../component/text/common_text.dart';
import '../../../../notifications/presentation/screen/notifications_screen.dart';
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
            physics: ClampingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ── Blue gradient header ──────────────────────────────────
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
                              'assets/images/rizipt_image_white_icon.png',
                              height: 42,
                              width: 68,
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () {
                                Get.to(()=>NotificationScreen());
                              },
                              child: Container(
                                width: 42.w,
                                height: 42.h,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(4.w),
                                  child: SvgPicture.asset(
                                    AppIcons.notificationIcon,
                                    width: 28,
                                    height: 28,
                                    color: const Color(0xff0094DA),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 20.h),

                        AppText(
                          text: 'Upload Receipt',
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                        ),

                        SizedBox(height: 4.h),

                        AppText(
                          text:
                          'Choose a method to curate your digital expenses.',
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

                // ── Camera Capture Card ───────────────────────────────────
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      color: const Color(0xff00D2FB).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: Colors.white, width: 1),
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

                        // Camera icon
                        Container(
                          width: 52.w,
                          height: 52.h,
                          decoration: BoxDecoration(
                            color: const Color(0xff00D2FB),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1),
                          ),
                          child: const Icon(
                            Icons.camera_alt_outlined,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),

                        SizedBox(height: 12.h),

                        AppText(
                          text: 'Camera Capture',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),

                        SizedBox(height: 6.h),

                        AppText(
                          text:
                          'Snap a high-definition photo of your physical receipt. Our AI will automatically extract merchant data and totals.',
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF6A7282),
                          maxLines: 3,
                          textAlign: TextAlign.center,
                        ),

                        SizedBox(height: 16.h),

                        // Open Camera button — shows loading spinner while scanning
                        GestureDetector(
                          onTap: controller.isScanning
                              ? null
                              : controller.openCamera,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 24.w, vertical: 12.h),
                            decoration: BoxDecoration(
                              color: controller.isScanning
                                  ? AppColors.primaryColor.withOpacity(0.6)
                                  : AppColors.primaryColor,
                              borderRadius: BorderRadius.circular(30.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (controller.isScanning) ...[
                                  SizedBox(
                                    width: 16.w,
                                    height: 16.h,
                                    child: const CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  AppText(
                                    text: 'Scanning...',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ] else ...[
                                  AppText(
                                    text: 'Open Camera',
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
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Upload from Gallery Card ──────────────────────────────
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: Colors.white, width: 1),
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

                        // Gallery icon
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

                        AppText(
                          text: 'Upload from Gallery',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),

                        SizedBox(height: 6.h),

                        AppText(
                          text:
                          'Select a file from your device. We support JPEG, PNG, and PDF formats for seamless digital archiving.',
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF6A7282),
                          maxLines: 3,
                          textAlign: TextAlign.center,
                        ),

                        SizedBox(height: 16.h),

                        // Choose File button
                        GestureDetector(
                          onTap: controller.openGallery,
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
                                AppText(
                                  text: 'Choose File',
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

                // ── Recent Captures header ────────────────────────────────
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: AppText(
                    text: 'Recent Captures',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),

                SizedBox(height: 12.h),

                // ── Recent archives list ──────────────────────────────────
                GetBuilder<HomeController>(
                  init: HomeController(),
                  builder: (homeController) {
                    if (homeController.isArchivesLoading) {
                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Column(
                          children: List.generate(
                            3,
                            (_) => const RecentArchiveShimmerCard(),
                          ),
                        ),
                      );
                    }
                    if (homeController.recentArchives.isEmpty) {
                      return Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 24.h),
                        child: Center(
                          child: Column(
                            children: [
                              const Icon(
                                Icons.receipt_long_outlined,
                                size: 40,
                                color: Colors.black26,
                              ),
                              SizedBox(height: 10.h),
                              AppText(
                                text: 'No recent captures yet.',
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: Colors.black38,
                              ),
                            ],
                          ),
                        ),
                      );
                    }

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