// lib/features/merchant/offer/presentation/widget/offer_card.dart

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/features/merchant/offer/presentation/screens/edit_offer_screen.dart';

import 'package:rizipt_receipt_app/component/image/common_image.dart';
import 'package:rizipt_receipt_app/utils/constants/app_icons.dart';

import '../controller/offer_controller.dart';
import '../data/offer_model.dart';

class OfferCard extends StatelessWidget {
  const OfferCard({super.key, required this.offer});

  final OfferModel offer;

  // ── colours ──────────────────────────────────────────────────────────────
  static const Color _activeColor = Color(0xFF00C853);   // green badge
  static const Color _expiredColor = Color(0xFF9E9E9E);  // grey badge
  static const Color _footerBg = Color(0xFFF5F5F5);
  static const Color _dividerColor = Color(0xFFE0E0E0);
  static const Color _iconColor = Color(0xFF9E9E9E);
  static const Color _footerText = Color(0xFF757575);

  // ── helpers ───────────────────────────────────────────────────────────────
  bool get _isActive => offer.status == OfferStatus.active;

  Color get _badgeColor => _isActive ? _activeColor : _expiredColor;

  String get _badgeLabel => _isActive ? 'ACTIVE' : 'EXPIRED';

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final result = await Get.to(() => EditOfferScreen(couponId: offer.id));
        if (result == true || result == 'deleted') {
          if (Get.isRegistered<OfferController>()) {
            Get.find<OfferController>().refreshOffers();
          }
        }
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 16,
              spreadRadius: 0,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 4,
              spreadRadius: 0,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── image section with overlay ──────────────────────────────────
            _ImageSection(offer: offer, badgeColor: _badgeColor, badgeLabel: _badgeLabel),

            // ── footer ──────────────────────────────────────────────────────
            _Footer(offer: offer),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Image section
// ─────────────────────────────────────────────────────────────────────────────
class _ImageSection extends StatelessWidget {
  const _ImageSection({
    required this.offer,
    required this.badgeColor,
    required this.badgeLabel,
  });

  final OfferModel offer;
  final Color badgeColor;
  final String badgeLabel;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // background image — CommonImage with fallback asset
        SizedBox(
          height: 120.h,
          width: double.infinity,
          child: CommonImage(
            imageSrc: offer.imagePath.isNotEmpty
                ? offer.imagePath
                : 'assets/images/temp_offer_image.png',
            defaultImage: 'assets/images/temp_offer_image.png',
            fill: BoxFit.cover,
          ),
        ),

        // black shadow overlay on top of the image
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.30),
                  Colors.black.withOpacity(0.75),
                ],
              ),
            ),
          ),
        ),

        // status badge — top-right
        Positioned(
          top: 10.h,
          right: 10.w,
          child: _StatusBadge(color: badgeColor, label: badgeLabel),
        ),

        // title + description — bottom-left
        Positioned(
          left: 12.w,
          right: 12.w,
          bottom: 10.h,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                offer.title,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 4.h),
              Text(
                offer.description,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white.withOpacity(0.90),
                  height: 1.4,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Placeholder background when asset / network image fails
// ─────────────────────────────────────────────────────────────────────────────
class _PlaceholderBg extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF2C2C2C),
      child: Center(
        child: Icon(Icons.image_outlined,
            color: Colors.white38, size: 40.sp),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Status badge  (● ACTIVE / ● EXPIRED)
// ─────────────────────────────────────────────────────────────────────────────
class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6.w,
            height: 6.h,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 4.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Footer row  (Ends in X days  |  1.2k Redeemed)
// ─────────────────────────────────────────────────────────────────────────────
class _Footer extends StatelessWidget {
  const _Footer({required this.offer});

  final OfferModel offer;

  static const Color _footerBg = Color(0xFFF5F5F5);
  static const Color _dividerColor = Color(0xFFE0E0E0);
  static const Color _iconColor = Color(0xFF9E9E9E);
  static const Color _textColor = Color(0xFF757575);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _footerBg,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      child: Row(
        children: [
          // calendar icon + ends in
          Icon(Icons.calendar_today_outlined,
              size: 14.sp, color: _iconColor),
          SizedBox(width: 5.w),
          Text(
            offer.endsIn,
            style: TextStyle(
              fontSize: 12.sp,
              color: _textColor,
              fontWeight: FontWeight.w400,
            ),
          ),

          // divider
          Container(
            margin: EdgeInsets.symmetric(horizontal: 10.w),
            width: 1,
            height: 14.h,
            color: _dividerColor,
          ),

          // ticket icon + redeem count
          Icon(Icons.confirmation_number_outlined,
              size: 14.sp, color: _iconColor),
          SizedBox(width: 5.w),
          Text(
            offer.redeemCount,
            style: TextStyle(
              fontSize: 12.sp,
              color: _textColor,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}