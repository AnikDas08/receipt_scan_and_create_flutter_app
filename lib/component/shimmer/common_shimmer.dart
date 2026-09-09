import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CommonShimmer extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const CommonShimmer({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });

  @override
  State<CommonShimmer> createState() => _CommonShimmerState();
}

class _CommonShimmerState extends State<CommonShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _animation = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(_animation.value - 1, 0),
              end: Alignment(_animation.value + 1, 0),
              colors: const [
                Color(0xFFEBEBF4),
                Color(0xFFF4F4F8),
                Color(0xFFEBEBF4),
              ],
            ),
          ),
        );
      },
    );
  }
}

class CuratedOfferShimmerCard extends StatelessWidget {
  const CuratedOfferShimmerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170.w,
      margin: EdgeInsets.only(top: 4.h, bottom: 4.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Shimmer Image at top
              CommonShimmer(
                width: 24.w,
                height: 24.h,
                borderRadius: 4.r,
              ),

              SizedBox(height: 10.h),

              // Text 1
              CommonShimmer(
                width: 120.w,
                height: 14.h,
                borderRadius: 4.r,
              ),

              SizedBox(height: 8.h),

              // Text 2
              CommonShimmer(
                width: 80.w,
                height: 12.h,
                borderRadius: 4.r,
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: CommonShimmer(
              width: 30.w,
              height: 30.h,
              borderRadius: 8.r,
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileHeaderShimmer extends StatelessWidget {
  const ProfileHeaderShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CommonShimmer(
          width: 44.r,
          height: 44.r,
          borderRadius: 22.r,
        ),
        SizedBox(width: 10.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CommonShimmer(
              width: 90.w,
              height: 14.h,
              borderRadius: 4.r,
            ),
            SizedBox(height: 6.h),
            CommonShimmer(
              width: 120.w,
              height: 12.h,
              borderRadius: 4.r,
            ),
          ],
        ),
      ],
    );
  }
}

class MyCouponShimmerCard extends StatelessWidget {
  const MyCouponShimmerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          CommonShimmer(
            width: 60.w,
            height: 60.h,
            borderRadius: 30.r,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonShimmer(
                  width: 120.w,
                  height: 16.h,
                  borderRadius: 4.r,
                ),
                SizedBox(height: 8.h),
                CommonShimmer(
                  width: 80.w,
                  height: 12.h,
                  borderRadius: 4.r,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CommonShimmer(
                width: 70.w,
                height: 10.h,
                borderRadius: 4.r,
              ),
              SizedBox(height: 8.h),
              CommonShimmer(
                width: 80.w,
                height: 10.h,
                borderRadius: 4.r,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class RecentArchiveShimmerCard extends StatelessWidget {
  const RecentArchiveShimmerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Row(
        children: [
          // Image placeholder
          CommonShimmer(
            width: 56.w,
            height: 68.h,
            borderRadius: 8.r,
          ),
          SizedBox(width: 12.w),

          // Middle info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title + Amount row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CommonShimmer(
                      width: 120.w,
                      height: 15.h,
                      borderRadius: 4.r,
                    ),
                    CommonShimmer(
                      width: 60.w,
                      height: 18.h,
                      borderRadius: 4.r,
                    ),
                  ],
                ),
                SizedBox(height: 8.h),

                // Date
                CommonShimmer(
                  width: 80.w,
                  height: 12.h,
                  borderRadius: 4.r,
                ),
                SizedBox(height: 10.h),

                // Items tag and arrow row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CommonShimmer(
                      width: 55.w,
                      height: 18.h,
                      borderRadius: 4.r,
                    ),
                    CommonShimmer(
                      width: 18.w,
                      height: 18.h,
                      borderRadius: 4.r,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FolderListShimmerCard extends StatelessWidget {
  const FolderListShimmerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 5.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Folder icon placeholder
          CommonShimmer(
            width: 44.w,
            height: 44.h,
            borderRadius: 10.r,
          ),
          SizedBox(width: 14.w),

          // Name + date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonShimmer(
                  width: 130.w,
                  height: 15.h,
                  borderRadius: 4.r,
                ),
                SizedBox(height: 6.h),
                CommonShimmer(
                  width: 85.w,
                  height: 11.h,
                  borderRadius: 4.r,
                ),
              ],
            ),
          ),

          // Menu dots placeholder
          CommonShimmer(
            width: 16.w,
            height: 20.h,
            borderRadius: 4.r,
          ),
        ],
      ),
    );
  }
}

class RecentActivityShimmerCard extends StatelessWidget {
  const RecentActivityShimmerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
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
              CommonShimmer(
                width: 72.w,
                height: 72.h,
                borderRadius: 0,
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 14.h,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CommonShimmer(
                              width: 90.w,
                              height: 14.h,
                              borderRadius: 4.r,
                            ),
                            SizedBox(height: 6.h),
                            CommonShimmer(
                              width: 65.w,
                              height: 11.h,
                              borderRadius: 4.r,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CommonShimmer(
                            width: 60.w,
                            height: 14.h,
                            borderRadius: 4.r,
                          ),
                          SizedBox(height: 6.h),
                          CommonShimmer(
                            width: 50.w,
                            height: 16.h,
                            borderRadius: 10.r,
                          ),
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
    );
  }
}

class MerchantOfferShimmerCard extends StatelessWidget {
  const MerchantOfferShimmerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CommonShimmer(
            width: double.infinity,
            height: 120.h,
            borderRadius: 0,
          ),
          Container(
            color: const Color(0xFFF5F5F5),
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CommonShimmer(
                  width: 80.w,
                  height: 12.h,
                  borderRadius: 4.r,
                ),
                CommonShimmer(
                  width: 100.w,
                  height: 12.h,
                  borderRadius: 4.r,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PerformanceOverviewShimmer extends StatelessWidget {
  const PerformanceOverviewShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _buildCardShimmer()),
        SizedBox(width: 14.w),
        Expanded(child: _buildCardShimmer()),
      ],
    );
  }

  Widget _buildCardShimmer() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.topRight,
            child: CommonShimmer(
              width: 18.w,
              height: 18.h,
              borderRadius: 4.r,
            ),
          ),
          SizedBox(height: 12.h),
          CommonShimmer(
            width: 100.w,
            height: 11.h,
            borderRadius: 4.r,
          ),
          SizedBox(height: 8.h),
          CommonShimmer(
            width: 80.w,
            height: 22.h,
            borderRadius: 4.r,
          ),
        ],
      ),
    );
  }
}



