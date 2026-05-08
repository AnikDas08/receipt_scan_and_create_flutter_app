import 'package:flutter/material.dart';
import 'package:core_kit/utils/core_screen_utils.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../../../component/image/common_image.dart';
import '../../../../../component/text/common_text.dart';
import '../../../../../utils/constants/app_colors.dart';
import '../../../../../utils/constants/app_icons.dart';
import '../container/rezipt_controller.dart';
import '../widget/folder_list.dart';
import 'foulder_details_screen.dart';

class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F6FB),
      floatingActionButton: _buildFAB(),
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
                            onTap: controller.onNotificationTap,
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
                        height: 58.h,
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
                            color: const Color(0xFF1A1A2E),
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
                            border: InputBorder.none,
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
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF008DFE),
                      ),
                    );
                  }

                  if (controller.filteredFolders.isEmpty) {
                    return Center(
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
                    );
                  }

                  return ListView.builder(
                    padding: EdgeInsets.only(bottom: 90.h),
                    itemCount: controller.filteredFolders.length,
                    itemBuilder: (context, index) {
                      final folder = controller.filteredFolders[index];
                      return FolderListCard(
                        folder: folder,
                        onTap: () => controller.onFolderTap(folder),
                      );
                    },
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFAB() {
    return GetBuilder<ReceiptController>(
      builder: (controller) => FloatingActionButton(
        onPressed: controller.onCameraTap,
        backgroundColor: const Color(0xFF008DFE),
        elevation: 6,
        shape: const CircleBorder(),
        child: const Icon(
          Icons.camera_alt_rounded,
          color: Colors.white,
          size: 26,
        ),
      ),
    );
  }
}