import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/config/route/app_routes.dart';
import 'package:rizipt_receipt_app/features/merchant/profile/presentation/controller/merchant_profile_controller.dart';
import 'package:rizipt_receipt_app/features/setting/presentation/screen/setting_screen.dart';
import 'package:rizipt_receipt_app/features/user/profile/presentation/screen/about_us_screen.dart';
import 'package:rizipt_receipt_app/services/storage/storage_services.dart';
import 'package:rizipt_receipt_app/utils/constants/app_icons.dart';

import '../../../../../component/image/common_image.dart';
import '../../../../../component/image/full_screen_image_viewer.dart';
import '../../../../notifications/presentation/screen/notifications_screen.dart';

class MerchantProfileScreen extends StatefulWidget {
  const MerchantProfileScreen({super.key});

  @override
  State<MerchantProfileScreen> createState() => _MerchantProfileScreen();
}

class _MerchantProfileScreen extends State<MerchantProfileScreen> {
  late final MerchantProfileController _c;

  @override
  void initState() {
    super.initState();
    _c = Get.isRegistered<MerchantProfileController>()
        ? Get.find<MerchantProfileController>()
        : Get.put(MerchantProfileController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6F3FA),
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          children: [
            // ── Gradient header (Fixed at top) ──────────────────────────
            _buildGradientHeader(),

            // ── Fixed Profile Info & Notification ────────────────────────
            Transform.translate(
              offset: const Offset(0, -40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildAvatar(50),
                  const SizedBox(height: 8),
                  _buildNameEmail(),
                ],
              ),
            ),

            // ── Scrollable Body content ─────────────────────────────────
            Transform.translate(
              offset: const Offset(0, -40),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildNotificationRow(),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: Color(0xFFE4E7EC),
                    ),
                    SizedBox(height: 10.h),
                    _buildUnderlinedRow(
                      icon: Icons.edit,
                      label: 'Business Information',
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: Color(0xFF667085),
                        size: 22,
                      ),
                      onTap: () {
                        Get.toNamed(AppRoutes.businessInformationScreen);
                      },
                      showDivider: true,
                    ),
                    SizedBox(height: 20.h),
                    _buildAccountSection(),
                    SizedBox(height: 24.h),
                    _buildLogoutButton(),
                    SizedBox(height: 12.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Gradient header — no avatar, clean bottom edge
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildGradientHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFF008DFE),
            Color(0xFF00BCFC),
            Color(0xFF00D2FB),
            Color(0xFF00D2FB),
          ],
        ),
      ),
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 60),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 12.h),
            Row(
              children: [
                SizedBox(width: 10.w),
                CommonImage(
                  imageSrc: 'assets/images/rizipt_image_white_icon.png',
                  height: 42,
                  width: 68,
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    Get.to(() => NotificationScreen());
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
            const Text(
              'Profile',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 12.h),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Avatar — fully reactive, no Stack clipping issues
  // ─────────────────────────────────────────────────────────────────────────
  // ─────────────────────────────────────────────────────────────────────────
  // Avatar — square shape with rounded corners, same padding & camera button
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildAvatar(double radius) {
    return Obx(() {
      final File? image = _c.profileImage.value;
      final String networkUrl = _c.userImageUrl.value;

      return Stack(
        clipBehavior: Clip.none,
        children: [
          // White border container — square with rounded corners
          GestureDetector(
            onTap: () {
              FullScreenImageViewer.open(
                imageFile: image,
                imageSrc: networkUrl,
                defaultImage: 'assets/images/profile.png',
              );
            },
            child: Container(
              width: radius * 2 + 6,
              height: radius * 2 + 6,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16), // square rounded corners
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(3), // same padding as before
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13), // inner clip matches
                child: image != null
                    ? Image.file(
                        image,
                        fit: BoxFit.cover,
                        width: radius * 2,
                        height: radius * 2,
                      )
                    : CommonImage(
                        imageSrc: networkUrl.isNotEmpty
                            ? networkUrl
                            : 'assets/images/profile.png',
                        defaultImage: 'assets/images/profile.png',
                        fill: BoxFit.cover,
                        width: radius * 2,
                        height: radius * 2,
                      ),
              ),
            ),
          ),

          // Camera button — same position, unchanged
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _c.onEditProfileImage,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: const Color(0xFF0094DA),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.camera_alt,
                  color: Colors.white,
                  size: 15,
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Name + email + edit icon
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildNameEmail() {
    return Column(
      children: [
        Obx(
          () => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _c.name.value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF101828),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => _c.onEditProfile(context),
                child: const Icon(
                  Icons.edit,
                  size: 16,
                  color: Color(0xFF667085),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Obx(
          () => Text(
            _c.email.value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: Color(0xFF667085),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Notification row
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildNotificationRow() {
    return _buildUnderlinedRow(
      icon: Icons.notifications_outlined,
      label: 'Notification',
      trailing: Obx(
        () => Switch(
          value: _c.notificationEnabled.value,
          onChanged: _c.toggleNotification,
          activeColor: Colors.white,
          activeTrackColor: const Color(0xFF0094DA),
          inactiveThumbColor: Colors.white,
          inactiveTrackColor: const Color(0xFFD0D5DD),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
      showDivider: false,
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Account section
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildAccountSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Account',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFF101828),
          ),
        ),
        const SizedBox(height: 10),
        _buildUnderlinedRow(
          icon: Icons.lock_outline,
          label: 'Change Password',
          trailing: const Icon(
            Icons.chevron_right,
            color: Color(0xFF0094DA),
            size: 22,
          ),
          onTap: () {
            Get.toNamed(AppRoutes.changePassword);
          },
          showDivider: true,
        ),
        _buildUnderlinedRow(
          icon: Icons.help_outline,
          label: "FAQ's",
          trailing: const Icon(
            Icons.chevron_right,
            color: Color(0xFF0094DA),
            size: 22,
          ),
          onTap: () {
            Get.toNamed(AppRoutes.faqScreen);
          },
          showDivider: true,
        ),
        _buildUnderlinedRow(
          icon: Icons.info_outline,
          label: 'About Us',
          trailing: const Icon(
            Icons.chevron_right,
            color: Color(0xFF0094DA),
            size: 22,
          ),
          onTap: () {
            Get.to(() => AboutUsScreen());
          },
          showDivider: false,
        ),
        _buildUnderlinedRow(
          icon: Icons.info_outline,
          label: 'Settings',
          trailing: const Icon(
            Icons.chevron_right,
            color: Color(0xFF0094DA),
            size: 22,
          ),
          onTap: () {
            Get.to(() => SettingScreen());
          },
          showDivider: false,
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Reusable row: bordered icon | label | trailing | optional underline
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildUnderlinedRow({
    required IconData icon,
    required String label,
    required Widget trailing,
    VoidCallback? onTap,
    required bool showDivider,
  }) {
    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Color(0xff0082CE).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFFE4E7EC),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Icon(
                    icon,
                    color: const Color(0xFF0082CE).withOpacity(0.8),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF101828),
                  ),
                ),
                const Spacer(),
                trailing,
              ],
            ),
          ),
          if (showDivider)
            const Divider(height: 1, thickness: 1, color: Color(0xFFE4E7EC)),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Logout
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildLogoutButton() {
    return GestureDetector(
      onTap: () {
        _showLogoutDialog();
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE4E7EC), width: 1),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout, color: Color(0xFF667085), size: 20),
            SizedBox(width: 8),
            Text(
              'Logout',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Color(0xFF667085),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Delete account
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildDeleteAccountButton() {
    return GestureDetector(
      onTap: () {
        _showDeleteAccountDialog();
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1F0),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFFCCC7), width: 1),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_outline, color: Color(0xFFE03131), size: 20),
            SizedBox(width: 8),
            Text(
              'Delete Account',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Color(0xFFE03131),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteAccountDialog() {
    final TextEditingController _passwordController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title
                const Text(
                  'Delete Account?',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFCC0000),
                  ),
                ),
                const SizedBox(height: 12),

                // Subtitle
                const Text(
                  'This will permanently delete your account. Continue?',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.black87),
                ),
                const SizedBox(height: 20),

                // Password Field
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    hintText: 'Enter your password',
                    hintStyle: const TextStyle(color: Colors.grey),
                    suffixIcon: const Icon(
                      Icons.visibility_off_outlined,
                      color: Colors.grey,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Buttons Row
                Row(
                  children: [
                    // No Button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.grey),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text(
                          'No',
                          style: TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Yes Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          final password = _passwordController.text;
                          // Handle delete logic here
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFCC0000),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Yes',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title
              const Text(
                'Log Out?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFE03131),
                ),
              ),
              const SizedBox(height: 12),

              // Message
              const Text(
                'Are you sure you want to log out?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF667085),
                ),
              ),
              const SizedBox(height: 24),

              // Buttons row
              Row(
                children: [
                  // No button
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.of(ctx).pop(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFFD0D5DD),
                            width: 1.2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'No',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF344054),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Yes button
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        await LocalStorage.removeAllPrefData();
                        Get.offAllNamed(AppRoutes.onboarding);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE03131),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'Yes',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
