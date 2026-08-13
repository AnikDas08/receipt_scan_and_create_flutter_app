import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../../config/api/api_end_point.dart';
import '../../../../../../services/api/api_service.dart';
import '../../../../../../utils/app_snackbar.dart';
import '../screen/business_complete_screen.dart';

class BusinessSetupController extends GetxController {
  // ── Step 1 fields ────────────────────────────────────────────────────────
  final TextEditingController businessNameController = TextEditingController();
  final TextEditingController businessDescriptionController =
      TextEditingController();
  final TextEditingController addressController = TextEditingController(
    text: 'Hong Kong',
  );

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
  bool isLoading = false;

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
  Future<void> submitMerchantProfile() async {
    if (!validateStep1()) return;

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

    try {
      isLoading = true;
      update();

      // 1. Upload Business Logo to media-uploads/upload
      final String? logoUrl = await _uploadImageFile(businessLogo.value!);
      if (logoUrl == null || logoUrl.isEmpty) {
        _showError('Failed to upload business logo.');
        return;
      }

      // 2. Upload Trade License to media-uploads/upload
      final String? tradeLicenseUrl = await _uploadImageFile(
        tradeLicense.value!,
      );
      if (tradeLicenseUrl == null || tradeLicenseUrl.isEmpty) {
        _showError('Failed to upload trade license.');
        return;
      }

      // 3. Submit Profile to merchants/profile
      final Map<String, dynamic> body = {
        "businessName": businessNameController.text.trim(),
        "businessType": selectedBusinessType.value,
        "businessDescription": businessDescriptionController.text.trim(),
        "logo": logoUrl,
        "tradeLicense": tradeLicenseUrl,
        "address": addressController.text.trim(),
        "phone": {
          "countryCode": "+1",
          "number": supportLineController.text.trim(),
        },
      };

      final response = await ApiService.patch(
        ApiEndPoint.merchantProfile,
        body: body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        AppSnackbar.success(
          title: 'Success',
          message: response.message.isNotEmpty
              ? response.message
              : 'Business setup completed successfully!',
        );
        Get.to(() => const BusinessCompleteScreen());
      } else {
        _showError(
          response.message.isNotEmpty
              ? response.message
              : 'Failed to submit business setup.',
        );
      }
    } catch (e, s) {
      debugPrint('❌ submitMerchantProfile error: $e');
      debugPrintStack(stackTrace: s);
      _showError('An error occurred during submission.');
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<String?> _uploadImageFile(File file) async {
    try {
      final response = await ApiService.multipartImage(
        ApiEndPoint.uploadMedia,
        files: [
          {'name': 'image', 'image': file.path},
        ],
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data =
            response.data['data'] ?? response.data ?? {};
        final List<dynamic> images = data['images'] ?? [];
        if (images.isNotEmpty) {
          return images.first.toString();
        }
      }
    } catch (e) {
      debugPrint('❌ _uploadImageFile error: $e');
    }
    return null;
  }

  void _showError(String message) {
    AppSnackbar.error(title: 'Required', message: message);
  }

  @override
  void onClose() {
    // Keep controllers alive
    super.onClose();
  }
}
