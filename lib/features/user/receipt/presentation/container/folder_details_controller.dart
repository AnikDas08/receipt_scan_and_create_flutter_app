import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../camera/presentation/screens/details_screen.dart';
import '../../../home/presentation/controller/user_home_controller.dart';

class FolderDetailsController extends GetxController {
  final RxString folderName = ''.obs;
  final RxList<RecentArchive> allArchives = <RecentArchive>[].obs;
  final RxList<RecentArchive> filteredArchives = <RecentArchive>[].obs;
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Get folder name from arguments
    final arguments = Get.arguments;
    if (arguments is String) {
      folderName.value = arguments;
    }
    _loadArchives();
    debounce(searchQuery, (_) => _filterArchives(),
        time: const Duration(milliseconds: 300));
  }

  void _loadArchives() {
    isLoading.value = true;

    
    // Mock data - same as home controller but for folder details
    final mockArchives = [
      RecentArchive(
        title: "Receipt 1",
        date: "Created 12/02/2026",
        tag: "FOOD & DRINK",
        totalQty: 8,
        items: 5,
        amount: 12.40,
      ),
      RecentArchive(
        title: "Receipt 2",
        date: "Created 12/02/2026",
        tag: "GROCERY",
        totalQty: 12,
        items: 8,
        amount: 45.67,
      ),
      RecentArchive(
        title: "Receipt 3",
        date: "Created 11/02/2026",
        tag: "TRANSPORT",
        totalQty: 2,
        items: 2,
        amount: 8.50,
      ),
      RecentArchive(
        title: "Receipt 4",
        date: "Created 11/02/2026",
        tag: "SHOPPING",
        totalQty: 5,
        items: 3,
        amount: 123.99,
      ),
    ];
    
    allArchives.assignAll(mockArchives);
    filteredArchives.assignAll(mockArchives);
    isLoading.value = false;
  }

  void _filterArchives() {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) {
      filteredArchives.assignAll(allArchives);
    } else {
      filteredArchives.assignAll(allArchives.where(
            (a) =>
        a.title.toLowerCase().contains(q) ||
            a.tag.toLowerCase().contains(q) ||
            a.date.toLowerCase().contains(q),
      ));
    }
  }

  void onSearchChanged(String value) => searchQuery.value = value;

  void onArchiveTap(RecentArchive archive) {
    Get.to(() => ScannedDetailsScreen());
  }

  void onCameraTap() {}
  void onNotificationTap() {}
}
