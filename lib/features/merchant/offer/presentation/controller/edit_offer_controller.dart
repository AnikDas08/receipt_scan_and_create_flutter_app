// lib/features/merchant/offer/presentation/controller/edit_offer_controller.dart

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class EditOfferController extends GetxController {
  // ── text controllers ───────────────────────────────────────────────────────
  late TextEditingController titleController;
  late TextEditingController descriptionController;
  late TextEditingController discountController;
  late TextEditingController expiryController;

  // ── image ──────────────────────────────────────────────────────────────────
  File? pickedImage;

  // ── loading states ─────────────────────────────────────────────────────────
  bool isSaving = false;
  bool isDeleting = false;

  @override
  void onInit() {
    super.onInit();
    // Static values — replace with your API call if needed
    titleController = TextEditingController(text: 'Summer Solstice Special');
    descriptionController = TextEditingController(
        text:
        'get 25% off all seasonal items during our mid-year celebration event. Limited time only!');
    discountController = TextEditingController(text: '25');
    expiryController = TextEditingController(text: '08/31/2025');
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    discountController.dispose();
    expiryController.dispose();
    super.onClose();
  }

  // ── pick image from gallery ────────────────────────────────────────────────
  Future<void> changeImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      pickedImage = File(picked.path);
      update();
    }
  }

  // ── save changes ───────────────────────────────────────────────────────────
  Future<void> saveChanges() async {
    if (titleController.text.trim().isEmpty) {
      Get.snackbar('Validation', 'Offer title cannot be empty.',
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

  // ── delete offer ───────────────────────────────────────────────────────────
  Future<void> deleteOffer() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete Coupon'),
        content: const Text(
            'Are you sure you want to permanently delete this Coupon?'),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Get.back(result: true),
              child:
              const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirmed != true) return;

    isDeleting = true;
    update();

    // TODO: replace with your actual API / repository delete call
    await Future.delayed(const Duration(milliseconds: 800));

    isDeleting = false;
    update();

    Get.back(result: 'deleted');
  }
}