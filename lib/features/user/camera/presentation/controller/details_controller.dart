import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/config/api/api_end_point.dart';
import 'package:rizipt_receipt_app/features/user/receipt/presentation/container/rezipt_controller.dart' hide RecentArchive;
import 'package:rizipt_receipt_app/services/api/api_service.dart';
import 'package:rizipt_receipt_app/services/ocr/receipt_ocr_service.dart';
import 'package:rizipt_receipt_app/utils/app_snackbar.dart';
import '../../../../common/nav_bar/home_nav_controller.dart';
import '../../../../common/nav_bar/nav_bar.dart';
import '../../../receipt/presentation/container/folder_details_controller.dart';
import '../../../home/presentation/controller/user_home_controller.dart';
import '../widget/save_receipt_dialog.dart';
import '../widget/edit_items_bottom_sheet.dart';

/// Model representing a single purchase line item
class PurchaseItem {
  final String name;
  final String description;
  final double amount;
  final int quantity;

  PurchaseItem({
    required this.name,
    required this.description,
    required this.amount,
    required this.quantity,
  });

  factory PurchaseItem.fromJson(Map<String, dynamic> json) {
    return PurchaseItem(
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      amount: (json['price'] != null)
          ? (json['price'] as num).toDouble()
          : ((json['amount'] as num?)?.toDouble() ?? 0.0),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'amount': amount,
    'quantity': quantity,
  };
}

class ScannedDetailsController extends GetxController {
  // ── Observable state ──────────────────────────────────────────────────────

  final receiptId = ''.obs;
  final receiptTitle = ''.obs;
  final receiptUid = ''.obs;
  final receiptImageUrl = ''.obs;

  final merchantName = ''.obs;
  final merchantAddress = ''.obs;
  final merchantPhone = ''.obs;
  final merchantCategory = 'RETAIL'.obs;
  final folderName = ''.obs;

  final reference = ''.obs;
  final date = ''.obs;

  final items = <PurchaseItem>[].obs;

  final subtotal = 0.0.obs;
  final taxPercentage = 0.0.obs;
  final taxAmount = 0.0.obs;
  final totalPaid = 0.0.obs;

  final isLoading = false.obs;
  final isExtractingAi = false.obs;
  final isSaved = false.obs;
  final isSaving = false.obs;
  final isDeleting = false.obs;

  late final TextEditingController receiptTitleController;
  late final TextEditingController folderNameController;

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    receiptTitleController = TextEditingController();
    folderNameController = TextEditingController();
    _loadFromArguments();
  }

  @override
  void onClose() {
    receiptTitleController.dispose();
    folderNameController.dispose();
    super.onClose();
  }

  // ── Data Loading & API Fetch ──────────────────────────────────────────────

  void _resetState() {
    receiptId.value = '';
    receiptTitle.value = '';
    receiptUid.value = '';
    receiptImageUrl.value = '';
    merchantName.value = '';
    merchantAddress.value = '';
    merchantPhone.value = '';
    merchantCategory.value = 'RETAIL';
    folderName.value = '';
    reference.value = '';
    date.value = '';
    items.clear();
    subtotal.value = 0.0;
    taxPercentage.value = 0.0;
    taxAmount.value = 0.0;
    totalPaid.value = 0.0;
    isSaved.value = false;
    isSaving.value = false;
    isDeleting.value = false;
    receiptTitleController.text = '';
    folderNameController.text = '';
  }

