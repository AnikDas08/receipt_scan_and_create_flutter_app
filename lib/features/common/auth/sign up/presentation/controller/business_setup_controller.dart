import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class BusinessSetupController extends GetxController {
  // ── Step 1 fields ────────────────────────────────────────────────────────
  final TextEditingController businessNameController = TextEditingController();
  final TextEditingController businessDescriptionController = TextEditingController();
  final TextEditingController addressController = TextEditingController(text: 'Hong Kong');

  final RxString selectedBusinessType = ''.obs;
  final List<String> businessTypes = [
    'Retail',
    'Restaurant',
    'Healthcare',
    'Technology',
    'Education',
    'Other',
  ];

  // ── Step 2 fields ────────────────────────────────────────────────────────
  final TextEditingController supportLineController = TextEditingController();
  final Rx<File?> businessLogo = Rx<File?>(null);
  final Rx<File?> tradeLicense = Rx<File?>(null);

  final ImagePicker _picker = ImagePicker();

  // ── Step tracking ────────────────────────────────────────────────────────
  final RxInt currentStep = 1.obs;

  // ── Step 1 validation ────────────────────────────────────────────────────
  bool validateStep1() {
    if (businessNameController.text.trim().isEmpty) {
      _showError('Please enter your business name.');
      return false;
    }
    if (selectedBusinessType.value.isEmpty) {
      _showError('Please select a business type.');
      return false;
    }
    if (businessDescriptionController.text.trim().isEmpty) {
      _showError('Please enter a business description.');
      return false;
    }
    if (addressController.text.trim().isEmpty) {
      _showError('Please enter your address.');
      return false;
    }
    return true;
  }

  // ── Step 1 → Step 2 ──────────────────────────────────────────────────────
  void onSaveAndNextStep1() {
    if (validateStep1()) {
      Get.toNamed('/business-setup-step2');
    }
  }

  // ── Pick business logo ───────────────────────────────────────────────────
  Future<void> pickBusinessLogo() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked != null) {
      businessLogo.value = File(picked.path);
    }
  }

  // ── Pick trade license ───────────────────────────────────────────────────
  Future<void> pickTradeLicense() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked != null) {
      tradeLicense.value = File(picked.path);
    }
  }

  // ── Step 2 validation & submit ───────────────────────────────────────────
  void onSaveAndNextStep2() {
    if (businessLogo.value == null) {
      _showError('Please upload your business logo.');
      return;
    }
    if (tradeLicense.value == null) {
      _showError('Please upload your trade license.');
      return;
    }
    if (supportLineController.text.trim().isEmpty) {
      _showError('Please enter your support line.');
      return;
    }
    // TODO: call API to submit business setup
    Get.snackbar(
      'Success',
      'Business setup completed!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF0094DA),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  void _showError(String message) {
    Get.snackbar(
      'Required',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.redAccent,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  @override
  void onClose() {
    businessNameController.dispose();
    businessDescriptionController.dispose();
    addressController.dispose();
    supportLineController.dispose();
    super.onClose();
  }
}