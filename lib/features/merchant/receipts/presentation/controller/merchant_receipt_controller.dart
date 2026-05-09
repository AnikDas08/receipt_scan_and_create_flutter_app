import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/features/merchant/home/merchent_home_screen/presentation/controller/merchant_home_controller.dart';

enum ReceiptTab { all, sent, draft }

class MerchantReceiptController extends GetxController {
  final TextEditingController searchController = TextEditingController();

  final Rx<ReceiptTab> selectedTab = ReceiptTab.all.obs;
  final RxString searchQuery = ''.obs;

  // Summary
  final double totalSales = 42890.00;
  final int totalDays = 30;

  // Full list — replace with API data
  final List<RecentActivityModel> _allItems = [
    RecentActivityModel(id: '#TRX-99021-X', date: 'Created Oct 24, 2023 · 2:45 PM', amount: 1240.00, status: ActivityStatus.sent),
    RecentActivityModel(id: '#TRX-99021-X', date: 'Created Oct 24, 2023 · 2:45 PM', amount: 1240.00, status: ActivityStatus.draft),
    RecentActivityModel(id: '#TRX-99021-X', date: 'Created Oct 24, 2023 · 2:45 PM', amount: 1240.00, status: ActivityStatus.sent),
    RecentActivityModel(id: '#TRX-99021-X', date: 'Created Oct 24, 2023 · 2:45 PM', amount: 1240.00, status: ActivityStatus.draft),
    RecentActivityModel(id: '#TRX-99021-X', date: 'Created Oct 24, 2023 · 2:45 PM', amount: 1240.00, status: ActivityStatus.sent),
    RecentActivityModel(id: '#TRX-99021-X', date: 'Created Oct 24, 2023 · 2:45 PM', amount: 1240.00, status: ActivityStatus.draft),
  ];

  List<RecentActivityModel> get filteredItems {
    List<RecentActivityModel> result;
    switch (selectedTab.value) {
      case ReceiptTab.sent:
        result = _allItems.where((i) => i.status == ActivityStatus.sent).toList();
        break;
      case ReceiptTab.draft:
        result = _allItems.where((i) => i.status == ActivityStatus.draft).toList();
        break;
      case ReceiptTab.all:
      default:
        result = List.from(_allItems);
    }
    if (searchQuery.value.isNotEmpty) {
      result = result
          .where((i) => i.id.toLowerCase().contains(searchQuery.value.toLowerCase()))
          .toList();
    }
    return result;
  }

  void selectTab(ReceiptTab tab) => selectedTab.value = tab;

  void onSearchChanged(String query) => searchQuery.value = query;

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}