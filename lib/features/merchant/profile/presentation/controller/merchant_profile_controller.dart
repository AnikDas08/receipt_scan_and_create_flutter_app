import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../config/route/app_routes.dart';

class MerchantProfileController extends GetxController {
  final RxString name = "Mr's Alex".obs;
  final String email = "alex.morgan@email.com";
  final RxBool notificationEnabled = true.obs;
  final Rx<File?> profileImage = Rx<File?>(null);

  final ImagePicker _picker = ImagePicker();

  // ── Toggle notification ──────────────────────────────────────────────────
  void toggleNotification(bool value) {
    notificationEnabled.value = value;
  }

  // ── Open gallery and pick profile image ──────────────────────────────────
  Future<void> onEditProfileImage() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked != null) {
      profileImage.value = File(picked.path);
      Get.snackbar(
        'Success',
        'Profile picture updated successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF0094DA),
        colorText: Colors.white,
        icon: const Icon(Icons.check_circle, color: Colors.white),
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 2),
      );
    }
  }

  // ── Show edit name dialog ─────────────────────────────────────────────────
  void onEditProfile(BuildContext context) {
    final TextEditingController nameController =
    TextEditingController(text: name.value);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Change Name',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF101828),
          ),
        ),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Enter your name',
            hintStyle: const TextStyle(color: Color(0xFF98A2B3)),
            filled: true,
            fillColor: const Color(0xFFF2F6FB),
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
              const BorderSide(color: Color(0xFF0094DA), width: 1.5),
            ),
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0094DA),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  final updated = nameController.text.trim();
                  if (updated.isNotEmpty) {
                    name.value = updated;
                    Navigator.of(ctx).pop();
                    Get.snackbar(
                      'Success',
                      'Name updated successfully!',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: const Color(0xFF0094DA),
                      colorText: Colors.white,
                      icon: const Icon(Icons.check_circle, color: Colors.white),
                      margin: const EdgeInsets.all(16),
                      borderRadius: 12,
                      duration: const Duration(seconds: 2),
                    );
                  }
                },
                child: const Text(
                  'Update',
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
    );
  }

  void onChangePassword() {
    Get.toNamed(AppRoutes.changePassword);
  }

  void onFAQs() {
    // TODO: navigate to FAQs
  }

  void onAboutUs() {
    // TODO: navigate to about us
  }

  void onLogout() {

  }

  void onDeleteAccount() {
    // TODO: handle delete account
  }

  @override
  void onInit() {
    super.onInit();
  }
}