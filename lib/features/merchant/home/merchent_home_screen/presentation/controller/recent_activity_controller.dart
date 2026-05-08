import 'package:get/get.dart';
import 'package:rizipt_receipt_app/features/merchant/home/merchent_home_screen/presentation/controller/merchant_home_controller.dart';

enum ActivityTab { all, sent, draft }

class RecentActivityController extends GetxController {
  final Rx<ActivityTab> selectedTab = ActivityTab.all.obs;
  final RxString searchQuery = ''.obs;

  // Full list — replace with API data
  final List<RecentActivityModel> _allItems = [
    RecentActivityModel(id: '#TRX-99021-X', date: 'Created Oct 24, 2023 · 2:45 PM', amount: 1240.00, status: ActivityStatus.sent),
    RecentActivityModel(id: '#TRX-99021-X', date: 'Created Oct 24, 2023 · 2:45 PM', amount: 1240.00, status: ActivityStatus.draft),
    RecentActivityModel(id: '#TRX-99021-X', date: 'Created Oct 24, 2023 · 2:45 PM', amount: 1240.00, status: ActivityStatus.sent),
    RecentActivityModel(id: '#TRX-99021-X', date: 'Created Oct 24, 2023 · 2:45 PM', amount: 1240.00, status: ActivityStatus.draft),
    RecentActivityModel(id: '#TRX-99021-X', date: 'Created Oct 24, 2023 · 2:45 PM', amount: 1240.00, status: ActivityStatus.sent),
    RecentActivityModel(id: '#TRX-99021-X', date: 'Created Oct 24, 2023 · 2:45 PM', amount: 1240.00, status: ActivityStatus.draft),
    RecentActivityModel(id: '#TRX-99021-X', date: 'Created Oct 24, 2023 · 2:45 PM', amount: 1240.00, status: ActivityStatus.sent),
    RecentActivityModel(id: '#TRX-99021-X', date: 'Created Oct 24, 2023 · 2:45 PM', amount: 1240.00, status: ActivityStatus.draft),
  ];

  // Filtered list based on tab + search
  List<RecentActivityModel> get filteredItems {
    List<RecentActivityModel> result;

    switch (selectedTab.value) {
      case ActivityTab.sent:
        result = _allItems.where((i) => i.status == ActivityStatus.sent).toList();
        break;
      case ActivityTab.draft:
        result = _allItems.where((i) => i.status == ActivityStatus.draft).toList();
        break;
      case ActivityTab.all:
      default:
        result = List.from(_allItems);
        break;
    }

    if (searchQuery.value.isNotEmpty) {
      result = result
          .where((i) => i.id.toLowerCase().contains(searchQuery.value.toLowerCase()))
          .toList();
    }

    return result;
  }

  void selectTab(ActivityTab tab) {
    selectedTab.value = tab;
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
  }
}