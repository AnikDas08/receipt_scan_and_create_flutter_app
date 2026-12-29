import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/features/merchant/home/merchent_home_screen/presentation/screens/merchant_home_screen.dart';
import 'package:rizipt_receipt_app/features/merchant/offer/presentation/screens/offer_screen.dart';
import 'package:rizipt_receipt_app/features/merchant/profile/presentation/screen/merchant_profile_screen.dart';
import 'package:rizipt_receipt_app/features/merchant/receipts/presentation/screen/merchantt_receipt_screen.dart';
import 'package:rizipt_receipt_app/features/user/profile/presentation/screen/user_profile_screen.dart';
import 'package:rizipt_receipt_app/features/user/receipt/presentation/screen/rezipt_screen.dart';
import 'package:rizipt_receipt_app/services/storage/storage_services.dart';
import '../../../utils/constants/app_colors.dart';
import 'home_nav_controller.dart';
import '../../user/home/presentation/screen/user_home_screen.dart';
import '../../user/camera/presentation/screens/camera_screen.dart';

class HomeNavScreen extends StatelessWidget {
  final int? initialIndex;

  /// Icon + label colour for tabs that are not selected (both roles).
  /// Dark charcoal, near black, instead of light grey.
  static const Color _unselectedColor = AppColors.textColor; // 0xff333333

  HomeNavScreen({super.key, this.initialIndex});

  // ── Personal tabs ──────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _personalNavItems = [
    {"icon": Icons.home, "label": "Home"},
    {"icon": Icons.camera_alt, "label": "Scan"},
    {"icon": Icons.folder, "label": "Receipts"},
    {"icon": Icons.person, "label": "Profile"},
  ];

  // ── Merchant tabs ──────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _merchantNavItems = [
    {"icon": Icons.home, "label": "Home"},
    {"icon": Icons.receipt_long_outlined, "label": "Receipts"},
    {"icon": Icons.local_offer_outlined, "label": "Coupons"},
    {"icon": Icons.person_outline, "label": "Profile"},
  ];

  bool get _isMerchant =>
      LocalStorage.role.toUpperCase() == 'MERCHANT';

  List<Map<String, dynamic>> get _navItems =>
      _isMerchant ? _merchantNavItems : _personalNavItems;

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeNavController());
    if (initialIndex != null) {
      controller.selectedIndex.value = initialIndex!;
    }

    return Obx(
          () => PopScope(
        canPop: controller.selectedIndex.value == 0,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          if (controller.selectedIndex.value != 0) {
            controller.changeIndex(0);
          }
        },
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: Colors.white,
          body: _getBody(controller.selectedIndex.value),
          bottomNavigationBar: _buildBottomNav(controller),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Bottom nav bar
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildBottomNav(HomeNavController controller) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, -2)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 2.h),
            child: SizedBox(
              height: 64,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(
                  _navItems.length,
                      (index) => _buildNavItem(
                    icon: _navItems[index]["icon"] as IconData,
                    label: _navItems[index]["label"] as String,
                    index: index,
                    currentIndex: controller.selectedIndex.value,
                    onTap: () => controller.changeIndex(index),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    required int currentIndex,
    required VoidCallback onTap,
  }) {
    final bool isSelected = index == currentIndex;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: isSelected ? 26 : 24,
            color: isSelected ? AppColors.primaryColor : _unselectedColor,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
              color: isSelected ? AppColors.primaryColor : _unselectedColor,
            ),
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: isSelected ? 12 : 0,
            height: isSelected ? 6 : 0,
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Body — switches screens based on role + index
  // ─────────────────────────────────────────────────────────────────────────
  Widget _getBody(int index) {
    if (_isMerchant) {
      return _getMerchantBody(index);
    }
    return _getPersonalBody(index);
  }

  Widget _getPersonalBody(int index) {
    switch (index) {
      case 0:
        return const HomeScreen();
      case 1:
        return const CameraScreen();
      case 2:
        return const ReceiptScreen();
      case 3:
        return const UserProfileScreen();
      default:
        return const HomeScreen();
    }
  }

  Widget _getMerchantBody(int index) {
    switch (index) {
      case 0:
        return const MerchantHomeScreen();
      case 1:
        return const MerchantReceiptScreen();
      case 2:
        return OfferScreen();
      case 3:
        return const MerchantProfileScreen();
      default:
        return const Scaffold(
          body: Center(child: Text('Dashboard', style: TextStyle(fontSize: 24))),
        );
    }
  }
}