// lib/features/merchant/offer/presentation/controller/offer_controller.dart

import 'package:get/get.dart';

import '../data/offer_model.dart';

class OfferController extends GetxController {
  /// List of offers displayed on the screen.
  List<OfferModel> offers = [];

  @override
  void onInit() {
    super.onInit();
    _loadOffers();
  }

  void _loadOffers() {
    // Replace with your actual API / repository call.
    offers = [
      const OfferModel(
        id: '1',
        title: 'Summer Solstice Sale',
        description:
        '20% off all personal items for rewards members. Minimum purchase of \$50 required.',
        imagePath: 'assets/images/offer_bg.png', // swap with real asset
        status: OfferStatus.active,
        endsIn: 'Ends in 4 days',
        redeemCount: '1.2k Redeemed',
      ),
      const OfferModel(
        id: '2',
        title: 'Summer Solstice Sale',
        description:
        '20% off all personal items for rewards members. Minimum purchase of \$50 required.',
        imagePath: 'assets/images/offer_bg.png',
        status: OfferStatus.expired,
        endsIn: 'Ends in 4 days',
        redeemCount: '1.2k Redeemed',
      ),
      const OfferModel(
        id: '3',
        title: 'Summer Solstice Sale',
        description:
        '20% off all personal items for rewards members. Minimum purchase of \$50 required.',
        imagePath: 'assets/images/offer_bg.png',
        status: OfferStatus.active,
        endsIn: 'Ends in 4 days',
        redeemCount: '1.2k Redeemed',
      ),
    ];
    update(); // triggers GetBuilder rebuild
  }

  /// Call this to refresh offers (e.g. pull-to-refresh).
  Future<void> refreshOffers() async {
    // await yourRepository.fetchOffers();
    _loadOffers();
  }
}