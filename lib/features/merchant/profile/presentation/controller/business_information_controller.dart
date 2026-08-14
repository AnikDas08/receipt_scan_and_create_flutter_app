// lib/features/merchant/business/presentation/controller/business_information_controller.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../config/api/api_end_point.dart';
import '../../../../../services/api/api_service.dart';
import '../../../../../utils/app_snackbar.dart';

class BusinessInformationController extends GetxController {
  // ── text controllers ───────────────────────────────────────────────────────
  late TextEditingController ownerNameController;
  late TextEditingController emailController;
  late TextEditingController businessNameController;
  late TextEditingController businessDescriptionController;
  late TextEditingController addressController;
  late TextEditingController supportLineController;

  // ── dropdown ───────────────────────────────────────────────────────────────
  String selectedBusinessType = 'Food and Drink';

  final List<String> businessTypes = [
    'Cafe',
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
  String tradeLicenseUrl = '';

  // ── loading states ─────────────────────────────────────────────────────────
  bool isLoadingData = false;
  bool isSaving = false;

  @override
  void onInit() {
    super.onInit();
    ownerNameController = TextEditingController();
    emailController = TextEditingController();
    businessNameController = TextEditingController();
    businessDescriptionController = TextEditingController();
    addressController = TextEditingController();
    supportLineController = TextEditingController();

    fetchBusinessInformation();
  }

  @override
  void onClose() {
    ownerNameController.dispose();
    emailController.dispose();
    businessNameController.dispose();
    businessDescriptionController.dispose();
    addressController.dispose();
    supportLineController.dispose();
    super.onClose();
  }

  Future<void> fetchBusinessInformation() async {
    try {
      isLoadingData = true;
      update();

      // 1. Fetch user profile for owner name and email
      try {
        final userResponse = await ApiService.get(ApiEndPoint.userProfile);
        if (userResponse.statusCode == 200) {
          final Map<String, dynamic> userData = userResponse.data['data'] is Map
              ? userResponse.data['data']
              : {};
          final String first = userData['firstName']?.toString() ?? '';
          final String last = userData['lastName']?.toString() ?? '';
          final String fullName = '$first $last'.trim();
          ownerNameController.text = fullName;
          emailController.text = userData['email']?.toString() ?? '';
        }
      } catch (e) {
        debugPrint('❌ userProfile fetch error: $e');
      }

      // 2. Fetch merchant profile for business data
      final merchantResponse = await ApiService.get(ApiEndPoint.merchantProfile);
      if (merchantResponse.statusCode == 200) {
        final Map<String, dynamic> data = merchantResponse.data['data'] is Map
            ? merchantResponse.data['data']
            : {};

        businessNameController.text = data['businessName']?.toString() ?? '';
        businessDescriptionController.text =
            data['businessDescription']?.toString() ?? '';
        addressController.text = data['address']?.toString() ?? '';
        tradeLicenseUrl = data['tradeLicense']?.toString() ?? '';

        final String type = data['businessType']?.toString() ?? '';
        if (type.isNotEmpty) {
          if (!businessTypes.contains(type)) {
            businessTypes.add(type);
          }
          selectedBusinessType = type;
        }

        if (data['phone'] is Map) {
          supportLineController.text =
              data['phone']['number']?.toString() ?? '';
        }
      }
    } catch (e, s) {
      debugPrint('❌ fetchBusinessInformation error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isLoadingData = false;
      update();
    }
  }

  void onBusinessTypeChanged(String? value) {
    if (value != null) {
      selectedBusinessType = value;
      update();
    }
  }

  Future<void> pickTradeLicense() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked != null) {
      tradeLicenseImage = File(picked.path);
      update();
    }
  }

  Future<void> saveChanges() async {
    if (isSaving) return;

    try {
      isSaving = true;
      update();

      // 1. Upload new trade license image if picked
      if (tradeLicenseImage != null) {
        final uploadResponse = await ApiService.multipart(
          ApiEndPoint.uploadMedia,
          imageName: 'image',
          imagePath: tradeLicenseImage!.path,
        );

        if (uploadResponse.statusCode == 200 ||
            uploadResponse.statusCode == 201) {
          final Map<String, dynamic> body = uploadResponse.data is Map
              ? uploadResponse.data
              : {};
          final Map<String, dynamic> data = body['data'] is Map
              ? body['data']
              : {};
          final List<dynamic> images = data['images'] is List
              ? data['images']
              : [];
          if (images.isNotEmpty) {
            tradeLicenseUrl = images.first.toString();
          }
        }
      }

      // 2. Prepare PATCH body for merchants/profile
      final Map<String, dynamic> merchantBody = {
        "businessName": businessNameController.text.trim(),
        "businessType": selectedBusinessType,
        "businessDescription": businessDescriptionController.text.trim(),
        "address": addressController.text.trim(),
        "tradeLicense": tradeLicenseUrl,
        "phone": {
          "countryCode": "+1",
          "number": supportLineController.text.trim(),
        },
      };

      final response = await ApiService.patch(
        ApiEndPoint.merchantProfile,
        body: merchantBody,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        AppSnackbar.success(
          title: "Success",
          message: "Business Information Updated Successfully",
        );
      } else {
        AppSnackbar.error(
          title: "Error",
          message: response.message.isNotEmpty
              ? response.message
              : "Failed to update business information.",
        );
      }
    } catch (e, s) {
      debugPrint('❌ saveChanges error: $e');
      debugPrintStack(stackTrace: s);
      AppSnackbar.error(title: "Error", message: e.toString());
    } finally {
      isSaving = false;
      update();
    }
  }
}