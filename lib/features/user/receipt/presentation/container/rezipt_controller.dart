import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/config/api/api_end_point.dart';
import 'package:rizipt_receipt_app/features/user/receipt/presentation/screen/foulder_details_screen.dart';
import 'package:rizipt_receipt_app/services/api/api_service.dart';

// ── Models ─────────────────────────────────────────────────────────────────

class FolderItem {
  final String id;
  final String name;
  final String createdDate;
  final Map<String, dynamic>? rawData;

  FolderItem({
    required this.id,
    required this.name,
    required this.createdDate,
    this.rawData,
  });

  factory FolderItem.fromJson(Map<String, dynamic> json) {
    final String id = json['_id']?.toString() ?? '';
    final String name = json['name']?.toString() ?? 'Untitled Folder';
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

    return FolderItem(
      id: id,
      name: name,
      createdDate: formattedDate,
      rawData: json,
    );
  }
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
    fetchFolders();
    debounce(searchQuery, (_) => _filterFolders(),
        time: const Duration(milliseconds: 300));
  }

  Future<void> fetchFolders() async {
    try {
      isLoading.value = true;
      final response = await ApiService.get(ApiEndPoint.myFolders);
      if (response.statusCode == 200) {
        final List<dynamic> list =
            response.data['data'] is List ? response.data['data'] : [];

        final folders = list
            .map((e) => FolderItem.fromJson(Map<String, dynamic>.from(e)))
            .toList();

        allFolders.assignAll(folders);
        _filterFolders();
      }
    } catch (e, s) {
      debugPrint('❌ fetchFolders error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isLoading.value = false;
    }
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
    Get.to(
      () => const FoulderDetailsScreen(),
      arguments: {
        'id': folder.id,
        'name': folder.name,
      },
    );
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
