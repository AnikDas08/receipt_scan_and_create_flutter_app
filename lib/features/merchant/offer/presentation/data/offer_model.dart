// lib/features/merchant/offer/data/model/offer_model.dart

enum OfferStatus { active, expired }

class OfferModel {
  final String id;
  final String title;
  final String description;
  final String imagePath;
  final OfferStatus status;
  final String endsIn;
  final String redeemCount;
  final String discount;    // e.g. "25"
  final String expiryDate;  // e.g. "08/31/2025"

  const OfferModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.status,
    required this.endsIn,
    required this.redeemCount,
    this.discount = '',
    this.expiryDate = '',
  });
}