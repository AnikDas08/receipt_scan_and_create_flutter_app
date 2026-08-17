import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../../config/api/api_end_point.dart';
import '../../../../../../services/api/api_service.dart';
import '../../../../../../utils/app_snackbar.dart';
import '../../../../receipts/presentation/controller/merchant_receipt_controller.dart';
import 'merchant_home_controller.dart';

class LineItemModel {
  final RxString itemName;
  final RxInt qty;
  final RxDouble price;

  LineItemModel({
    String itemName = '',
    int qty = 0,
    double price = 0.0,
  })  : itemName = itemName.obs,
        qty = qty.obs,
        price = price.obs;

  double get total => qty.value * price.value;
}

class CustomerModel {
  final String id;
  final String name;
  final String email;
  final String initials;

  CustomerModel({
    required this.id,
    required this.name,
    required this.email,
    required this.initials,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    final String nameStr = json['name']?.toString() ?? '';
    final String emailStr = json['email']?.toString() ?? '';

    String initials = '';
    final nameParts = nameStr.trim().split(' ');
    if (nameParts.length >= 2 &&
        nameParts[0].isNotEmpty &&
        nameParts[1].isNotEmpty) {
      initials = '${nameParts[0][0]}${nameParts[1][0]}';
    } else if (nameParts.isNotEmpty && nameParts[0].isNotEmpty) {
      initials = nameParts[0].substring(0, nameParts[0].length > 1 ? 2 : 1);
    }
    if (initials.isEmpty) initials = 'CU';

    return CustomerModel(
      id: json['_id']?.toString() ?? '',
      name: nameStr,
      email: emailStr,
      initials: initials.toUpperCase(),
    );
  }
}

class CreateReceiptController extends GetxController {
  // Title
  final TextEditingController titleController = TextEditingController();

  // Customer
  final TextEditingController searchController = TextEditingController();
  final Rx<CustomerModel?> selectedCustomer = Rx<CustomerModel?>(null);
  final RxList<CustomerModel> searchResults = <CustomerModel>[].obs;
  final RxBool isSearching = false.obs;

  Timer? _debounceTimer;

  // Customer Modal
  final RxBool showCustomerModal = false.obs;
  final RxBool isCreatingCustomer = false.obs;
  final TextEditingController customerEmailController =
      TextEditingController();
  final TextEditingController customerNameController = TextEditingController();

  // Line items
  final RxList<LineItemModel> lineItems = <LineItemModel>[
    LineItemModel(),
    LineItemModel(),
  ].obs;

  // Tax
  final TextEditingController taxRateController = TextEditingController();
  final RxDouble taxPercentage = 0.0.obs;

  void updateTaxRate(String value) {
    taxPercentage.value = double.tryParse(value) ?? 0.0;
    lineItems.refresh();
  }

  // Computed totals
  double get subtotal => lineItems.fold(0.0, (sum, item) => sum + item.total);
  double get taxAmount => subtotal * (taxPercentage.value / 100.0);
  double get grandTotal => subtotal + taxAmount;

  // Action States
  final RxBool isSendingReceipt = false.obs;
  final RxBool isSavingDraft = false.obs;

  // Debounced Search Customer API
  void onSearchChanged(String query) {
    _debounceTimer?.cancel();
    final trimmed = query.trim();

    if (trimmed.isEmpty) {
      searchResults.clear();
      isSearching.value = false;
      return;
    }

    isSearching.value = true;

    _debounceTimer = Timer(const Duration(milliseconds: 350), () async {
      await _performSearch(trimmed);
    });
  }

  Future<void> _performSearch(String query) async {
    try {
      final response = await ApiService.get(
        '${ApiEndPoint.myCustomers}?searchTerm=${Uri.encodeComponent(query)}',
      );

      if (searchController.text.trim() != query) return;

      if (response.statusCode == 200) {
        final Map<String, dynamic> body =
            response.data is Map ? response.data : {};
        final List<dynamic> list = body['data'] is List ? body['data'] : [];

        searchResults.value = list
            .whereType<Map<String, dynamic>>()
            .map((json) => CustomerModel.fromJson(json))
            .toList();
      } else {
        searchResults.clear();
      }
    } catch (e, s) {
      debugPrint('❌ _performSearch error: $e');
      debugPrintStack(stackTrace: s);
      searchResults.clear();
    } finally {
      if (searchController.text.trim() == query) {
        isSearching.value = false;
      }
    }
  }

