class PublicCouponModel {
  final String id;
  final String title;
  final String description;
  final String code;
  final num discountPercentage;
  final String image;
  final int redeemCount;
  final String expiresAt;
  final String status;
  final bool isDeleted;
  final String uid;

  PublicCouponModel({
    required this.id,
    required this.title,
    required this.description,
    required this.code,
    required this.discountPercentage,
    required this.image,
    required this.redeemCount,
    required this.expiresAt,
    required this.status,
    required this.isDeleted,
    required this.uid,
  });

  factory PublicCouponModel.fromJson(Map<String, dynamic> json) {
    return PublicCouponModel(
      id: json['_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      discountPercentage: json['discountPercentage'] ?? 0,
      image: json['image']?.toString() ?? '',
      redeemCount: json['redeemCount'] ?? 0,
      expiresAt: json['expiresAt']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      isDeleted: json['isDeleted'] ?? false,
      uid: json['uid']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'description': description,
      'code': code,
      'discountPercentage': discountPercentage,
      'image': image,
      'redeemCount': redeemCount,
      'expiresAt': expiresAt,
      'status': status,
      'isDeleted': isDeleted,
      'uid': uid,
    };
  }
}
