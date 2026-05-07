import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_doc_scanner/flutter_doc_scanner.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../screens/document_confirmation_screen.dart';
import '../screens/details_screen.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// CameraControllerHere
///
/// Uses [flutter_doc_scanner ^0.0.20] for the camera path.
///
/// How flutter_doc_scanner works
/// ──────────────────────────────
/// • It launches the NATIVE OS scanner UI (ML Kit on Android, VisionKit on iOS).
/// • There is NO embedded Flutter widget — the whole camera + crop + confirm
///   experience is handled by the OS. We just call one async method and get
///   back a list of image file paths.
/// • Because the native UI already includes its own confirm/retake flow,
///   we skip our custom DocumentScannerScreen and DocumentConfirmScreen for
///   the CAMERA path.
/// • For the GALLERY path we still show DocumentConfirmScreen so the user
///   can review before OCR.
///
/// Flow
/// ────
/// Camera:
///   CameraScreen
///     └─ openCamera()
///          └─ FlutterDocScanner().getScannedDocumentAsImages(page:1)
///               └─ native OS scanner opens (crop + auto-detect + confirm inside)
///                    └─ returns [{ 'images': ['/path/to/cropped.jpg'], 'count': 1 }]
///                         └─ DocumentScannedDetailsScreen (OCR)
///
/// Gallery:
///   CameraScreen
///     └─ openGallery()
///          └─ image_picker
///               └─ DocumentConfirmScreen  (manual review)
///                    └─ DocumentScannedDetailsScreen (OCR)
///
class CameraControllerHere extends GetxController {
  bool isScanning = false;

  final ImagePicker _picker = ImagePicker();

  // ─────────────────────────────────────────────────────────────────────────
  // CAMERA — launches native ML Kit / VisionKit scanner
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> openCamera() async {
    if (isScanning) return;

    isScanning = true;
    update();

    try {
      // getScannedDocumentAsImages returns:
      //   { 'images': List<String> (file paths), 'count': int }
      // page: 1  → limit to single page (one receipt)
      final dynamic result = await FlutterDocScanner()
          .getScannedDocumentAsImages(page: 1);

      isScanning = false;
      update();

      if (result == null) return; // user cancelled

      // Extract image paths from result map
      final List<String> imagePaths = _extractImagePaths(result);
      if (imagePaths.isEmpty) return;

      final File scannedFile = File(imagePaths.first);

      // Native scanner already did crop + confirm — go straight to details
      Get.to(
            () => const ScannedDetailsScreen(),
        transition: Transition.fadeIn,
      );
    } on PlatformException catch (e) {
      isScanning = false;
      update();

      debugPrint('flutter_doc_scanner error: $e');

      // Show only if it's a real error, not a user cancel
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
  // GALLERY — image_picker → DocumentConfirmScreen → OCR
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> openGallery() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );
      if (picked == null) return; // cancelled

      final File imageFile = File(picked.path);

      // Show confirm screen so user can review before OCR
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

  // ─────────────────────────────────────────────────────────────────────────
  // Helper — extract file paths from the dynamic result map
  //
  // The package returns either:
  //   { 'images': ['path1', 'path2'], 'count': 2 }   (new API)
  //   { 'Uri': ['path1'], 'Count': 1 }                (legacy Android API)
  // ─────────────────────────────────────────────────────────────────────────
  List<String> _extractImagePaths(dynamic result) {
    if (result is Map) {
      // New key
      if (result.containsKey('images')) {
        final raw = result['images'];
        if (raw is List) return raw.whereType<String>().toList();
      }
      // Legacy key
      if (result.containsKey('Uri')) {
        final raw = result['Uri'];
        if (raw is List) return raw.whereType<String>().toList();
        if (raw is String && raw.isNotEmpty) return [raw];
      }
    }
    if (result is List) {
      return result.whereType<String>().toList();
    }
    return [];
  }
}