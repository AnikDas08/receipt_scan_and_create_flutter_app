import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class OfferRedeemedController extends GetxController {
  bool isLoading = false;

  final String brandLogo = 'assets/images/temp_image.png';
  final String brandName = 'Zara Fashion';
  final String couponCode = 'LUMEN-ZARA-10';
  final String validDuration = 'Valid for 24 hours';

  bool isCopied = false;

  void copyCode() async {
    await Clipboard.setData(ClipboardData(text: couponCode));
    isCopied = true;
    update();
    await Future.delayed(const Duration(seconds: 2));
    isCopied = false;
    update();
  }

  void onBackToHome() {
    Get.back();
  }
}