import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../config/api/api_end_point.dart';
import '../../../../../services/api/api_service.dart';
import '../../../../common/nav_bar/home_nav_controller.dart';
import '../../../camera/presentation/screens/details_screen.dart';
import '../../data/models/public_coupon_model.dart';
import '../screen/viewall_curatedscreen.dart';

class CuratedOffer {
  final String id;
  final String category;
  final String categoryIcon;
  final Color categoryColor;
  final String title;
  final String description;
  final String validUntil;
  final PublicCouponModel? rawCoupon;

  CuratedOffer({
    this.id = '',
    this.category = '',
    this.categoryIcon = '',
    this.categoryColor = const Color(0xFF2196F3),
    required this.title,
    this.description = '',
    required this.validUntil,
    this.rawCoupon,
  });

  factory CuratedOffer.fromModel(PublicCouponModel model) {
    return CuratedOffer(
      id: model.id,
      title: model.title,
      description: model.description,
      validUntil: model.description.isNotEmpty
          ? model.description
          : (model.expiresAt.isNotEmpty
                ? 'Expires ${model.expiresAt.split("T").first}'
                : ''),
      rawCoupon: model,
    );
  }
}

class RecentArchive {
  final String id;
  final String title;
  final String date;
  final String tag;
  final int totalQty;
  final int items;
  final double amount;
  final Map<String, dynamic>? rawData;

  RecentArchive({
    this.id = '',
    required this.title,
    required this.date,
    this.tag = '',
    this.totalQty = 0,
    required this.items,
    required this.amount,
    this.rawData,
  });

  factory RecentArchive.fromJson(Map<String, dynamic> json) {
    final String title = json['title']?.toString() ?? 'Receipt';
    final String isoDate = json['createdAt']?.toString() ?? '';
    String formattedDate = 'Created N/A';
    if (isoDate.isNotEmpty) {
      try {
        final DateTime dt = DateTime.parse(isoDate).toLocal();
        final day = dt.day.toString().padLeft(2, '0');
        final month = dt.month.toString().padLeft(2, '0');
        final year = dt.year;
        formattedDate = 'Created $day/$month/$year';
      } catch (_) {
        formattedDate = 'Created ${isoDate.split("T").first}';
      }
    }

    final List<dynamic> lineItems =
        json['lineItems'] is List ? json['lineItems'] : [];
    final int itemLength = lineItems.length;

    final num total = json['total'] is num ? json['total'] : 0;

    return RecentArchive(
      id: json['_id']?.toString() ?? '',
      title: title,
      date: formattedDate,
      items: itemLength,
      amount: total.toDouble(),
      rawData: json,
    );
  }
}

class HomeController extends GetxController {
  bool isLoading = false;
  bool isCouponsLoading = false;
  bool isArchivesLoading = false;

  // Search controller
  late TextEditingController searchController;

  String userName = "Alex";
  String userImage = "assets/images/profile.png";
  double totalManaged = 2564.45;
  int receiptsThisWeek = 12;

  List<PublicCouponModel> publicCoupons = [];
  List<CuratedOffer> curatedOffers = [];
  List<CuratedOffer> filteredCuratedOffers = [];
  String couponSearchQuery = '';
  List<RecentArchive> recentArchives = [];

  List<CuratedOffer> get displayCuratedOffers {
    if (filteredCuratedOffers.isEmpty && couponSearchQuery.isEmpty) {
      return curatedOffers;
    }
    return filteredCuratedOffers;
  }

