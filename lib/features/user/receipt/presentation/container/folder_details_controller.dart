import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/config/api/api_end_point.dart';
import 'package:rizipt_receipt_app/services/api/api_service.dart';
import '../../../camera/presentation/screens/details_screen.dart';
import '../../../home/presentation/controller/user_home_controller.dart';

class FolderDetailsController extends GetxController {
  final RxString folderId = ''.obs;
  final RxString folderName = ''.obs;
  final RxList<RecentArchive> allArchives = <RecentArchive>[].obs;
  final RxList<RecentArchive> filteredArchives = <RecentArchive>[].obs;
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Get folder id and name from arguments
    final arguments = Get.arguments;
    if (arguments is Map) {
      folderId.value = arguments['id']?.toString() ?? '';
      folderName.value = arguments['name']?.toString() ?? '';
    } else if (arguments is String) {
      folderName.value = arguments;
    }

    fetchReceiptsByFolder();

    debounce(searchQuery, (_) => _filterArchives(),
        time: const Duration(milliseconds: 300));
  }

  Future<void> fetchReceiptsByFolder() async {
    try {
      isLoading.value = true;
      final String url = folderId.value.isNotEmpty
          ? '${ApiEndPoint.receipts}?folder=${folderId.value}'
          : ApiEndPoint.receipts;

      final response = await ApiService.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> list =
            response.data['data'] is List ? response.data['data'] : [];

        final archives = list
            .map((e) => RecentArchive.fromJson(Map<String, dynamic>.from(e)))
            .toList();

        allArchives.assignAll(archives);
        _filterArchives();
      }
    } catch (e, s) {
      debugPrint('❌ fetchReceiptsByFolder error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isLoading.value = false;
    }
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
    if (archive.rawData != null) {
      Get.to(
        () => const ScannedDetailsScreen(),
        arguments: {
          'receipt': archive.rawData,
          'receiptImageUrl': archive.rawData?['image']?.toString() ?? '',
          'merchantName': (archive.rawData?['merchant'] is Map)
              ? (archive.rawData?['merchant']['businessName']?.toString() ??
                  archive.title)
              : archive.title,
        },
      );
    } else {
      Get.to(() => const ScannedDetailsScreen());
    }
  }

  void onCameraTap() {}
  void onNotificationTap() {}
}
