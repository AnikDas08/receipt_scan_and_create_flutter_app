import 'package:get/get.dart';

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
      name: json['name'] as String,
      description: json['description'] as String,
      amount: (json['amount'] as num).toDouble(),
      quantity: json['quantity'] as int,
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

  final merchantName = 'Starbucks'.obs;
  final merchantType = 'Merchant'.obs;
  final category = 'FOOD & DRINK'.obs;
  final receiptImageUrl = ''.obs;

  final date = 'October 23, 2025,\n09:12 AM'.obs;
  final reference = '#APL - 987657'.obs;

  final items = <PurchaseItem>[
    PurchaseItem(
      name: 'Bespoke Design System Consulting',
      description: 'Tier 3 Audit + Implementation',
      amount: 850.00,
      quantity: 1,
    ),
    PurchaseItem(
      name: 'Annual Hosting License',
      description: 'Enterprise Cloud Cluster',
      amount: 350.00,
      quantity: 1,
    ),
    PurchaseItem(
      name: 'Premium Support Add-on',
      description: '24/7 Slack Connect',
      amount: 40.50,
      quantity: 1,
    ),
  ].obs;

  final taxPercent = 0.obs; // e.g. 0 for 0%
  final isLoading = false.obs;
  final isSaved = false.obs;

  // ── Computed / derived values ─────────────────────────────────────────────

  double get subtotal =>
      items.fold(0.0, (sum, item) => sum + item.amount * item.quantity);

  double get taxAmount => subtotal * (taxPercent.value / 100);

  double get totalPaid => subtotal + taxAmount;

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    // Optionally load data from arguments or an API here
    _loadFromArguments();
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  void _loadFromArguments() {
    final args = Get.arguments;
    if (args == null || args is! Map<String, dynamic>) return;

    if (args['merchantName'] != null) {
      merchantName.value = args['merchantName'] as String;
    }
    if (args['merchantType'] != null) {
      merchantType.value = args['merchantType'] as String;
    }
    if (args['category'] != null) {
      category.value = args['category'] as String;
    }
    if (args['receiptImageUrl'] != null) {
      receiptImageUrl.value = args['receiptImageUrl'] as String;
    }
    if (args['date'] != null) date.value = args['date'] as String;
    if (args['reference'] != null) reference.value = args['reference'] as String;
    if (args['taxPercent'] != null) {
      taxPercent.value = args['taxPercent'] as int;
    }
    if (args['items'] != null) {
      final rawList = args['items'] as List<dynamic>;
      items.assignAll(
        rawList.map((e) => PurchaseItem.fromJson(e as Map<String, dynamic>)),
      );
    }
  }

  // ── Public actions ────────────────────────────────────────────────────────

  /// Called when the user taps EDIT
  void onEdit() {
    /*Get.toNamed('/edit-scanned-details', arguments: {
      'merchantName': merchantName.value,
      'merchantType': merchantType.value,
      'category': category.value,
      'date': date.value,
      'reference': reference.value,
      'taxPercent': taxPercent.value,
      'items': items.map((e) => e.toJson()).toList(),
    });*/
  }

  /// Called when the user taps Save
  Future<void> onSave() async {
    if (isLoading.value) return;
    try {
      isLoading.value = true;

      // TODO: replace with your actual save / API call
      await Future.delayed(const Duration(milliseconds: 800));

      isSaved.value = true;
      Get.snackbar(
        'Saved!',
        'Receipt saved successfully.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
      Get.back(result: _buildSavePayload());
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

  /// Builds the data payload returned to the previous screen on save.
  Map<String, dynamic> _buildSavePayload() => {
    'merchantName': merchantName.value,
    'merchantType': merchantType.value,
    'category': category.value,
    'date': date.value,
    'reference': reference.value,
    'taxPercent': taxPercent.value,
    'subtotal': subtotal,
    'taxAmount': taxAmount,
    'totalPaid': totalPaid,
    'items': items.map((e) => e.toJson()).toList(),
  };

  // ── Utility: mutate items (useful from an edit screen) ────────────────────

  void addItem(PurchaseItem item) => items.add(item);

  void removeItemAt(int index) {
    if (index >= 0 && index < items.length) items.removeAt(index);
  }

  void updateItem(int index, PurchaseItem updated) {
    if (index >= 0 && index < items.length) items[index] = updated;
  }

  void updateTaxPercent(int percent) => taxPercent.value = percent.clamp(0, 100);
}