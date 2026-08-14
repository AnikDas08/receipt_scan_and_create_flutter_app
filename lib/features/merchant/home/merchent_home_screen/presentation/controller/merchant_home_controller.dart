import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../../config/api/api_end_point.dart';
import '../../../../../../services/api/api_service.dart';

enum ActivityStatus { sent, draft, pending }

class RecentActivityModel {
  final String id;
  final String date;
  final double amount;
  final ActivityStatus status;

  RecentActivityModel({
    required this.id,
    required this.date,
    required this.amount,
    required this.status,
  });
}

class MerchantHomeController extends GetxController {
  String userName = "Global Merchant";
  String userLogoUrl = "";
  String userImage = "assets/images/profile.png";
  bool isLoadingProfile = false;

  // Performance overview
  double totalReceiptsSent = 12450.00;
  int totalCustomers = 148;
  int newCustomers = 12;

  // Recent activity list
  final List<RecentActivityModel> recentActivities = [
    RecentActivityModel(
      id: '#TRX-99021-X',
      date: 'Created Oct 24, 2023 · 2:45 PM',
      amount: 1240.00,
      status: ActivityStatus.sent,
    ),
    RecentActivityModel(
      id: '#TRX-99021-X',
      date: 'Created Oct 24, 2023 · 2:45 PM',
      amount: 1240.00,
      status: ActivityStatus.sent,
    ),
    RecentActivityModel(
      id: '#TRX-99021-X',
      date: 'Created Oct 24, 2023 · 2:45 PM',
      amount: 1240.00,
      status: ActivityStatus.draft,
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    fetchMerchantProfile();
  }

  Future<void> fetchMerchantProfile() async {
    try {
      isLoadingProfile = true;
      update();

      final response = await ApiService.get(ApiEndPoint.userProfile);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = response.data['data'] is Map
            ? response.data['data']
            : {};

        final String first = data['firstName']?.toString() ?? '';
        final String last = data['lastName']?.toString() ?? '';
        final String fullName = '$first $last'.trim();

        if (fullName.isNotEmpty) {
          userName = fullName;
        }

        String logo = '';
        if (data['roleRef'] is Map && data['roleRef']['logo'] != null) {
          logo = data['roleRef']['logo']?.toString() ?? '';
        }
        if (logo.isEmpty && data['image'] != null) {
          logo = data['image']?.toString() ?? '';
        }
        userLogoUrl = logo;
      }
    } catch (e, s) {
      debugPrint('❌ fetchMerchantProfile error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isLoadingProfile = false;
      update();
    }
  }

  void onCreateReceipt() {
    // TODO: navigate to create receipt
  }

  void onCreateOffer() {
    // TODO: navigate to create offer
  }

  void onViewAll() {
    // TODO: navigate to all activity
  }
}