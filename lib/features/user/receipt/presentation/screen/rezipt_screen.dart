import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../../../component/image/common_image.dart';
import '../../../../../component/shimmer/common_shimmer.dart';
import '../../../../../component/text/common_text.dart';
import '../../../../../utils/constants/app_colors.dart';
import '../../../../../utils/constants/app_icons.dart';
import '../../../../notifications/presentation/screen/notifications_screen.dart';
import '../container/rezipt_controller.dart';
import '../widget/folder_list.dart';

class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F6FB),
      body: GetBuilder<ReceiptController>(
        init: ReceiptController(),
        builder: (ReceiptController controller) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Gradient header ──────────────────────────────────────────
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
                            onTap: (){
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
                        text: 'Receipts',
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),

                      SizedBox(height: 12.h),

                      // ── Search field ─────────────────────────────────────
                      Container(
                        height: 48.h,
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(30.r),
                          border: Border.all(
                            color: Colors.white,
                            width: 1,
                          ),
                        ),
                        child: TextField(
                          onChanged: controller.onSearchChanged,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.white,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search here...',
                            hintStyle: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.white,
                            ),
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30.r),
                              borderSide: BorderSide(
                                color: Colors.white,
                              ),
                            ),

                            contentPadding: EdgeInsets.symmetric(
                                vertical: 13.h),
                          ),
                        ),
                      ),

                      SizedBox(height: 4.h),
                    ],
                  ),
                ),
              ),

              // ── Folder List section ──────────────────────────────────────
              Padding(
                padding:
                EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                child: AppText(
                  text: 'Folder List',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1A2E),
                ),
              ),

              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.only(bottom: 90.h),
                      itemCount: 6,
                      itemBuilder: (_, __) => const FolderListShimmerCard(),
                    );
                  }

                  if (controller.filteredFolders.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: () => controller.fetchFolders(),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(height: 120.h),
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.folder_off_outlined,
                                    size: 48, color: Colors.grey.shade300),
                                SizedBox(height: 8.h),
                                Text(
                                  'No folders found',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: Colors.grey.shade400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () => controller.fetchFolders(),
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(bottom: 90.h),
                      itemCount: controller.filteredFolders.length,
                      itemBuilder: (context, index) {
                        final folder = controller.filteredFolders[index];
                        return FolderListCard(
                          folder: folder,
                          onTap: () => controller.onFolderTap(folder),
                          onDelete: () =>
                              controller.confirmAndDeleteFolder(folder),
                        );
                      },
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}