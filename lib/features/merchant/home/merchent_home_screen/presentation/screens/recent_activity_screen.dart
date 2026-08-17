import 'package:rizipt_receipt_app/component/appbar/common_app_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/features/merchant/home/merchent_home_screen/presentation/widget/activity_cards.dart';

import '../controller/recent_activity_controller.dart';

class RecentActivityScreen extends StatefulWidget {
  const RecentActivityScreen({super.key});

  @override
  State<RecentActivityScreen> createState() => _RecentActivityScreenState();
}

class _RecentActivityScreenState extends State<RecentActivityScreen> {
  late final RecentActivityController _c;

  @override
  void initState() {
    super.initState();
    _c = Get.isRegistered<RecentActivityController>()
        ? Get.find<RecentActivityController>()
        : Get.put(RecentActivityController());
    _c.fetchRecentActivities(isRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6F3FA),
      appBar: CommonAppBar(title: "Recent Activity",),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
              child: Column(
                children: [
                  // ── Tab bar ──────────────────────────────────────────────
                  _buildTabBar(),
                  SizedBox(height: 14.h),

                  // ── Search ───────────────────────────────────────────────
                  _buildSearchField(),
                  SizedBox(height: 18.h),

                  // ── Results header ───────────────────────────────────────
                  _buildResultsHeader(),
                  SizedBox(height: 10.h),
                ],
              ),
            ),

            // ── List ─────────────────────────────────────────────────────
            Expanded(
              child: Obx(() {
                if (_c.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF0094DA)),
                  );
                }
                final items = _c.filteredItems;
                if (items.isEmpty) {
                  return Center(
                    child: Text(
                      'No results found',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: const Color(0xFF98A2B3),
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  controller: _c.scrollController,
                  physics: const BouncingScrollPhysics(),
                  padding:
                      EdgeInsets.only(left: 16.w, right: 16.w, bottom: 20.h),
                  itemCount: items.length + (_c.isLoadingMore.value ? 1 : 0),
                  itemBuilder: (_, index) {
                    if (index < items.length) {
                      return RecentActivityCard(activity: items[index]);
                    } else {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        child: const Center(
                          child: CircularProgressIndicator(
                              color: Color(0xFF0094DA)),
                        ),
                      );
                    }
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // AppBar
  // ─────────────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFF2F6FB),
      elevation: 0,
      centerTitle: true,
      leading: GestureDetector(
        onTap: () => Get.back(),
        child: Container(
          margin: EdgeInsets.only(left: 16.w),
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE4E7EC), width: 1),
          ),
          child: const Icon(Icons.chevron_left,
              color: Color(0xFF344054), size: 22),
        ),
      ),
      leadingWidth: 60.w,
      title: const Text(
        'Recent Activity',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Color(0xFF101828),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Tab bar — All Receipts | Sent | Draft
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildTabBar() {
    return Obx(() => Row(
      children: [
        _buildTab('All Receipts', ActivityTab.all),
        SizedBox(width: 10.w),
        _buildTab('Sent', ActivityTab.sent),
        SizedBox(width: 10.w),
        _buildTab('Draft', ActivityTab.draft),
      ],
    ));
  }

  Widget _buildTab(String label, ActivityTab tab) {
    final bool isSelected = _c.selectedTab.value == tab;
    return GestureDetector(
      onTap: () => _c.selectTab(tab),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0094DA) : Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF0094DA)
                : const Color(0xFFE4E7EC),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected ? Colors.white : const Color(0xFF667085),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Search field
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30.r),
      ),
      child: Obx(
        () => TextField(
          controller: _c.searchController,
          onChanged: _c.onSearchChanged,
          style: TextStyle(fontSize: 14.sp, color: const Color(0xFF101828)),
          decoration: InputDecoration(
            hintText: 'Search here...',
            hintStyle:
                TextStyle(fontSize: 12.sp, color: const Color(0xFFB0B8C1)),
            prefixIcon:
                const Icon(Icons.search, color: Color(0xFFB0B8C1), size: 20),
            suffixIcon: _c.searchQuery.value.isNotEmpty
                ? GestureDetector(
                    onTap: _c.clearSearch,
                    child: const Icon(Icons.close,
                        color: Color(0xFF667085), size: 18),
                  )
                : null,
            filled: false,
            fillColor: Colors.transparent,
            contentPadding:
                EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Results count header
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildResultsHeader() {
    return Obx(() => Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Recent Receipts',
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF101828),
          ),
        ),
        Text(
          '${_c.filteredItems.length} Results',
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF667085),
          ),
        ),
      ],
    ));
  }
}