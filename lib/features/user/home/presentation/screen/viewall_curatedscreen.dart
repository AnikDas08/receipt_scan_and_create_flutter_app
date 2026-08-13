import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../component/appbar/common_app_bar_screen.dart';
import '../../../../../utils/constants/app_colors.dart';
import '../controller/user_home_controller.dart';
import '../widget/curated_offer_card.dart';
import '../../../../../../../component/shimmer/common_shimmer.dart';
import '../../../../../../../utils/constants/app_string.dart';
import '../../../../../../../component/text/common_text.dart';

class ViewAllCuratedScreen extends StatelessWidget {
  const ViewAllCuratedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffE6F3FA),
      appBar: CustomAppBar(title: AppString.curatedCoupons),
      body: GetBuilder<HomeController>(
        init: Get.isRegistered<HomeController>()
            ? Get.find<HomeController>()
            : Get.put(HomeController()),
        builder: (controller) {
          return Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: TextField(
                    controller: controller.searchController,
                    onChanged: (value) {
                      // TODO: Implement search functionality
                    },
                    decoration: InputDecoration(
                      hintText: 'Search here...',
                      hintStyle: TextStyle(
                        color: Color(0xFF99A1AF),
                        fontSize: 14,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: Color(0xFF99A1AF),
                        size: 20,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: controller.isCouponsLoading
                      ? GridView.builder(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12.w,
                            mainAxisSpacing: 12.h,
                            childAspectRatio: 0.95,
                          ),
                          itemCount: 6,
                          itemBuilder: (context, index) {
                            return const CuratedOfferShimmerCard();
                          },
                        )
                      : GridView.builder(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12.w,
                            mainAxisSpacing: 12.h,
                            childAspectRatio: 0.95,
                          ),
                          itemCount: controller.curatedOffers.length,
                          itemBuilder: (context, index) {
                            return CuratedOfferCard(
                              offer: controller.curatedOffers[index],
                              onTap: () {},
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}