  Future<void> fetchRecentArchives() async {
    try {
      isArchivesLoading = true;
      update();

      var response = await ApiService.get(ApiEndPoint.receipts);
      if (response.statusCode == 200) {
        final Map<String, dynamic> bodyData = response.data;
        List<dynamic> list =
            bodyData['data'] is List ? bodyData['data'] : [];

        if (list.isEmpty) {
          final fallbackResponse = await ApiService.get('receipts');
          if (fallbackResponse.statusCode == 200) {
            final Map<String, dynamic> fbData = fallbackResponse.data;
            final List<dynamic> fallbackList =
                fbData['data'] is List ? fbData['data'] : [];
            if (fallbackList.isNotEmpty) {
              list = fallbackList;
            }
          }
        }

        recentArchives = list
            .map((e) => RecentArchive.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (e, s) {
      debugPrint('❌ fetchRecentArchives error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isArchivesLoading = false;
      update();
    }
  }

  Future<void> fetchPublicCoupons() async {
    try {
      isCouponsLoading = true;
      update();

      final response = await ApiService.get(ApiEndPoint.publicCoupons);
      if (response.statusCode == 200) {
        final Map<String, dynamic> bodyData = response.data;
        final List<dynamic> list =
            bodyData['data'] is List ? bodyData['data'] : [];
        publicCoupons = list.map((e) => PublicCouponModel.fromJson(e)).toList();

        if (publicCoupons.isNotEmpty) {
          curatedOffers = publicCoupons
              .map((c) => CuratedOffer.fromModel(c))
              .toList();
        } else {
          curatedOffers = [];
        }
        filterCuratedOffers(couponSearchQuery);
      }
    } catch (e, s) {
      debugPrint('❌ fetchPublicCoupons error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isCouponsLoading = false;
      update();
    }
  }

  void filterCuratedOffers(String query, {bool notify = true}) {
    couponSearchQuery = query;
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      filteredCuratedOffers = List<CuratedOffer>.from(curatedOffers);
    } else {
      filteredCuratedOffers = curatedOffers.where((offer) {
        final title = offer.title.toLowerCase();
        final desc = offer.description.toLowerCase();
        final cat = offer.category.toLowerCase();
        final code = offer.rawCoupon?.code.toLowerCase() ?? '';
        final discount =
            '${offer.rawCoupon?.discountPercentage ?? ''}%'.toLowerCase();

        return title.contains(q) ||
            desc.contains(q) ||
            cat.contains(q) ||
            code.contains(q) ||
            discount.contains(q);
      }).toList();
    }
    if (notify) {
      update();
    }
  }

  bool isProfileLoading = false;

  Future<void> fetchUserProfile() async {
    try {
      isProfileLoading = true;
      update();

      final response = await ApiService.get(ApiEndPoint.userProfile);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = response.data['data'] is Map
            ? response.data['data']
            : {};
        final firstName = data['firstName']?.toString() ?? '';
        final lastName = data['lastName']?.toString() ?? '';
        final fullName = '$firstName $lastName'.trim();

        if (fullName.isNotEmpty) {
          userName = fullName;
        }
        if (data['image'] != null && data['image'].toString().isNotEmpty) {
          userImage = data['image'].toString();
        }
      }
    } catch (e, s) {
      debugPrint('❌ fetchUserProfile error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isProfileLoading = false;
      update();
    }
  }

  void onNotificationTap() {
    // navigate to notification screen
  }

  void onViewAllOffers() {
    searchController.clear();
    filterCuratedOffers('', notify: false);
    Get.to(() => const ViewAllCuratedScreen());
  }

  void onCameraTap() {
    Get.find<HomeNavController>().changeIndex(1);
  }

  void onArchiveTap(RecentArchive archive) {
    Get.to(
      () => const ScannedDetailsScreen(),
      arguments: {
        'id': archive.id,
        'receipt': archive.rawData,
      },
    );
  }

  bool isOverviewLoading = false;

  Future<void> fetchUserOverview() async {
    try {
      isOverviewLoading = true;
      update();

      final response = await ApiService.get(ApiEndPoint.userOverview);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = response.data['data'] is Map
            ? Map<String, dynamic>.from(response.data['data'])
            : {};

        final int receiptsCount =
            int.tryParse(data['totalReceipts']?.toString() ?? '0') ?? 0;
        final double amountCount =
            double.tryParse(data['totalAmount']?.toString() ?? '0') ?? 0.0;

        totalManaged = amountCount;
        receiptsThisWeek = receiptsCount;
      }
    } catch (e, s) {
      debugPrint('❌ fetchUserOverview error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isOverviewLoading = false;
      update();
    }
  }

  @override
  void onInit() {
    super.onInit();
    searchController = TextEditingController();
    fetchUserProfile();
    fetchUserOverview();
    fetchPublicCoupons();
    fetchRecentArchives();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
