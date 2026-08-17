import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../../../config/api/api_end_point.dart';
import '../../../../../../services/api/api_service.dart';
import '../../../../../../utils/app_snackbar.dart';
import '../../../../merchant/home/merchent_home_screen/presentation/controller/merchant_home_controller.dart';
import 'merchant_receipt_controller.dart';

class PurchaseItem {
  final String name;
  final String subtitle;
  final double amount;
  final String qty;

  PurchaseItem({
    required this.name,
    required this.subtitle,
    required this.amount,
    required this.qty,
  });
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

class ReceiptDetailsController extends GetxController {
  final RxBool isLoading = true.obs;
  String rawReceiptId = '';

  // Receipt observables
  final RxString receiptTitle = ''.obs;
  final RxString receiptUid = ''.obs;
  final RxString merchantName = 'Global Merchant'.obs;
  final RxString merchantAddress = ''.obs;
  final RxString merchantPhone = ''.obs;
  final RxString receiptDate = ''.obs;
  final RxString status = 'draft'.obs;

  // Customer observables
  final RxString customerName = ''.obs;
  final RxString customerEmail = ''.obs;
  final RxString customerInitials = ''.obs;

  // Items & totals observables
  final RxList<PurchaseItem> purchaseItems = <PurchaseItem>[].obs;
  final RxDouble subtotal = 0.0.obs;
  final RxDouble taxPercentage = 0.0.obs;
  final RxDouble taxAmount = 0.0.obs;
  final RxDouble totalPaid = 0.0.obs;

  // Customer search & selection (for draft mode)
  final TextEditingController searchController = TextEditingController();
  final Rx<CustomerModel?> selectedCustomer = Rx<CustomerModel?>(null);
  final RxList<CustomerModel> searchResults = <CustomerModel>[].obs;
  final RxBool isSearching = false.obs;
  Timer? _debounceTimer;

  // Add new customer modal controllers
  final RxBool showCustomerModal = false.obs;
  final RxBool isCreatingCustomer = false.obs;
  final TextEditingController customerEmailController =
      TextEditingController();
  final TextEditingController customerNameController = TextEditingController();

  final RxBool isSendingDraft = false.obs;

  bool get isSent => status.value.toLowerCase() == 'sent';
  bool get isDraft => status.value.toLowerCase() == 'draft';

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      if (Get.arguments is RecentActivityModel) {
        final model = Get.arguments as RecentActivityModel;
        rawReceiptId = model.rawData?['_id']?.toString() ?? model.id;
      } else if (Get.arguments is String) {
        rawReceiptId = Get.arguments as String;
      } else if (Get.arguments is Map) {
        rawReceiptId = Get.arguments['_id']?.toString() ??
            Get.arguments['id']?.toString() ??
            '';
      }
    }

