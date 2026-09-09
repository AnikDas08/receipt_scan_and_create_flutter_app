import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/config/api/api_end_point.dart';
import 'package:rizipt_receipt_app/features/user/receipt/presentation/screen/foulder_details_screen.dart';
import 'package:rizipt_receipt_app/services/api/api_service.dart';
import 'package:rizipt_receipt_app/utils/app_snackbar.dart';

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

  Future<void> confirmAndDeleteFolder(FolderItem folder) async {
    final confirmed = await Get.dialog<bool>(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        backgroundColor: Colors.white,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56.r,
                height: 56.r,
                decoration: const BoxDecoration(
                  color: Color(0xFFFEE2E2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.delete_forever_rounded,
                  color: const Color(0xFFDC2626),
                  size: 30.sp,
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'Delete Folder',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E293B),
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Are you sure you want to delete "${folder.name}"? This action cannot be undone.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: const Color(0xFF64748B),
                  height: 1.4,
                ),
              ),
              SizedBox(height: 24.h),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(result: false),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Get.back(result: true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDC2626),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                      ),
                      child: Text(
                        'Delete',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );

    if (confirmed == true) {
      await Future.delayed(const Duration(milliseconds: 100));
      await deleteFolder(folder.id);
    }
  }

  Future<void> deleteFolder(String folderId) async {
    final String cleanId = folderId.replaceAll('#', '').trim();
    if (cleanId.isEmpty) return;

    try {
      debugPrint('🚀 Deleting folder: folders/$cleanId');
      final response = await ApiService.delete('folders/$cleanId');

      final statusCode = response.statusCode ?? 0;
      if (statusCode >= 200 && statusCode < 300) {
        removeFolder(cleanId);
        AppSnackbar.success(
          title: 'Deleted',
          message: response.message.isNotEmpty
              ? response.message
              : 'Folder deleted successfully!',
        );
      } else {
        AppSnackbar.error(
          title: 'Delete Failed',
          message: response.message.isNotEmpty
              ? response.message
              : 'Failed to delete folder.',
        );
      }
    } catch (e, s) {
      debugPrint('❌ deleteFolder error: $e');
      debugPrintStack(stackTrace: s);
      AppSnackbar.error(
        title: 'Error',
        message: 'An error occurred while deleting the folder.',
      );
    }
  }
}

// ── Folder Detail Controller ───────────────────────────────────────────────


// ── Folder Detail Screen (placeholder import anchor) ──────────────────────
// This class is defined in folder_detail_screen.dart — imported here
// so ReceiptController can reference it directly.
