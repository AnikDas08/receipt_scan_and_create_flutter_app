import 'dart:io';
import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../screens/document_confirmation_screen.dart';
import '../screens/details_screen.dart';

/// Uses cunning_document_scanner for the camera path.
///
/// Why cunning_document_scanner instead of flutter_doc_scanner:
///   - It returns the scanned image path via a Future that completes AFTER
///     the native UI fully closes — no ActivityResult race condition.
///   - Navigation fires only after the Future resolves, so Get.off() works
///     reliably without any delays or postFrameCallbacks.
///
/// Flow:
///   Camera  → cunning_document_scanner → ScannedDetailsScreen (directly)
///   Gallery → image_picker → DocumentConfirmScreen → ScannedDetailsScreen
class CameraControllerHere extends GetxController {
  bool isScanning = false;

  final ImagePicker _picker = ImagePicker();

  // ─────────────────────────────────────────────────────────────────────────
  // CAMERA — cunning_document_scanner with edge detection
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> openCamera() async {
    if (isScanning) return;

    isScanning = true;
    update();

    try {
      // getPictures returns List<String> of scanned image file paths.
      // noOfPages: 1 → single page / one receipt.
      // The Future completes only after the native scanner is fully dismissed.
      final List<String>? pictures =
      await CunningDocumentScanner.getPictures(noOfPages: 1);

      isScanning = false;
      update();

      if (pictures == null || pictures.isEmpty) return; // user cancelled

      final String scannedPath = pictures.first;
      debugPrint('>>> Scanned path: $scannedPath');

      // ✅ Get.off() replaces CameraScreen with ScannedDetailsScreen.
      // Works reliably because cunning_document_scanner's Future completes
      // only after the native UI is gone — no route popping race condition.
      Get.off(
            () => const ScannedDetailsScreen(),
        transition: Transition.fadeIn,
        arguments: {
          'receiptImageUrl': scannedPath,
        },
      );
    } on PlatformException catch (e) {
      isScanning = false;
      update();
      debugPrint('cunning_document_scanner error: $e');

      if (e.code != 'CANCELLED') {
        Get.snackbar(
          'Scanner Error',
          'Could not open document scanner. ${e.message ?? ''}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
        );
      }
    } catch (e) {
      isScanning = false;
      update();
      debugPrint('Unexpected scanner error: $e');
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // GALLERY — image_picker → DocumentConfirmScreen → ScannedDetailsScreen
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> openGallery() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );
      if (picked == null) return;

      final File imageFile = File(picked.path);

      await Get.to(
            () => DocumentConfirmScreen(imageFile: imageFile),
        transition: Transition.fadeIn,
      );
    } catch (e) {
      debugPrint('Gallery error: $e');
      Get.snackbar(
        'Gallery Error',
        'Could not open gallery. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    }
  }
}