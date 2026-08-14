// lib/features/merchant/offer/presentation/controller/edit_offer_controller.dart

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../config/api/api_end_point.dart';
import '../../../../../../services/api/api_service.dart';
import '../../../../../../utils/app_snackbar.dart';

class EditOfferController extends GetxController {
  String? couponId;

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController codeController = TextEditingController();
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController expiryController = TextEditingController();

  final RxDouble discountPercentage = 25.0.obs;

  String imageUrl = '';
  File? pickedImage;

  DateTime? selectedStartDate;
  DateTime? selectedExpiryDate;

  bool isLoadingData = false;
  bool isSaving = false;
  bool isDeleting = false;

  final ImagePicker _picker = ImagePicker();

  void initCoupon(String? id) {
    if (id != null && id.isNotEmpty && couponId != id) {
      couponId = id;
      fetchCouponDetails(id);
    }
  }

  Future<void> fetchCouponDetails(String id) async {
    try {
      isLoadingData = true;
      update();

      final response = await ApiService.get('${ApiEndPoint.singleCoupon}$id');
      if (response.statusCode == 200) {
        final Map<String, dynamic> body = response.data is Map
            ? response.data
            : {};
        final Map<String, dynamic> data = body['data'] is Map
            ? body['data']
            : {};

        titleController.text = data['title']?.toString() ?? '';
        descriptionController.text = data['description']?.toString() ?? '';
        codeController.text = data['code']?.toString() ?? '';

        final double disc = (data['discountPercentage'] is num)
            ? (data['discountPercentage'] as num).toDouble()
            : double.tryParse(data['discountPercentage']?.toString() ?? '25') ??
                  25.0;
        discountPercentage.value = disc.clamp(5.0, 75.0);

        imageUrl = data['image']?.toString() ?? '';

        final String startsAtStr = data['startsAt']?.toString() ?? '';
        if (startsAtStr.isNotEmpty) {
          try {
            selectedStartDate = DateTime.parse(startsAtStr);
            startDateController.text =
                '${selectedStartDate!.day.toString().padLeft(2, '0')}/${selectedStartDate!.month.toString().padLeft(2, '0')}/${selectedStartDate!.year}';
          } catch (_) {}
        }

        final String expiresAtStr = data['expiresAt']?.toString() ?? '';
        if (expiresAtStr.isNotEmpty) {
          try {
            selectedExpiryDate = DateTime.parse(expiresAtStr);
            expiryController.text =
                '${selectedExpiryDate!.day.toString().padLeft(2, '0')}/${selectedExpiryDate!.month.toString().padLeft(2, '0')}/${selectedExpiryDate!.year}';
          } catch (_) {}
        }
      }
    } catch (e, s) {
      debugPrint('❌ fetchCouponDetails error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isLoadingData = false;
      update();
    }
  }

  Future<void> changeImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked != null) {
      pickedImage = File(picked.path);
      update();
    }
  }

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
      update();
    }
  }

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
      expiryController.text = formatted;
      update();
    }
  }

  Future<void> saveChanges() async {
    if (isSaving) return;

    final String title = titleController.text.trim();
    final String code = codeController.text.trim();

    if (title.isEmpty) {
      AppSnackbar.error(
        title: 'Validation',
        message: 'Coupon title cannot be empty.',
      );
      return;
    }

    try {
      isSaving = true;
      update();

      // 1. Upload new image if picked
      if (pickedImage != null) {
        final uploadResponse = await ApiService.multipart(
          ApiEndPoint.uploadMedia,
          imageName: 'image',
          imagePath: pickedImage!.path,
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

      final DateTime startDT = selectedStartDate ?? DateTime.now();
      final DateTime expiryDT =
          selectedExpiryDate ?? DateTime.now().add(const Duration(days: 30));

      final Map<String, dynamic> payload = {
        "title": title,
        "description": descriptionController.text.trim(),
        "code": code,
        "discountPercentage": discountPercentage.value.round(),
        "image": imageUrl,
        "startsAt": startDT.toUtc().toIso8601String(),
        "expiresAt": expiryDT.toUtc().toIso8601String(),
      };

      final response = await ApiService.patch(
        '${ApiEndPoint.coupon}${couponId ?? ''}',
        body: payload,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        AppSnackbar.success(
          title: "Success",
          message: "Coupon updated successfully!",
        );
      } else {
        AppSnackbar.error(
          title: "Error",
          message: response.message.isNotEmpty
              ? response.message
              : "Failed to update coupon.",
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

  Future<void> deleteOffer() async {
    final confirmed = await Get.dialog<bool>(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        backgroundColor: Colors.white,
        elevation: 8,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Red trash icon in soft circle
              Container(
                width: 56.w,
                height: 56.h,
                decoration: const BoxDecoration(
                  color: Color(0xFFFEE4E2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.delete_outline_rounded,
                  color: const Color(0xFFD92D20),
                  size: 28.sp,
                ),
              ),

              SizedBox(height: 16.h),

              // Title
              Text(
                'Delete Coupon?',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF101828),
                ),
              ),

              SizedBox(height: 8.h),

              // Description
              Text(
                'Are you sure you want to permanently delete this coupon? This action cannot be undone.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF667085),
                  height: 1.4,
                ),
              ),

              SizedBox(height: 24.h),

              // Buttons Row
              Row(
                children: [
                  // Cancel Button
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Get.back(result: false),
                      child: Container(
                        height: 44.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F4F7),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF344054),
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(width: 12.w),

                  // Delete Button
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Get.back(result: true),
                      child: Container(
                        height: 44.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD92D20),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Delete',
                          style: TextStyle(
                            fontSize: 14.sp,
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
      barrierDismissible: true,
    );

    if (confirmed != true) return;

    try {
      isDeleting = true;
      update();

      final response = await ApiService.delete(
        '${ApiEndPoint.coupon}${couponId ?? ''}',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.back(result: 'deleted');
        AppSnackbar.success(
          title: "Success",
          message: "Coupon deleted successfully!",
        );
      } else {
        AppSnackbar.error(
          title: "Error",
          message: response.message.isNotEmpty
              ? response.message
              : "Failed to delete coupon.",
        );
      }
    } catch (e, s) {
      debugPrint('❌ deleteOffer error: $e');
      debugPrintStack(stackTrace: s);
      AppSnackbar.error(title: "Error", message: e.toString());
    } finally {
      isDeleting = false;
      update();
    }
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    codeController.dispose();
    startDateController.dispose();
    expiryController.dispose();
    super.onClose();
  }
}