    if (rawReceiptId.isNotEmpty) {
      fetchReceiptDetails(rawReceiptId);
    } else {
      isLoading.value = false;
    }
  }

  Future<void> fetchReceiptDetails(String id) async {
    try {
      isLoading.value = true;
      final String cleanId = id.replaceAll('#', '').trim();
      final String url = '${ApiEndPoint.singleReceipt}$cleanId';

      debugPrint('🔍 Fetching single receipt details from: $url');

      final response = await ApiService.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = response.data['data'] is Map
            ? Map<String, dynamic>.from(response.data['data'])
            : {};

        receiptTitle.value = data['title']?.toString() ?? '';
        receiptUid.value =
            data['uid']?.toString() ?? data['_id']?.toString() ?? '';
        status.value = data['status']?.toString().toLowerCase() ?? 'draft';

        final String createdAt = data['createdAt']?.toString() ?? '';
        if (createdAt.isNotEmpty) {
          try {
            final dateTime = DateTime.parse(createdAt).toLocal();
            receiptDate.value =
                DateFormat('MMM dd, yyyy · h:mm a').format(dateTime);
          } catch (_) {
            receiptDate.value = createdAt;
          }
        }

        // Merchant info
        if (data['merchant'] is Map) {
          final m = data['merchant'];
          merchantName.value =
              m['businessName']?.toString() ?? 'Global Merchant';
          merchantAddress.value = m['address']?.toString() ?? '';
          merchantPhone.value = m['phone']?.toString() ?? '';
        }

        // Customer info
        if (data['customer'] is Map) {
          final c = Map<String, dynamic>.from(data['customer']);
          final model = CustomerModel.fromJson(c);
          selectedCustomer.value = model;
          customerName.value = model.name;
          customerEmail.value = model.email;
          customerInitials.value = model.initials;
        }

        // Line items
        if (data['lineItems'] is List) {
          purchaseItems.clear();
          for (var item in data['lineItems']) {
            if (item is Map) {
              final String name = item['name']?.toString() ?? '';
              final int qty =
                  int.tryParse(item['quantity']?.toString() ?? '1') ?? 1;
              final double price =
                  double.tryParse(item['price']?.toString() ?? '0') ?? 0.0;
              final double itemTotal = price * qty;

              purchaseItems.add(
                PurchaseItem(
                  name: name,
                  subtitle: 'Qty: $qty',
                  amount: itemTotal,
                  qty: 'Qty: $qty',
                ),
              );
            }
          }
        }

        // Totals
        subtotal.value =
            double.tryParse(data['subtotal']?.toString() ?? '0') ?? 0.0;
        taxPercentage.value =
            double.tryParse(data['taxPercentage']?.toString() ?? '0') ?? 0.0;
        taxAmount.value =
            double.tryParse(data['taxAmount']?.toString() ?? '0') ?? 0.0;
        totalPaid.value =
            double.tryParse(data['total']?.toString() ?? '0') ?? 0.0;
      }
    } catch (e, s) {
      debugPrint('❌ fetchReceiptDetails error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isLoading.value = false;
    }
  }

  // Debounced search customer API (for Draft mode)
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
    customerName.value = customer.name;
    customerEmail.value = customer.email;
    customerInitials.value = customer.initials;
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

  void onPrintPdf() {
    Get.snackbar('Print', 'Generating PDF...',
        snackPosition: SnackPosition.BOTTOM);
  }

  // PATCH receipts/:id when sending draft
  Future<void> onSendDraft() async {
    if (isSendingDraft.value) return;

    if (selectedCustomer.value == null) {
      AppSnackbar.error(
        title: 'Customer Required',
        message: 'Please select a customer before sending.',
      );
      return;
    }

    if (rawReceiptId.isEmpty) {
      AppSnackbar.error(
        title: 'Error',
        message: 'Receipt ID is missing.',
      );
      return;
    }

    try {
      isSendingDraft.value = true;

      final String cleanId = rawReceiptId.replaceAll('#', '').trim();
      final String url = 'receipts/$cleanId';

      final Map<String, dynamic> payload = {
        "customer": selectedCustomer.value!.id,
        "status": "sent",
      };

      debugPrint('🔍 Sending PATCH to $url with body: $payload');

      final response = await ApiService.patch(
        url,
        body: payload,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        status.value = 'sent';
        _refreshParentReceiptLists();
        Get.back();
        AppSnackbar.success(
          title: 'Success',
          message: response.message.isNotEmpty
              ? response.message
              : 'Receipt sent successfully!',
        );
      } else {
        AppSnackbar.error(
          title: 'Error',
          message: response.message.isNotEmpty
              ? response.message
              : 'Failed to send receipt.',
        );
      }
    } catch (e, s) {
      debugPrint('❌ onSendDraft error: $e');
      debugPrintStack(stackTrace: s);
      AppSnackbar.error(title: 'Error', message: e.toString());
    } finally {
      isSendingDraft.value = false;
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
    searchController.dispose();
    customerEmailController.dispose();
    customerNameController.dispose();
    super.onClose();
  }
}