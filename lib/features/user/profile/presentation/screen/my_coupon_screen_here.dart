import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/component/appbar/common_app_bar_screen.dart';
import 'package:rizipt_receipt_app/component/image/common_image.dart';
import 'package:rizipt_receipt_app/component/shimmer/common_shimmer.dart';
import 'package:rizipt_receipt_app/features/user/profile/presentation/controller/my_coupon_controller.dart';

class MyCouponScreen extends StatelessWidget {
  const MyCouponScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MyCouponController());
    return Scaffold(
      backgroundColor: const Color(0xFFE6F3FA),
      appBar: CustomAppBar(title: "My Coupons"),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          children: [
            SizedBox(height: 20.h),
            Container(
              height: 48.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30.r),
                border: Border.all(
                  color: Colors.white,
                  width: 1,
                ),
              ),
              child: TextField(
                controller: controller.searchController,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: const Color(0xFF1A1A2E),
                ),
                decoration: InputDecoration(
                  hintText: 'Search here...',
                  hintStyle: TextStyle(
                    fontSize: 14.sp,
                    color: const Color(0xFF99A1AF),
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Color(0xFF99A1AF),
                    size: 20,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.r),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(vertical: 13.h),
                ),
              ),
            ),
            SizedBox(height: 20.h),
            Expanded(
              child: Obx(
                () {
                  if (controller.isLoading.value) {
                    return ListView.builder(
                      itemCount: 6,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.only(bottom: 20.h),
                      itemBuilder: (_, __) => const MyCouponShimmerCard(),
                    );
                  }

                  if (controller.filteredRedeems.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.confirmation_number_outlined,
                            size: 60.sp,
                            color: Colors.grey.shade400,
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            "No coupons found",
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    controller: controller.scrollController,
                    itemCount: controller.filteredRedeems.length +
                        (controller.isMoreLoading.value ? 1 : 0),
                    padding: EdgeInsets.only(bottom: 20.h),
                    itemBuilder: (context, index) {
                      if (index == controller.filteredRedeems.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12.0),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF0094DA),
                            ),
                          ),
                        );
                      }

                      final item = controller.filteredRedeems[index];
                      final Map<String, dynamic> coupon =
                          item['coupon'] is Map ? item['coupon'] : {};
                      final String title =
                          coupon['title']?.toString() ?? 'Coupon';
                      final String code = coupon['code']?.toString() ?? '';
                      final String image = coupon['image']?.toString() ?? '';
                      final String usedDate =
                          controller.formatDate(item['createdAt']?.toString());
                      final String expiryDate = controller
                          .formatDate(coupon['expiresAt']?.toString());

                      return Container(
                        margin: EdgeInsets.only(bottom: 12.h),
                        padding: EdgeInsets.all(12.r),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          children: [
                            Container(
                              height: 60.h,
                              width: 60.w,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                              ),
                              child: ClipOval(
                                child: CommonImage(
                                  imageSrc: image,
                                  defaultImage: 'assets/images/profile.png',
                                  fill: BoxFit.cover,
                                  width: 60.w,
                                  height: 60.h,
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    "Code: $code",
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  "Used: $usedDate",
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    color: Colors.green,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  "Expiry Date: $expiryDate",
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    color: Colors.red,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
