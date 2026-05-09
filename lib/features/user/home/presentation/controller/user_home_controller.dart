import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../common/nav_bar/home_nav_controller.dart';
import '../../../camera/presentation/screens/details_screen.dart';
import '../screen/viewall_curatedscreen.dart';

class CuratedOffer {
  final String category;
  final String categoryIcon;
  final Color categoryColor;
  final String title;
  final String validUntil;

  CuratedOffer({
    required this.category,
    required this.categoryIcon,
    required this.categoryColor,
    required this.title,
    required this.validUntil,
  });
}

class RecentArchive {
  final String title;
  final String date;
  final String tag;
  final int totalQty;
  final int items;
  final double amount;

  RecentArchive({
    required this.title,
    required this.date,
    required this.tag,
    required this.totalQty,
    required this.items,
    required this.amount,
  });
}

class HomeController extends GetxController {
  bool isLoading = false;
  
  // Search controller
  late TextEditingController searchController;

  String userName = "Alex";
  String userImage = "assets/images/profile_image.png";
  double totalManaged = 2564.45;
  int receiptsThisWeek = 12;

  List<CuratedOffer> curatedOffers = [
    CuratedOffer(
      category: "Groceries",
      categoryIcon: "🛍️",
      categoryColor: const Color(0xFFE91E8C),
      title: "10% OFF at Whole Foods",
      validUntil: "Valid until November 28",
    ),
    CuratedOffer(
      category: "Dining",
      categoryIcon: "🍴",
      categoryColor: const Color(0xFF2196F3),
      title: "10% OFF at Whole Foods",
      validUntil: "Valid until November 28",
    ),
    CuratedOffer(
      category: "Groceries",
      categoryIcon: "🛍️",
      categoryColor: const Color(0xFFE91E8C),
      title: "15% OFF at Trader Joe's",
      validUntil: "Valid until December 10",
    ),
  ];

  List<RecentArchive> recentArchives = [
    RecentArchive(
      title: "Receipt 1",
      date: "Created 12/02/2026",
      tag: "FOOD & DRINK",
      totalQty: 8,
      items: 5,
      amount: 12.40,
    ),
    RecentArchive(
      title: "Receipt 1",
      date: "Created 12/02/2026",
      tag: "FOOD & DRINK",
      totalQty: 8,
      items: 5,
      amount: 12.40,
    ),
    RecentArchive(
      title: "Receipt 1",
      date: "Created 12/02/2026",
      tag: "FOOD & DRINK",
      totalQty: 8,
      items: 5,
      amount: 12.40,
    ),
    RecentArchive(
      title: "Receipt 1",
      date: "Created 12/02/2026",
      tag: "FOOD & DRINK",
      totalQty: 8,
      items: 5,
      amount: 12.40,
    ),
  ];

  void onNotificationTap() {
    // navigate to notification screen
  }

  void onViewAllOffers() {
    Get.to(() => const ViewAllCuratedScreen());
  }

  void onCameraTap() {
    Get.find<HomeNavController>().changeIndex(1);
  }

  void onArchiveTap(RecentArchive archive) {
    Get.to(() => ScannedDetailsScreen());
  }

  @override
  void onInit() {
    super.onInit();
    searchController = TextEditingController();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}