  void selectCustomer(CustomerModel customer) {
    selectedCustomer.value = customer;
    searchController.clear();
    searchResults.clear();
    isSearching.value = false;
  }

  void changeCustomer() {
    selectedCustomer.value = null;
    searchController.clear();
    searchResults.clear();
    isSearching.value = false;
  }

  // Customer Modal Methods
  void showAddCustomerModal() {
    showCustomerModal.value = true;
    customerEmailController.clear();
    customerNameController.clear();
  }

  void hideAddCustomerModal() {
    showCustomerModal.value = false;
    customerEmailController.clear();
    customerNameController.clear();
  }

  // Create Customer API
  Future<void> addNewCustomer() async {
    if (isCreatingCustomer.value) return;

    final email = customerEmailController.text.trim();
    final name = customerNameController.text.trim();

    if (email.isEmpty || name.isEmpty) {
      AppSnackbar.error(
        title: 'Validation Error',
        message: 'Please fill in both email and name fields.',
      );
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      AppSnackbar.error(
        title: 'Invalid Email',
        message: 'Please enter a valid email address.',
      );
      return;
    }

    try {
      isCreatingCustomer.value = true;

      final Map<String, dynamic> payload = {
        "name": name,
        "email": email,
      };

      final response = await ApiService.post(
        ApiEndPoint.createCustomer,
        body: payload,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> body =
            response.data is Map ? response.data : {};
        final Map<String, dynamic> data =
            body['data'] is Map ? body['data'] : {};

        final newCustomer = CustomerModel.fromJson(data);
        selectCustomer(newCustomer);
        hideAddCustomerModal();

        AppSnackbar.success(
          title: 'Success',
          message: response.message.isNotEmpty
              ? response.message
              : 'Customer created successfully!',
        );
      } else {
        AppSnackbar.error(
          title: 'Error',
          message: response.message.isNotEmpty
              ? response.message
              : 'Failed to create customer.',
        );
      }
    } catch (e, s) {
      debugPrint('❌ addNewCustomer error: $e');
      debugPrintStack(stackTrace: s);
      AppSnackbar.error(title: 'Error', message: e.toString());
    } finally {
      isCreatingCustomer.value = false;
    }
  }

  // Line item actions
  void addLineItem() {
    lineItems.add(LineItemModel());
  }

  void removeLineItem(int index) {
    if (lineItems.length > 1) {
      lineItems.removeAt(index);
    }
  }

  void updateItemName(int index, String value) {
    lineItems[index].itemName.value = value;
    _refreshTotals();
  }

  void updateQty(int index, String value) {
    lineItems[index].qty.value = int.tryParse(value) ?? 0;
    _refreshTotals();
  }

  void updatePrice(int index, String value) {
    lineItems[index].price.value = double.tryParse(value) ?? 0.0;
    _refreshTotals();
  }

  void _refreshTotals() {
    lineItems.refresh();
  }

  // Send receipt API
  Future<void> onSendReceipt() async {
    if (isSendingReceipt.value || isSavingDraft.value) return;

    if (selectedCustomer.value == null) {
      AppSnackbar.error(
        title: 'Customer Required',
        message: 'Please search and select a customer before sending.',
      );
      return;
    }

    final String title = titleController.text.trim();
    if (title.isEmpty) {
      AppSnackbar.error(
        title: 'Title Required',
        message: 'Please enter a receipt title.',
      );
      return;
    }

    final validLineItems = lineItems
        .where((item) =>
            item.itemName.value.trim().isNotEmpty &&
            item.qty.value > 0 &&
            item.price.value > 0)
        .map((item) => {
              "name": item.itemName.value.trim(),
              "quantity": item.qty.value,
              "price": item.price.value,
            })
        .toList();

    if (validLineItems.isEmpty) {
      AppSnackbar.error(
        title: 'Line Items Required',
        message:
            'Please add at least one line item with a valid name, quantity, and price.',
      );
      return;
    }

    if (taxRateController.text.trim().isEmpty) {
      AppSnackbar.error(
        title: 'Tax Rate Required',
        message: 'Please enter a tax rate percentage (enter 0 if no tax applies).',
      );
      return;
    }

    if (taxPercentage.value < 0 || taxPercentage.value > 100) {
      AppSnackbar.error(
        title: 'Invalid Tax Rate',
        message: 'Tax percentage must be between 0 and 100.',
      );
      return;
    }

    try {
      isSendingReceipt.value = true;

      final Map<String, dynamic> payload = {
        "title": title,
        "status": "sent",
        "customer": selectedCustomer.value!.id,
        "lineItems": validLineItems,
        "subtotal": double.parse(subtotal.toStringAsFixed(2)),
        "taxPercentage": double.parse(taxPercentage.value.toStringAsFixed(2)),
        "taxAmount": double.parse(taxAmount.toStringAsFixed(2)),
        "total": double.parse(grandTotal.toStringAsFixed(2)),
      };

      final response = await ApiService.post(
        ApiEndPoint.createReceipt,
        body: payload,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _refreshParentReceiptLists();
        Get.back();
        AppSnackbar.success(
          title: 'Success',
          message: 'Receipt sent successfully!',
        );
      } else {
        AppSnackbar.error(
          title: 'Error',
          message: response.message.isNotEmpty
              ? response.message
              : 'Failed to create receipt.',
        );
      }
    } catch (e, s) {
      debugPrint('❌ onSendReceipt error: $e');
      debugPrintStack(stackTrace: s);
      AppSnackbar.error(title: 'Error', message: e.toString());
    } finally {
      isSendingReceipt.value = false;
    }
  }