  void _loadFromArguments() {
    _resetState();
    final args = Get.arguments;
    if (args == null) return;

    if (args is Map<String, dynamic>) {
      // 1. If receipt map is passed directly, populate immediately
      if (args['receipt'] is Map) {
        _populateFromData(Map<String, dynamic>.from(args['receipt']));
      }

      // 2. If an ID is provided, fetch latest from receipts/single/:id
      final id = args['id']?.toString() ??
          (args['receipt'] is Map ? args['receipt']['_id']?.toString() : null);

      if (id != null && id.isNotEmpty) {
        receiptId.value = id;
        fetchReceiptDetails(id);
      }

      // 3. Newly scanned image from Camera / Gallery
      if (args['receiptImageUrl'] != null) {
        receiptImageUrl.value = args['receiptImageUrl'] as String;

        // If newly scanned (no existing ID or receipt object), run OCR + AI extraction
        if (id == null && args['receipt'] == null) {
          extractWithOcrAndAi(receiptImageUrl.value);
        }
      }

      // Folder name from arguments
      if (args['folder'] is Map) {
        folderName.value = (args['folder'] as Map)['name']?.toString() ?? '';
      } else if (args['folder'] is String) {
        folderName.value = args['folder'].toString();
      } else if (args['folderName'] != null) {
        folderName.value = args['folderName'].toString();
      }
      if (folderName.value.isNotEmpty) {
        folderNameController.text = folderName.value;
      }

      // Fallback direct fields
      if (args['merchantName'] != null && merchantName.isEmpty) {
        merchantName.value = args['merchantName'] as String;
      }
      if (args['category'] != null && merchantCategory.value == 'RETAIL') {
        merchantCategory.value = args['category'] as String;
      }
      if (args['date'] != null && date.isEmpty) {
        date.value = args['date'] as String;
      }
      if (args['reference'] != null && reference.isEmpty) {
        reference.value = args['reference'] as String;
      }
      if (args['items'] != null && items.isEmpty) {
        final rawList = args['items'] as List<dynamic>;
        items.assignAll(
          rawList.map((e) => PurchaseItem.fromJson(e as Map<String, dynamic>)),
        );
      }
    } else if (args is String && args.isNotEmpty) {
      // Direct string ID
      receiptId.value = args;
      fetchReceiptDetails(args);
    }
  }

  void reloadFromArguments() {
    final args = Get.arguments;
    if (args is Map && args['receiptImageUrl'] != null) {
      final newUrl = args['receiptImageUrl'].toString();
      if (newUrl.isNotEmpty && newUrl != receiptImageUrl.value) {
        _loadFromArguments();
      }
    }
  }

