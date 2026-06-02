import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class CreateOfferController extends GetxController {
  final TextEditingController offerTitleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController couponcode = TextEditingController();
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController expiryDateController = TextEditingController();

  final Rx<File?> uploadedImage = Rx<File?>(null);
  final RxDouble discountPercentage = 25.0.obs;

  final ImagePicker _picker = ImagePicker();

  // ── Pick image ──────────────────────────────────────────────────────────
  Future<void> pickImage() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked != null) {
      uploadedImage.value = File(picked.path);
    }
  }

  // ── Pick expiry date ────────────────────────────────────────────────────
  Future<void> pickExpiryDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF0094DA),
            onPrimary: Colors.white,
            onSurface: Color(0xFF101828),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      final formatted =
          '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      expiryDateController.text = formatted;
    }
  }

  // ── Pick start date ────────────────────────────────────────────────────
  Future<void> pickStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF0094DA),
            onPrimary: Colors.white,
            onSurface: Color(0xFF101828),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      final formatted =
          '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      startDateController.text = formatted;
    }
  }

  // ── Publish offer ───────────────────────────────────────────────────────
  void onPublishOffer() {
    if (offerTitleController.text.trim().isEmpty) {
      Get.snackbar(
        'Required',
        'Please enter an offer title.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }
    // TODO: call API
    Get.snackbar(
      'Success',
      'Your offer will be live immediately after publishing!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF0094DA),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  @override
  void onClose() {
    offerTitleController.dispose();
    descriptionController.dispose();
    startDateController.dispose();
    expiryDateController.dispose();
    couponcode.dispose();
    super.onClose();
  }
}