  // Save as Draft API
  Future<void> onSaveAsDraft() async {
    if (isSendingReceipt.value || isSavingDraft.value) return;

    final String title = titleController.text.trim();
    if (title.isEmpty) {
      AppSnackbar.error(
        title: 'Title Required',
        message: 'Please enter a receipt title.',
      );
      return;
    }

    final validLineItems = lineItems
        .where((item) =>
            item.itemName.value.trim().isNotEmpty &&
            item.qty.value > 0 &&
            item.price.value > 0)
        .map((item) => {
              "name": item.itemName.value.trim(),
              "quantity": item.qty.value,
              "price": item.price.value,
            })
        .toList();

    if (validLineItems.isEmpty) {
      AppSnackbar.error(
        title: 'Line Items Required',
        message:
            'Please add at least one line item with a valid name, quantity, and price.',
      );
      return;
    }

    if (taxRateController.text.trim().isEmpty) {
      AppSnackbar.error(
        title: 'Tax Rate Required',
        message: 'Please enter a tax rate percentage (enter 0 if no tax applies).',
      );
      return;
    }

    if (taxPercentage.value < 0 || taxPercentage.value > 100) {
      AppSnackbar.error(
        title: 'Invalid Tax Rate',
        message: 'Tax percentage must be between 0 and 100.',
      );
      return;
    }

    try {
      isSavingDraft.value = true;

      final Map<String, dynamic> payload = {
        "title": title,
        "status": "draft",
        "lineItems": validLineItems,
        "subtotal": double.parse(subtotal.toStringAsFixed(2)),
        "taxPercentage": double.parse(taxPercentage.value.toStringAsFixed(2)),
        "taxAmount": double.parse(taxAmount.toStringAsFixed(2)),
        "total": double.parse(grandTotal.toStringAsFixed(2)),
      };

      if (selectedCustomer.value != null) {
        payload["customer"] = selectedCustomer.value!.id;
      }

      final response = await ApiService.post(
        ApiEndPoint.createReceipt,
        body: payload,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _refreshParentReceiptLists();
        Get.back();
        AppSnackbar.success(
          title: 'Success',
          message: 'Receipt saved as draft successfully!',
        );
      } else {
        AppSnackbar.error(
          title: 'Error',
          message: response.message.isNotEmpty
              ? response.message
              : 'Failed to save draft.',
        );
      }
    } catch (e, s) {
      debugPrint('❌ onSaveAsDraft error: $e');
      debugPrintStack(stackTrace: s);
      AppSnackbar.error(title: 'Error', message: e.toString());
    } finally {
      isSavingDraft.value = false;
    }
  }

  void _refreshParentReceiptLists() {
    if (Get.isRegistered<MerchantHomeController>()) {
      final homeCtrl = Get.find<MerchantHomeController>();
      homeCtrl.fetchMerchantOverview();
      homeCtrl.fetchRecentActivities();
    }
    if (Get.isRegistered<MerchantReceiptController>()) {
      final receiptCtrl = Get.find<MerchantReceiptController>();
      receiptCtrl.fetchReceipts(isRefresh: true);
    }
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    titleController.dispose();
    searchController.dispose();
    customerEmailController.dispose();
    customerNameController.dispose();
    taxRateController.dispose();
    super.onClose();
  }
}