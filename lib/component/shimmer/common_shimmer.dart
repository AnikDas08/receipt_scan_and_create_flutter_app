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
