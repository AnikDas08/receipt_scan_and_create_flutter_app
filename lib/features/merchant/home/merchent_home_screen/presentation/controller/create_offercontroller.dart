import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../../config/api/api_end_point.dart';
import '../../../../../../services/api/api_service.dart';
import '../../../../../../utils/app_snackbar.dart';
import 'package:rizipt_receipt_app/features/common/nav_bar/nav_bar.dart';

class CreateOfferController extends GetxController {
  final TextEditingController offerTitleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController couponcode = TextEditingController();
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController expiryDateController = TextEditingController();

  final Rx<File?> uploadedImage = Rx<File?>(null);
  final RxDouble discountPercentage = 25.0.obs;

  DateTime? selectedStartDate;
  DateTime? selectedExpiryDate;

  final RxBool isLoading = false.obs;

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

  // ── Pick start date ────────────────────────────────────────────────────
  Future<void> pickStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedStartDate ?? DateTime.now(),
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
      selectedStartDate = picked;
      final formatted =
          '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      startDateController.text = formatted;
    }
  }

  // ── Pick expiry date ────────────────────────────────────────────────────
  Future<void> pickExpiryDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          selectedExpiryDate ?? DateTime.now().add(const Duration(days: 7)),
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
      selectedExpiryDate = picked;
      final formatted =
          '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      expiryDateController.text = formatted;
    }
  }

  // ── Publish coupon API call ──────────────────────────────────────────────
  Future<void> onPublishOffer() async {
    if (isLoading.value) return;

    final String title = offerTitleController.text.trim();
    final String description = descriptionController.text.trim();
    final String code = couponcode.text.trim();

    if (title.isEmpty) {
      AppSnackbar.error(
        title: 'Required',
        message: 'Please enter a coupon title.',
      );
      return;
    }
    if (code.isEmpty) {
      AppSnackbar.error(
        title: 'Required',
        message: 'Please enter a coupon code.',
      );
      return;
    }

    try {
      isLoading.value = true;

      // 1. Upload image if selected
      String imageUrl = '';
      if (uploadedImage.value != null) {
        final uploadResponse = await ApiService.multipart(
          ApiEndPoint.uploadMedia,
          imageName: 'image',
          imagePath: uploadedImage.value!.path,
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
            imageUrl = images.first.toString();
          }
        }
      }

      // 2. Prepare dates as ISO string
      final DateTime startDT = selectedStartDate ?? DateTime.now();
      final DateTime expiryDT =
          selectedExpiryDate ?? DateTime.now().add(const Duration(days: 30));

      final Map<String, dynamic> payload = {
        "title": title,
        "description": description,
        "code": code,
        "discountPercentage": discountPercentage.value.round(),
        "image": imageUrl,
        "startsAt": startDT.toUtc().toIso8601String(),
        "expiresAt": expiryDT.toUtc().toIso8601String(),
      };

      final response = await ApiService.post(
        ApiEndPoint.createCoupon,
        body: payload,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.offAll(
          () => HomeNavScreen(initialIndex: 2),
          arguments: {'index': 2},
        );
        AppSnackbar.success(
          title: 'Success',
          message: 'Coupon created successfully!',
        );
      } else {
        AppSnackbar.error(
          title: 'Error',
          message: response.message.isNotEmpty
              ? response.message
              : 'Failed to create coupon.',
        );
      }
    } catch (e, s) {
      debugPrint('❌ onPublishOffer error: $e');
      debugPrintStack(stackTrace: s);
      AppSnackbar.error(title: 'Error', message: e.toString());
    } finally {
      isLoading.value = false;
    }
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