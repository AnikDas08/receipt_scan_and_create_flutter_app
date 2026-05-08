import 'dart:collection';

import 'package:get/get.dart';

import '../screen/offer_redeem_screen.dart';

class OfferDetailController extends GetxController {
  bool isLoading = false;

  final String offerImage = '';
  final String brandLogo = '';
  final String brandName = 'Zara';
  final String brandSubtitle = 'Exclusive Partner Offer';
  final String endsIn = 'Ends in 4 Days';
  final String discountPercentage = '10% Off';
  final String expiryDate = 'Oct 31, 2023';
  final String description = 'Get 10% off your next purchase.';

  void onRedeemNow() {
    Get.to(() => const OfferRedeemedScreen());
  }
}