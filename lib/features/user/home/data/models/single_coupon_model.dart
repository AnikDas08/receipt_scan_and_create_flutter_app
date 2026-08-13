class RoleRefModel {
  final String id;
  final String businessName;
  final String businessType;
  final String businessDescription;
  final String logo;
  final String tradeLicense;
  final String address;

  RoleRefModel({
    required this.id,
    required this.businessName,
    required this.businessType,
    required this.businessDescription,
    required this.logo,
    required this.tradeLicense,
    required this.address,
  });

  factory RoleRefModel.fromJson(Map<String, dynamic> json) {
    return RoleRefModel(
      id: json['_id']?.toString() ?? '',
      businessName: json['businessName']?.toString() ?? '',
      businessType: json['businessType']?.toString() ?? '',
      businessDescription: json['businessDescription']?.toString() ?? '',
      logo: json['logo']?.toString() ?? '',
      tradeLicense: json['tradeLicense']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
    );
  }
}

class CreatedByModel {
  final String id;
  final String firstName;
  final String lastName;
  final String role;
  final String email;
  final String image;
  final RoleRefModel? roleRef;

  CreatedByModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.role,
    required this.email,
    required this.image,
    this.roleRef,
  });

  factory CreatedByModel.fromJson(Map<String, dynamic> json) {
    return CreatedByModel(
      id: json['_id']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      roleRef: json['roleRef'] is Map<String, dynamic>
          ? RoleRefModel.fromJson(json['roleRef'])
          : null,
    );
  }
}

class SingleCouponDetailModel {
  final String id;
  final String title;
  final String description;
  final String code;
  final num discountPercentage;
  final String image;
  final int redeemCount;
  final String expiresAt;
  final String status;
  final CreatedByModel? createdBy;
  final bool isDeleted;
  final String uid;

  SingleCouponDetailModel({
    required this.id,
    required this.title,
    required this.description,
    required this.code,
    required this.discountPercentage,
    required this.image,
    required this.redeemCount,
    required this.expiresAt,
    required this.status,
    this.createdBy,
    required this.isDeleted,
    required this.uid,
  });

  factory SingleCouponDetailModel.fromJson(Map<String, dynamic> json) {
    return SingleCouponDetailModel(
      id: json['_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      discountPercentage: json['discountPercentage'] ?? 0,
      image: json['image']?.toString() ?? '',
      redeemCount: json['redeemCount'] ?? 0,
      expiresAt: json['expiresAt']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      createdBy: json['createdBy'] is Map<String, dynamic>
          ? CreatedByModel.fromJson(json['createdBy'])
          : null,
      isDeleted: json['isDeleted'] ?? false,
      uid: json['uid']?.toString() ?? '',
    );
  }

  String get daysLeftText {
    if (expiresAt.isEmpty) return 'Active';
    try {
      final expiryDate = DateTime.parse(expiresAt);
      final difference = expiryDate.difference(DateTime.now()).inDays;
      if (difference < 0) return 'Expired';
      if (difference == 0) return 'Ends Today';
      return 'Ends in $difference Days';
    } catch (_) {
      return 'Active';
    }
  }

  String get formattedExpiryDate {
    if (expiresAt.isEmpty) return 'N/A';
    try {
      final dt = DateTime.parse(expiresAt);
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
    } catch (_) {
      return expiresAt.split('T').first;
    }
  }
}
