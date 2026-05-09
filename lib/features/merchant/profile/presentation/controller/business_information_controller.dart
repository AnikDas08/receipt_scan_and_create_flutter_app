// lib/features/merchant/business/presentation/controller/business_information_controller.dart

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class BusinessInformationController extends GetxController {
  // ── text controllers ───────────────────────────────────────────────────────
  late TextEditingController ownerNameController;
  late TextEditingController emailController;
  late TextEditingController businessDescriptionController;
  late TextEditingController addressController;
  late TextEditingController supportLineController;

  // ── dropdown ───────────────────────────────────────────────────────────────
  String selectedBusinessType = 'Food and Drink';

  final List<String> businessTypes = [
    'Food and Drink',
    'Retail',
    'Health & Beauty',
    'Fashion',
    'Electronics',
    'Services',
    'Other',
  ];

  // ── trade license image ────────────────────────────────────────────────────
  File? tradeLicenseImage;

  // ── loading ────────────────────────────────────────────────────────────────
  bool isSaving = false;

  @override
  void onInit() {
    super.onInit();
    // Static values
    ownerNameController = TextEditingController(text: 'Global Merchant');
    emailController = TextEditingController(text: '');
    businessDescriptionController = TextEditingController(
        text:
        'Delivering high-quality food and beverages with great taste and excellent service.');
    addressController = TextEditingController(
        text: 'House 12, Road 5, Dhanmondi, Dhaka, Bangladesh');
    supportLineController = TextEditingController(text: '+1 (555) 942-0129');
  }

  @override
  void onClose() {
    ownerNameController.dispose();
    emailController.dispose();
    businessDescriptionController.dispose();
    addressController.dispose();
    supportLineController.dispose();
    super.onClose();
  }

  void onBusinessTypeChanged(String? value) {
    if (value != null) {
      selectedBusinessType = value;
      update();
    }
  }

  Future<void> pickTradeLicense() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      tradeLicenseImage = File(picked.path);
      update();
    }
  }

  Future<void> saveChanges() async {
    if (ownerNameController.text.trim().isEmpty) {
      Get.snackbar('Validation', 'Owner name cannot be empty.',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    isSaving = true;
    update();

    // TODO: replace with your actual API / repository save call
    await Future.delayed(const Duration(milliseconds: 800));

    isSaving = false;
    update();

    Get.back(result: true);
  }
}