// lib/features/merchant/offer/presentation/data/offer_model.dart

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
  final String code;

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
    this.code = '',
  });

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    final String statusStr = json['status']?.toString().toLowerCase() ?? 'active';
    final OfferStatus status = statusStr == 'active' ? OfferStatus.active : OfferStatus.expired;

    final String expiresAtStr = json['expiresAt']?.toString() ?? '';
    String endsIn = '';
    String expiryDate = '';
    if (expiresAtStr.isNotEmpty) {
      try {
        final DateTime exp = DateTime.parse(expiresAtStr);
        final DateTime now = DateTime.now();
        final Duration diff = exp.difference(now);
        if (diff.inDays > 0) {
          endsIn = 'Ends in ${diff.inDays} days';
        } else if (diff.inHours > 0) {
          endsIn = 'Ends in ${diff.inHours} hrs';
        } else if (diff.isNegative) {
          endsIn = 'Expired';
        } else {
          endsIn = 'Ends today';
        }
        expiryDate =
            '${exp.day.toString().padLeft(2, '0')}/${exp.month.toString().padLeft(2, '0')}/${exp.year}';
      } catch (_) {
        endsIn = expiresAtStr;
      }
    }

    final int redeems = json['redeemCount'] is int
        ? json['redeemCount']
        : int.tryParse(json['redeemCount']?.toString() ?? '0') ?? 0;

    return OfferModel(
      id: json['_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      imagePath: json['image']?.toString() ?? '',
      status: status,
      endsIn: endsIn.isNotEmpty ? endsIn : 'Active',
      redeemCount: '$redeems Redeemed',
      discount: json['discountPercentage']?.toString() ?? '',
      expiryDate: expiryDate,
      code: json['code']?.toString() ?? '',
    );
  }
}