  /// Extracts text using Google ML Kit and calls receipts/ocr-ai-extraction
  Future<void> extractWithOcrAndAi(String imagePath) async {
    try {
      isExtractingAi.value = true;
      isLoading.value = true;

      final Map<String, dynamic>? aiData =
          await ReceiptOcrService.scanAndExtractWithAi(imagePath);

      if (aiData != null && aiData.isNotEmpty) {
        _populateFromData(aiData);
      } else {
        AppSnackbar.error(
          title: 'Notice',
          message: 'AI could not parse receipt details. You can enter them manually.',
        );
      }
    } catch (e, s) {
      debugPrint('❌ extractWithOcrAndAi error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isExtractingAi.value = false;
      isLoading.value = false;
    }
  }

  /// Fetches single receipt details from API: receipts/single/:id
  Future<void> fetchReceiptDetails(String id) async {
    try {
      isLoading.value = true;
      final response = await ApiService.get('${ApiEndPoint.singleReceipt}$id');
      if (response.statusCode == 200) {
        final Map<String, dynamic> bodyData =
            response.data['data'] is Map ? response.data['data'] : {};
        _populateFromData(bodyData);
      }
    } catch (e, s) {
      debugPrint('❌ fetchReceiptDetails error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isLoading.value = false;
    }
  }

  void _populateFromData(Map<String, dynamic> data) {
    if (data['_id'] != null) {
      receiptId.value = data['_id'].toString();
    }
    if (data['title'] != null && data['title'].toString().isNotEmpty) {
      receiptTitle.value = data['title'].toString();
    }
    if (data['uid'] != null && data['uid'].toString().isNotEmpty) {
      receiptUid.value = data['uid'].toString();
    }

    // Image (if provided by API, otherwise preserve existing captured image)
    final img = data['image']?.toString() ?? '';
    if (img.isNotEmpty) {
      receiptImageUrl.value = img;
    }

    // Merchant Info
    if (data['merchant'] is Map) {
      final m = data['merchant'] as Map<String, dynamic>;
      merchantName.value = m['businessName']?.toString() ?? '';
      merchantAddress.value = m['address']?.toString() ?? '';
      merchantPhone.value = m['phone']?.toString() ?? '';
    } else if (data['merchant'] is String) {
      merchantName.value = data['merchant'].toString();
    }

    if (receiptTitle.value.isEmpty && merchantName.value.isNotEmpty) {
      receiptTitle.value = '${merchantName.value} Receipt';
    }
    if (receiptTitleController.text.trim().isEmpty &&
        receiptTitle.value.isNotEmpty) {
      receiptTitleController.text = receiptTitle.value;
    }

    // Category
    final cat = data['category']?.toString() ?? '';
    if (cat.isNotEmpty) {
      merchantCategory.value = cat;
    }

    // Folder Name from API or receipt data
    if (data['folder'] is Map) {
      folderName.value = (data['folder'] as Map)['name']?.toString() ?? '';
    } else if (data['folder'] is String) {
      folderName.value = data['folder'].toString();
    } else if (data['folderName'] != null) {
      folderName.value = data['folderName'].toString();
    }
    if (folderName.value.isNotEmpty) {
      folderNameController.text = folderName.value;
    }

    // Reference
    if (data['reference'] != null) {
      reference.value = data['reference'].toString();
    }

    // Date formatting (e.g. 07/09/2026 10:30 AM)
    final isoDate =
        data['createdAt']?.toString() ?? data['date']?.toString() ?? '';
    if (isoDate.isNotEmpty) {
      try {
        final dt = DateTime.parse(isoDate).toLocal();
        final day = dt.day.toString().padLeft(2, '0');
        final month = dt.month.toString().padLeft(2, '0');
        final year = dt.year;
        final hour = dt.hour > 12
            ? (dt.hour - 12)
            : (dt.hour == 0 ? 12 : dt.hour);
        final min = dt.minute.toString().padLeft(2, '0');
        final ampm = dt.hour >= 12 ? 'PM' : 'AM';
        date.value = '$day/$month/$year $hour:$min $ampm';
      } catch (_) {
        date.value = isoDate;
      }
    } else if (date.value.isEmpty) {
      // Default to current date/time if none provided
      final dt = DateTime.now();
      final day = dt.day.toString().padLeft(2, '0');
      final month = dt.month.toString().padLeft(2, '0');
      final year = dt.year;
      final hour = dt.hour > 12 ? (dt.hour - 12) : (dt.hour == 0 ? 12 : dt.hour);
      final min = dt.minute.toString().padLeft(2, '0');
      final ampm = dt.hour >= 12 ? 'PM' : 'AM';
      date.value = '$day/$month/$year $hour:$min $ampm';
    }

    // Line items
    if (data['lineItems'] is List) {
      final list = data['lineItems'] as List;
      items.assignAll(
        list.map((e) => PurchaseItem.fromJson(Map<String, dynamic>.from(e))),
      );
    }

    // Totals
    final numSub = data['subtotal'];
    if (numSub is num) subtotal.value = numSub.toDouble();

    final numTaxPercent = data['taxPercentage'];
    if (numTaxPercent is num) taxPercentage.value = numTaxPercent.toDouble();

    final numTaxAmount = data['taxAmount'];
    if (numTaxAmount is num) taxAmount.value = numTaxAmount.toDouble();

    final numTotal = data['total'];
    if (numTotal is num) totalPaid.value = numTotal.toDouble();
  }

  // ── Public actions ────────────────────────────────────────────────────────

  void onEdit() {
    Get.bottomSheet(
      const EditItemsBottomSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      useRootNavigator: true,
      ignoreSafeArea: false,
    );
  }

  /// Recalculates subtotal, taxAmount, and totalPaid based on current items
  void recalculateTotals() {
    double newSubtotal = 0.0;
    for (final item in items) {
      newSubtotal += (item.amount * item.quantity);
    }
    subtotal.value = double.parse(newSubtotal.toStringAsFixed(2));

    if (taxPercentage.value > 0) {
      final computedTax = (subtotal.value * taxPercentage.value) / 100.0;
      taxAmount.value = double.parse(computedTax.toStringAsFixed(2));
    } else if (taxAmount.value > 0 && subtotal.value > 0) {
      taxPercentage.value = double.parse(
        ((taxAmount.value / subtotal.value) * 100).toStringAsFixed(3),
      );
    }

    final newTotal = subtotal.value + taxAmount.value;
    totalPaid.value = double.parse(newTotal.toStringAsFixed(2));
  }

  /// Saves edited line items.
  /// If receipt exists in backend (has ID), performs a PATCH to receipts/:id.
  /// If newly scanned receipt (no ID yet), updates local state for subsequent POST on Save.
  Future<void> saveEditedItems() async {
    recalculateTotals();

    if (receiptId.value.isNotEmpty) {
      try {
        final Map<String, dynamic> patchPayload = {
          if (receiptTitle.value.isNotEmpty) "title": receiptTitle.value,
          if (folderName.value.isNotEmpty) "folder": folderName.value,
          "lineItems": items
              .map((item) => {
                    "name": item.name,
                    "quantity": item.quantity,
                    "price": item.amount,
                  })
              .toList(),
          "subtotal": double.parse(subtotal.value.toStringAsFixed(2)),
          "taxPercentage": double.parse(taxPercentage.value.toStringAsFixed(3)),
          "taxAmount": double.parse(taxAmount.value.toStringAsFixed(2)),
          "total": double.parse(totalPaid.value.toStringAsFixed(2)),
        };

        debugPrint(
            '🚀 PATCH receipts/${receiptId.value} for items: $patchPayload');

        final response = await ApiService.patch(
          'receipts/${receiptId.value}',
          body: patchPayload,
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          AppSnackbar.success(
            title: 'Updated',
            message: 'Receipt items updated successfully!',
          );

          _syncRealtimeLists(
            title: receiptTitle.value,
            folder: folderName.value,
            itemCount: items.length,
            amount: totalPaid.value,
          );
        } else {
          AppSnackbar.error(
            title: 'Update Failed',
            message: response.message.isNotEmpty
                ? response.message
                : 'Failed to update items on server.',
          );
        }
      } catch (e, s) {
        debugPrint('❌ saveEditedItems error: $e');
        debugPrintStack(stackTrace: s);
        AppSnackbar.error(
          title: 'Error',
          message: 'Failed to update items.',
        );
      }
    } else {
      AppSnackbar.success(
        title: 'Items Updated',
        message: 'Changes applied. Tap "Save Receipt" to save.',
      );
    }
  }

  void _syncRealtimeLists({
    required String title,
    required String folder,
    required int itemCount,
    required double amount,
  }) {
    final int computedQty = items.fold(0, (sum, it) => sum + it.quantity);

    // ── Real-time update: Home Screen List ──
    if (Get.isRegistered<HomeController>()) {
      final homeCtrl = Get.find<HomeController>();
      for (int i = 0; i < homeCtrl.recentArchives.length; i++) {
        final arch = homeCtrl.recentArchives[i];
        if (arch.id == receiptId.value) {
          final raw = Map<String, dynamic>.from(arch.rawData ?? {});
          raw['title'] = title;
          raw['total'] = amount;
          if (folder.isNotEmpty) {
            if (raw['folder'] is Map) {
              raw['folder']['name'] = folder;
            } else {
              raw['folder'] = folder;
            }
          }
          homeCtrl.recentArchives[i] = RecentArchive(
            id: arch.id,
            title: title,
            date: arch.date,
            tag: arch.tag,
            totalQty: computedQty > 0 ? computedQty : arch.totalQty,
            items: itemCount > 0 ? itemCount : arch.items,
            amount: amount > 0 ? amount : arch.amount,
            rawData: raw,
          );
          break;
        }
      }
      homeCtrl.update();
      homeCtrl.fetchRecentArchives();
      homeCtrl.fetchUserOverview();
    }

    // ── Real-time update: Folder Details Screen List ──
    if (Get.isRegistered<FolderDetailsController>()) {
      final folderCtrl = Get.find<FolderDetailsController>();
      for (int i = 0; i < folderCtrl.allArchives.length; i++) {
        final arch = folderCtrl.allArchives[i];
        if (arch.id == receiptId.value) {
          final raw = Map<String, dynamic>.from(arch.rawData ?? {});
          raw['title'] = title;
          raw['total'] = amount;
          if (folder.isNotEmpty) {
            if (raw['folder'] is Map) {
              raw['folder']['name'] = folder;
            } else {
              raw['folder'] = folder;
            }
          }
          folderCtrl.allArchives[i] = RecentArchive(
            id: arch.id,
            title: title,
            date: arch.date,
            tag: arch.tag,
            totalQty: computedQty > 0 ? computedQty : arch.totalQty,
            items: itemCount > 0 ? itemCount : arch.items,
            amount: amount > 0 ? amount : arch.amount,
            rawData: raw,
          );
          break;
        }
      }
      folderCtrl.filteredArchives.assignAll(folderCtrl.allArchives);
      folderCtrl.fetchReceiptsByFolder();
    }

    // ── Real-time update: Folders List ──
    if (Get.isRegistered<ReceiptController>()) {
      Get.find<ReceiptController>().fetchFolders();
    }
  }

  void onSave() {
    receiptTitleController.text = receiptTitle.value.isNotEmpty
        ? receiptTitle.value
        : (merchantName.value.isNotEmpty
            ? '${merchantName.value} Receipt'
            : 'Receipt Details');
    if (folderName.value.isNotEmpty) {
      folderNameController.text = folderName.value;
    }
    Get.dialog(
      const SaveReceiptDialog(),
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.5),
    );
  }

  /// Uploads local image file to media-uploads/upload and returns hosted image URL
  Future<String?> uploadReceiptImage(String path) async {
    if (path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }

    try {
      final file = File(path);
      if (!file.existsSync()) {
        debugPrint('❌ Receipt image file does not exist at: $path');
        return null;
      }

      debugPrint('🚀 Uploading receipt image to ${ApiEndPoint.uploadMedia}...');
      final response = await ApiService.multipartImage(
        ApiEndPoint.uploadMedia,
        files: [
          {'name': 'image', 'image': file.path},
        ],
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data =
            response.data['data'] is Map ? response.data['data'] : response.data;

        if (data['images'] is List && (data['images'] as List).isNotEmpty) {
          final url = (data['images'] as List).first.toString();
          debugPrint('✅ Uploaded image URL (from images): $url');
          return url;
        }

        if (data['image'] != null && data['image'].toString().isNotEmpty) {
          final url = data['image'].toString();
          debugPrint('✅ Uploaded image URL (from image): $url');
          return url;
        }

        if (data['url'] != null && data['url'].toString().isNotEmpty) {
          final url = data['url'].toString();
          debugPrint('✅ Uploaded image URL (from url): $url');
          return url;
        }
      } else {
        debugPrint(
            '❌ Image upload failed with status ${response.statusCode}: ${response.message}');
      }
    } catch (e, s) {
      debugPrint('❌ uploadReceiptImage error: $e');
      debugPrintStack(stackTrace: s);
    }
    return null;
  }

  /// Submits the receipt:
  /// - If new receipt (no receiptId): executes POST to receipts/create
  /// - If already existing receipt (has receiptId): executes PATCH to receipts/:id
  Future<void> submitReceipt() async {
    if (isSaving.value) return;

    final String title = receiptTitleController.text.trim();
    final String folderName = folderNameController.text.trim();

    if (title.isEmpty) {
      AppSnackbar.error(
        title: 'Title Required',
        message: 'Please enter a receipt title.',
      );
      return;
    }

    try {
      isSaving.value = true;

      final double computedSubtotal = subtotal.value > 0
          ? subtotal.value
          : items.fold(0.0, (sum, item) => sum + (item.amount * item.quantity));
      final double computedTotal = totalPaid.value > 0
          ? totalPaid.value
          : (computedSubtotal + taxAmount.value);

      // ── EXISTING RECEIPT: PATCH OPERATION ─────────────────────────────────
      if (receiptId.value.isNotEmpty) {
        final Map<String, dynamic> patchPayload = {
          "title": title,
          if (folderName.isNotEmpty) "folder": folderName,
          "lineItems": items
              .map((item) => {
                    "name": item.name,
                    "quantity": item.quantity,
                    "price": item.amount,
                  })
              .toList(),
          "subtotal": double.parse(computedSubtotal.toStringAsFixed(2)),
          "taxPercentage": double.parse(taxPercentage.value.toStringAsFixed(3)),
          "taxAmount": double.parse(taxAmount.value.toStringAsFixed(2)),
          "total": double.parse(computedTotal.toStringAsFixed(2)),
        };

        debugPrint(
            '🚀 Updating receipt with PATCH receipts/${receiptId.value}: $patchPayload');

        final response = await ApiService.patch(
          'receipts/${receiptId.value}',
          body: patchPayload,
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          receiptTitle.value = title;
          this.folderName.value = folderName;
          Get.back(); // Dismiss dialog

          AppSnackbar.success(
            title: 'Success',
            message: response.message.isNotEmpty
                ? response.message
                : 'Receipt updated successfully!',
          );

          _syncRealtimeLists(
            title: title,
            folder: folderName,
            itemCount: items.length,
            amount: computedTotal,
          );
        } else {
          AppSnackbar.error(
            title: 'Error',
            message: response.message.isNotEmpty
                ? response.message
                : 'Failed to update receipt.',
          );
        }
        return;
      }

      // ── NEW RECEIPT: POST OPERATION ───────────────────────────────────────
      // 1. Upload receipt image to media-uploads/upload if it's a local file
      String finalImageUrl = receiptImageUrl.value;
      if (finalImageUrl.isNotEmpty &&
          !finalImageUrl.startsWith('http://') &&
          !finalImageUrl.startsWith('https://')) {
        final uploaded = await uploadReceiptImage(finalImageUrl);
        if (uploaded != null && uploaded.isNotEmpty) {
          finalImageUrl = uploaded;
          receiptImageUrl.value = uploaded;
        } else {
          AppSnackbar.error(
            title: 'Upload Failed',
            message: 'Could not upload receipt image. Please try again.',
          );
          return;
        }
      }

      // 2. Prepare payload matching exact schema
      final Map<String, dynamic> payload = {
        "title": title,
        if (folderName.isNotEmpty) "folder": folderName,
        if (finalImageUrl.isNotEmpty) "image": finalImageUrl,
        if (reference.value.isNotEmpty) "reference": reference.value,
        if (merchantName.value.isNotEmpty ||
            merchantAddress.value.isNotEmpty ||
            merchantPhone.value.isNotEmpty)
          "merchant": {
            "businessName": merchantName.value,
            "address": merchantAddress.value,
            "phone": merchantPhone.value,
          },
        "lineItems": items
            .map((item) => {
                  "name": item.name,
                  "quantity": item.quantity,
                  "price": item.amount,
                })
            .toList(),
        "subtotal": double.parse(computedSubtotal.toStringAsFixed(2)),
        "taxPercentage": double.parse(taxPercentage.value.toStringAsFixed(3)),
        "taxAmount": double.parse(taxAmount.value.toStringAsFixed(2)),
        "total": double.parse(computedTotal.toStringAsFixed(2)),
      };

      debugPrint('🚀 Posting receipt to ${ApiEndPoint.createReceipt}: $payload');

      final response = await ApiService.post(
        ApiEndPoint.createReceipt,
        body: payload,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        isSaved.value = true;
        receiptTitle.value = title;
        this.folderName.value = folderName;

        // Populate receiptId so future operations become PATCH
        final dynamic rawData = response.data['data'] ?? response.data;
        if (rawData is Map && rawData['_id'] != null) {
          receiptId.value = rawData['_id'].toString();
        }

        Get.back(); // Dismiss dialog

        AppSnackbar.success(
          title: 'Success',
          message: response.message.isNotEmpty
              ? response.message
              : 'Receipt created successfully!',
        );

        // Refresh lists in real time
        if (Get.isRegistered<HomeController>()) {
          Get.find<HomeController>().fetchRecentArchives();
          Get.find<HomeController>().fetchUserOverview();
        }
        if (Get.isRegistered<ReceiptController>()) {
          Get.find<ReceiptController>().fetchFolders();
        }
        if (Get.isRegistered<FolderDetailsController>()) {
          Get.find<FolderDetailsController>().fetchReceiptsByFolder();
        }

        // Return cleanly to Home Screen
        if (Get.isRegistered<HomeNavController>()) {
          Get.find<HomeNavController>().changeIndex(0);
        }
        await Future.delayed(const Duration(milliseconds: 300));
        Get.offAll(() => HomeNavScreen(initialIndex: 0));
      } else {
        AppSnackbar.error(
          title: 'Error',
          message: response.message.isNotEmpty
              ? response.message
              : 'Failed to create receipt.',
        );
      }
    } catch (e, s) {
      debugPrint('❌ submitReceipt error: $e');
      debugPrintStack(stackTrace: s);
      AppSnackbar.error(
        title: 'Error',
        message: 'An error occurred while saving the receipt.',
      );
    } finally {
      isSaving.value = false;
    }
  }

  // ── Delete Receipt ──────────────────────────────────────────────────────────

  Future<void> confirmAndDeleteReceipt() async {
    final confirmed = await Get.dialog<bool>(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: Color(0xFFFEE2E2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_forever_rounded,
                  color: Color(0xFFDC2626),
                  size: 30,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Delete Receipt',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Are you sure you want to delete this receipt? This action cannot be undone.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF64748B),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(result: false),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Get.back(result: true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDC2626),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text(
                        'Delete',
                        style: TextStyle(
                          fontSize: 14,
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
    );

    if (confirmed == true) {
      // Small pause to allow dialog transition to settle before deleting
      await Future.delayed(const Duration(milliseconds: 100));
      await deleteReceipt();
    }
  }

  Future<void> deleteReceipt() async {
    final String cleanId = receiptId.value.replaceAll('#', '').trim();
    if (cleanId.isEmpty) return;

    try {
      isDeleting.value = true;

      debugPrint('🚀 Deleting receipt: receipts/$cleanId');
      final response = await ApiService.delete('receipts/$cleanId');

      final statusCode = response.statusCode ?? 0;
      if (statusCode >= 200 && statusCode < 300) {
        final successMsg = response.message.isNotEmpty
            ? response.message
            : 'Receipt deleted successfully!';

        // 1. Real-time update lists
        if (Get.isRegistered<HomeController>()) {
          final homeCtrl = Get.find<HomeController>();
          homeCtrl.recentArchives.removeWhere((a) => a.id == cleanId);
          homeCtrl.update();
          homeCtrl.fetchRecentArchives();
          homeCtrl.fetchUserOverview();
        }

        if (Get.isRegistered<FolderDetailsController>()) {
          final folderCtrl = Get.find<FolderDetailsController>();
          folderCtrl.allArchives.removeWhere((a) => a.id == cleanId);
          folderCtrl.filteredArchives.removeWhere((a) => a.id == cleanId);
          folderCtrl.fetchReceiptsByFolder();
        }

        if (Get.isRegistered<ReceiptController>()) {
          Get.find<ReceiptController>().fetchFolders();
        }

        // 2. Pop ScannedDetailsScreen reliably to return to previous screen
        if (Get.key.currentState?.canPop() ?? false) {
          Get.key.currentState?.pop('deleted');
        } else if (Navigator.of(Get.context!).canPop()) {
          Navigator.of(Get.context!).pop('deleted');
        } else {
          if (Get.isRegistered<HomeNavController>()) {
            Get.find<HomeNavController>().changeIndex(0);
          }
          Get.offAll(() => HomeNavScreen(initialIndex: 0));
        }

        // 3. Show success snackbar on the destination screen
        await Future.delayed(const Duration(milliseconds: 150));
        AppSnackbar.success(
          title: 'Deleted',
          message: successMsg,
        );
      } else {
        AppSnackbar.error(
          title: 'Delete Failed',
          message: response.message.isNotEmpty
              ? response.message
              : 'Failed to delete receipt.',
        );
      }
    } catch (e, s) {
      debugPrint('❌ deleteReceipt error: $e');
      debugPrintStack(stackTrace: s);
      AppSnackbar.error(
        title: 'Error',
        message: 'An error occurred while deleting the receipt.',
      );
    } finally {
      isDeleting.value = false;
    }
  }
}