import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../../../config/api/api_end_point.dart';
import '../../../../../../services/api/api_service.dart';

enum ActivityStatus { sent, draft, pending }

class RecentActivityModel {
  final String id;
  final String date;
  final double amount;
  final ActivityStatus status;
  final Map<String, dynamic>? rawData;

  RecentActivityModel({
    required this.id,
    required this.date,
    required this.amount,
    required this.status,
    this.rawData,
  });
}

class MerchantHomeController extends GetxController {
  String userName = "Global Merchant";
  String userLogoUrl = "";
  String userImage = "assets/images/profile.png";
  bool isLoadingProfile = false;
  bool isLoadingOverview = false;
  bool isLoadingRecentActivities = false;

  // Performance overview
  int totalReceiptsSentCount = 0;
  double totalAmountSold = 0.0;
  int totalCustomers = 0;
  int newCustomers = 0;

  // Recent activity list
  final List<RecentActivityModel> recentActivities = [];

  @override
  void onInit() {
    super.onInit();
    fetchMerchantProfile();
    fetchMerchantOverview();
    fetchRecentActivities();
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

  Future<void> fetchMerchantOverview() async {
    try {
      isLoadingOverview = true;
      update();

      final response = await ApiService.get(ApiEndPoint.merchantOverview);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = response.data['data'] is Map
            ? Map<String, dynamic>.from(response.data['data'])
            : {};

        totalReceiptsSentCount =
            int.tryParse(data['totalReceiptsSent']?.toString() ?? '0') ?? 0;
        totalAmountSold =
            double.tryParse(data['totalAmountSold']?.toString() ?? '0') ?? 0.0;
        totalCustomers =
            int.tryParse(data['totalCustomers']?.toString() ?? '0') ?? 0;
        newCustomers =
            int.tryParse(data['newCustomers']?.toString() ?? '0') ?? 0;
      }
    } catch (e, s) {
      debugPrint('❌ fetchMerchantOverview error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isLoadingOverview = false;
      update();
    }
  }

  Future<void> fetchRecentActivities() async {
    try {
      isLoadingRecentActivities = true;
      update();

      final response = await ApiService.get(ApiEndPoint.receipts);
      if (response.statusCode == 200) {
        final dataList = response.data['data'];
        if (dataList is List) {
          recentActivities.clear();
          for (var item in dataList) {
            if (item is Map) {
              final map = Map<String, dynamic>.from(item);

              final String uid =
                  map['uid']?.toString() ?? map['_id']?.toString() ?? '';
              final double total =
                  double.tryParse(map['total']?.toString() ?? '0') ?? 0.0;

              final String rawStatus =
                  map['status']?.toString().toLowerCase() ?? 'sent';
              final String createdAt = map['createdAt']?.toString() ?? '';

              ActivityStatus activityStatus;
              if (rawStatus == 'sent') {
                activityStatus = ActivityStatus.sent;
              } else if (rawStatus == 'draft') {
                activityStatus = ActivityStatus.draft;
              } else {
                activityStatus = ActivityStatus.pending;
              }

              String formattedDate = createdAt;
              if (createdAt.isNotEmpty) {
                try {
                  final dateTime = DateTime.parse(createdAt).toLocal();
                  final formattedDateStr =
                      DateFormat('MMM dd, yyyy · h:mm a').format(dateTime);
                  formattedDate = 'Created $formattedDateStr';
                } catch (_) {
                  formattedDate = 'Created $createdAt';
                }
              }

              recentActivities.add(
                RecentActivityModel(
                  id: uid,
                  date: formattedDate,
                  amount: total,
                  status: activityStatus,
                  rawData: map,
                ),
              );
            }
          }
        }
      }
    } catch (e, s) {
      debugPrint('❌ fetchRecentActivities error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isLoadingRecentActivities = false;
      update();
    }
  }

  void onCreateReceipt() {}

  void onCreateOffer() {}

  void onViewAll() {}
}