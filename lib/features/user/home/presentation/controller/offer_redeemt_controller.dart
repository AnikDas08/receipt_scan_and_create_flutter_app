import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/config/route/app_routes.dart';

class OfferRedeemedController extends GetxController {
  bool isLoading = false;

  String brandLogo = '';
  String brandName = '';
  String couponCode = '';
  String validDuration = '';

  bool isCopied = false;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map<String, dynamic>) {
      couponCode = args['code']?.toString() ?? '';
      validDuration = args['validUntil']?.toString() ?? '';
      brandName = args['brandName']?.toString() ?? '';
      brandLogo = args['brandLogo']?.toString() ?? '';
    }
  }

  void copyCode() async {
    await Clipboard.setData(ClipboardData(text: couponCode));
    isCopied = true;
    update();
    await Future.delayed(const Duration(seconds: 2));
    isCopied = false;
    update();
  }

  void onBackToHome() {
    Get.offAllNamed(AppRoutes.homeNav);
  }
}