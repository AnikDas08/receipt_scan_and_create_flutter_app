import 'package:get/get.dart';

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
  String userImage = "assets/images/profile_image.png";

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