import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../component/image/common_image.dart';
import '../../../../../component/image/full_screen_image_viewer.dart';
import '../../../../../utils/app_snackbar.dart';
import '../controller/merchant_profile_controller.dart';

class MerchantEditProfileScreen extends StatefulWidget {
  const MerchantEditProfileScreen({super.key});

  @override
  State<MerchantEditProfileScreen> createState() =>
      _MerchantEditProfileScreenState();
}

class _MerchantEditProfileScreenState extends State<MerchantEditProfileScreen> {
  late final MerchantProfileController _c;
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  File? _selectedImageFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _c = Get.isRegistered<MerchantProfileController>()
        ? Get.find<MerchantProfileController>()
        : Get.put(MerchantProfileController());

    _firstNameController = TextEditingController(text: _c.firstName.value);
    _lastNameController = TextEditingController(text: _c.lastName.value);
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (picked != null) {
        setState(() {
          _selectedImageFile = File(picked.path);
        });
      }
    } catch (e) {
      debugPrint('❌ _pickImage error: $e');
    }
  }

  Future<void> _handleSave() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final success = await _c.saveProfile(
      first: _firstNameController.text,
      last: _lastNameController.text,
      imageFile: _selectedImageFile,
    );
    if (success && mounted) {
      Navigator.of(context).pop();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        AppSnackbar.success(
          title: 'Success',
          message: 'Profile updated successfully!',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          children: [
            // ── Gradient Header ──────────────────────────────────────────
            _buildGradientHeader(),

            // ── Avatar with Camera button ────────────────────────────────
            Transform.translate(
              offset: const Offset(0, -50),
              child: Column(
                children: [
                  _buildEditableAvatar(52),
                  SizedBox(height: 8.h),
                  Text(
                    'Tap camera icon to change photo',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: const Color(0xFF64748B),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),

            // ── Form Fields Card ─────────────────────────────────────────
            Transform.translate(
              offset: const Offset(0, -30),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10.r,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // First Name
                      _buildFieldLabel('First Name'),
                      SizedBox(height: 6.h),
                      _buildTextField(
                        controller: _firstNameController,
                        hint: 'Enter first name',
                        icon: Icons.person_outline_rounded,
                      ),
                      SizedBox(height: 16.h),

                      // Last Name
                      _buildFieldLabel('Last Name'),
                      SizedBox(height: 6.h),
                      _buildTextField(
                        controller: _lastNameController,
                        hint: 'Enter last name',
                        icon: Icons.person_outline_rounded,
                      ),
                      SizedBox(height: 16.h),

                      // Email (Read-only)
                      _buildFieldLabel('Email Address'),
                      SizedBox(height: 6.h),
                      _buildReadOnlyEmailField(),
                    ],
                  ),
                ),
              ),
            ),

            // ── Save Button ──────────────────────────────────────────────
            Transform.translate(
              offset: const Offset(0, -10),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Obx(() {
                  final bool isBusy = _c.isUpdatingName.value;

                  return SizedBox(
                    width: double.infinity,
                    height: 52.h,
                    child: ElevatedButton(
                      onPressed: isBusy ? null : _handleSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0094DA),
                        disabledBackgroundColor:
                            const Color(0xFF0094DA).withOpacity(0.6),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: isBusy
                          ? SizedBox(
                              width: 22.w,
                              height: 22.h,
                              child: const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              'Save Changes',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  );
                }),
              ),
            ),

            SizedBox(height: 30.h),
          ],
        ),
      ),
    );
  }

  // ── Gradient Header ────────────────────────────────────────────────────────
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
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        top: 10.h,
        bottom: 70.h,
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            // Back Button
            GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                width: 38.r,
                height: 38.r,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
            SizedBox(width: 14.w),

            // Screen Title
            Text(
              'Edit Profile',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Avatar with Camera button ──────────────────────────────────────────────
  Widget _buildEditableAvatar(double radius) {
    return Obx(() {
      final File? image = _selectedImageFile ?? _c.profileImage.value;
      final String networkUrl = _c.userImageUrl.value;
      final bool isBusy = _c.isUpdatingName.value;

      return Stack(
        clipBehavior: Clip.none,
        children: [
          // White container + image (square with rounded corners matching merchant style)
          GestureDetector(
            onTap: () {
              FullScreenImageViewer.open(
                imageFile: image,
                imageSrc: _selectedImageFile == null ? networkUrl : '',
                defaultImage: 'assets/images/profile.png',
              );
            },
            child: Container(
              width: radius * 2 + 6,
              height: radius * 2 + 6,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(3),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13.r),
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

          // Camera Edit Badge Button
          Positioned(
            bottom: -2,
            right: -2,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: isBusy ? null : _pickImage,
              child: Container(
                width: 34.r,
                height: 34.r,
                decoration: BoxDecoration(
                  color: const Color(0xFF0094DA),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  color: Colors.white,
                  size: 17,
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  // ── Field Label ────────────────────────────────────────────────────────────
  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 13.5.sp,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF344054),
      ),
    );
  }

  // ── Text Input Field ───────────────────────────────────────────────────────
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1),
      ),
      child: TextField(
        controller: controller,
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF1E293B),
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontSize: 13.5.sp,
            color: const Color(0xFF94A3B8),
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: Icon(
            icon,
            size: 20.sp,
            color: const Color(0xFF64748B),
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 14.w,
            vertical: 14.h,
          ),
        ),
      ),
    );
  }

  // ── Read-only Email Field ──────────────────────────────────────────────────
  Widget _buildReadOnlyEmailField() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      child: TextField(
        controller: TextEditingController(text: _c.email.value),
        enabled: false,
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF64748B),
        ),
        decoration: InputDecoration(
          prefixIcon: Icon(
            Icons.mail_outline_rounded,
            size: 20.sp,
            color: const Color(0xFF94A3B8),
          ),
          suffixIcon: Icon(
            Icons.lock_outline_rounded,
            size: 18.sp,
            color: const Color(0xFF94A3B8),
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 14.w,
            vertical: 14.h,
          ),
        ),
      ),
    );
  }
}
