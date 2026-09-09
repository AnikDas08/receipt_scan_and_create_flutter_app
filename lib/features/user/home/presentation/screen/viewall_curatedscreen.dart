import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../component/appbar/common_app_bar_screen.dart';
import '../../../../../../../component/shimmer/common_shimmer.dart';
import '../../../../../../../utils/constants/app_string.dart';
import '../controller/user_home_controller.dart';
import '../widget/curated_offer_card.dart';
import 'offer_details_screen.dart';

class ViewAllCuratedScreen extends StatefulWidget {
  const ViewAllCuratedScreen({super.key});

  @override
  State<ViewAllCuratedScreen> createState() => _ViewAllCuratedScreenState();
}

class _ViewAllCuratedScreenState extends State<ViewAllCuratedScreen> {
  late final HomeController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : Get.put(HomeController());

    _controller.filterCuratedOffers(
      _controller.searchController.text,
      notify: false,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_controller.curatedOffers.isEmpty && !_controller.isCouponsLoading) {
        _controller.fetchPublicCoupons();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffE6F3FA),
      appBar: CustomAppBar(title: AppString.curatedCoupons),
      body: GetBuilder<HomeController>(
        init: _controller,
        builder: (controller) {
          final items = controller.displayCuratedOffers;

          return Column(
            children: [
              // ── Search Input ───────────────────────────────────────────
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: TextField(
                    controller: controller.searchController,
                    onChanged: (value) {
                      controller.filterCuratedOffers(value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search here...',
                      hintStyle: const TextStyle(
                        color: Color(0xFF99A1AF),
                        fontSize: 14,
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF99A1AF),
                        size: 20,
                      ),
                      suffixIcon: controller.searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.clear,
                                color: Color(0xFF99A1AF),
                                size: 18,
                              ),
                              onPressed: () {
                                controller.searchController.clear();
                                controller.filterCuratedOffers('');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ),

              // ── Offers Grid / Shimmer / Empty State ────────────────────
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => controller.fetchPublicCoupons(),
                  color: const Color(0xFF0094DA),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: controller.isCouponsLoading
                        ? GridView.builder(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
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
                        : items.isEmpty
                            ? ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                children: [
                                  SizedBox(height: 120.h),
                                  Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.search_off_rounded,
                                          size: 56.sp,
                                          color: const Color(0xFFB0B8C1),
                                        ),
                                        SizedBox(height: 12.h),
                                        Text(
                                          controller.curatedOffers.isEmpty
                                              ? 'No Curated Coupons Available'
                                              : 'No coupons found',
                                          style: TextStyle(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF667085),
                                          ),
                                        ),
                                        SizedBox(height: 6.h),
                                        Text(
                                          controller.curatedOffers.isEmpty
                                              ? 'Merchants create special coupons and discounts. When new merchant offers are posted, they will appear here.'
                                              : 'Try searching with a different keyword',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: const Color(0xFF98A2B3),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            : GridView.builder(
                                physics: const AlwaysScrollableScrollPhysics(
                                  parent: BouncingScrollPhysics(),
                                ),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 12.w,
                                  mainAxisSpacing: 12.h,
                                  childAspectRatio: 0.95,
                                ),
                                itemCount: items.length,
                                itemBuilder: (context, index) {
                                  final offer = items[index];
                                  return CuratedOfferCard(
                                    offer: offer,
                                    onTap: () => Get.to(
                                      () => const OfferDetailScreen(),
                                      arguments: offer,
                                    ),
                                  );
                                },
                              ),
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