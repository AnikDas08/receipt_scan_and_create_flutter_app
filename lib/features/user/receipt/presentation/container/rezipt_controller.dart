import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/features/user/receipt/presentation/screen/foulder_details_screen.dart';

// ── Models ─────────────────────────────────────────────────────────────────

class FolderItem {
  final String id;
  final String name;
  final String createdDate;

  FolderItem({
    required this.id,
    required this.name,
    required this.createdDate,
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

// ── Receipt / Folder List Controller ──────────────────────────────────────

class ReceiptController extends GetxController {
  final RxList<FolderItem> allFolders = <FolderItem>[].obs;
  final RxList<FolderItem> filteredFolders = <FolderItem>[].obs;
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = false.obs;

  List<RecentArchive> recentArchive = [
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

  @override
  void onInit() {
    super.onInit();
    _loadFolders();
    debounce(searchQuery, (_) => _filterFolders(),
        time: const Duration(milliseconds: 300));
  }

  void _loadFolders() {
    isLoading.value = true;
    final mock = List.generate(
      10,
          (i) => FolderItem(
        id: 'folder_$i',
        name: 'Starbucks',
        createdDate: 'Created 12-02-2026',
      ),
    );
    allFolders.assignAll(mock);
    filteredFolders.assignAll(mock);
    isLoading.value = false;
  }

  void _filterFolders() {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) {
      filteredFolders.assignAll(allFolders);
    } else {
      filteredFolders.assignAll(allFolders.where(
            (f) =>
        f.name.toLowerCase().contains(q) ||
            f.createdDate.toLowerCase().contains(q),
      ));
    }
  }

  void onSearchChanged(String value) => searchQuery.value = value;

  void onFolderTap(FolderItem folder) {
    Get.to(() => FoulderDetailsScreen(), arguments: folder.name);
  }

  void onCameraTap() {}
  void onNotificationTap() {}
  
  void onArchiveTap(RecentArchive archive) {
    // Navigate to archive details or perform action
    // Get.toNamed('/archive-details', arguments: archive);
  }

  void addFolder(FolderItem folder) {
    allFolders.add(folder);
    _filterFolders();
  }

  void removeFolder(String id) {
    allFolders.removeWhere((f) => f.id == id);
    _filterFolders();
  }
}

// ── Folder Detail Controller ───────────────────────────────────────────────


// ── Folder Detail Screen (placeholder import anchor) ──────────────────────
// This class is defined in folder_detail_screen.dart — imported here
// so ReceiptController can reference it directly.
