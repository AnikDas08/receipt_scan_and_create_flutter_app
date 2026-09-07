import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/config/api/api_end_point.dart';
import 'package:rizipt_receipt_app/services/api/api_service.dart';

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

  final reference = ''.obs;
  final date = ''.obs;

  final items = <PurchaseItem>[].obs;

  final subtotal = 0.0.obs;
  final taxPercentage = 0.0.obs;
  final taxAmount = 0.0.obs;
  final totalPaid = 0.0.obs;

  final isLoading = false.obs;
  final isSaved = false.obs;

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    _loadFromArguments();
  }

  // ── Data Loading & API Fetch ──────────────────────────────────────────────

  void _loadFromArguments() {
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

      // 3. Fallback direct fields (e.g. from camera scan)
      if (args['receiptImageUrl'] != null && receiptImageUrl.isEmpty) {
        receiptImageUrl.value = args['receiptImageUrl'] as String;
      }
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
    receiptId.value = data['_id']?.toString() ?? receiptId.value;
    receiptTitle.value = data['title']?.toString() ?? '';
    receiptUid.value = data['uid']?.toString() ?? '';

    // Image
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
    if (merchantName.value.isEmpty && receiptTitle.value.isNotEmpty) {
      merchantName.value = receiptTitle.value.replaceAll('Receipt', '').trim();
    }

    // Category
    final cat = data['category']?.toString() ?? '';
    if (cat.isNotEmpty) {
      merchantCategory.value = cat;
    }

    // Reference
    reference.value = data['reference']?.toString() ?? '';

    // Date formatting (e.g. 07/09/2026 10:30 AM)
    final isoDate = data['createdAt']?.toString() ?? '';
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
    // Navigate to edit or trigger edit workflow
  }

  Future<void> onSave() async {
    if (isLoading.value) return;
    try {
      isLoading.value = true;
      await Future.delayed(const Duration(milliseconds: 600));

      isSaved.value = true;
      Get.snackbar(
        'Saved!',
        'Receipt saved successfully.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
      Get.back();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save receipt. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }
}