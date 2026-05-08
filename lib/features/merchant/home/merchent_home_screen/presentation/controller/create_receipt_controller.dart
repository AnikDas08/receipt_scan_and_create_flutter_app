import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
}

class CreateReceiptController extends GetxController {
  // ── Customer ─────────────────────────────────────────────────────────────
  final TextEditingController searchController = TextEditingController();
  final Rx<CustomerModel?> selectedCustomer = Rx<CustomerModel?>(null);
  final RxList<CustomerModel> searchResults = <CustomerModel>[].obs;
  final RxBool isSearching = false.obs;

  // ── Customer Modal ───────────────────────────────────────────────────────
  final RxBool showCustomerModal = false.obs;
  final TextEditingController customerEmailController = TextEditingController();
  final TextEditingController customerNameController = TextEditingController();

  // Dummy customer list for search
  final List<CustomerModel> _allCustomers = [
    CustomerModel(id: '1', name: 'Johnathan Doe', email: 'john@example.com', initials: 'JD'),
    CustomerModel(id: '2', name: 'Jane Smith', email: 'jane@example.com', initials: 'JS'),
    CustomerModel(id: '3', name: 'Robert Brown', email: 'robert@example.com', initials: 'RB'),
  ];

  // ── Line items ────────────────────────────────────────────────────────────
  final RxList<LineItemModel> lineItems = <LineItemModel>[
    LineItemModel(itemName: 'Premium Consulting Hours', qty: 10, price: 150.00),
    LineItemModel(),
  ].obs;

  // ── Tax ──────────────────────────────────────────────────────────────────
  final double taxRate = 0.10; // 10%

  // ── Computed totals ───────────────────────────────────────────────────────
  double get subtotal =>
      lineItems.fold(0, (sum, item) => sum + item.total);

  double get taxAmount => subtotal * taxRate;

  double get grandTotal => subtotal + taxAmount;

  // ── Search customer ───────────────────────────────────────────────────────
  void onSearchChanged(String query) {
    if (query.isEmpty) {
      searchResults.clear();
      isSearching.value = false;
      return;
    }
    isSearching.value = true;
    searchResults.value = _allCustomers
        .where((c) =>
    c.name.toLowerCase().contains(query.toLowerCase()) ||
        c.email.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  void selectCustomer(CustomerModel customer) {
    selectedCustomer.value = customer;
    searchController.clear();
    searchResults.clear();
    isSearching.value = false;
  }

  void changeCustomer() {
    showAddCustomerModal();
  }

  // ── Customer Modal Methods ───────────────────────────────────────────────────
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

  void addNewCustomer() {
    final email = customerEmailController.text.trim();
    final name = customerNameController.text.trim();

    if (email.isEmpty || name.isEmpty) {
      Get.snackbar(
        'Validation Error',
        'Please fill in both email and name fields.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }

    // Simple email validation
    if (!email.contains('@') || !email.contains('.')) {
      Get.snackbar(
        'Invalid Email',
        'Please enter a valid email address.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }

    // Create initials from name
    String initials = '';
    final nameParts = name.split(' ');
    if (nameParts.length >= 2) {
      initials = nameParts[0][0] + nameParts[1][0];
    } else if (nameParts.isNotEmpty) {
      initials = nameParts[0].substring(0, nameParts[0].length > 1 ? 2 : 1);
    }

    // Create new customer
    final newCustomer = CustomerModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      email: email,
      initials: initials.toUpperCase(),
    );

    // Add to customers list and select it
    _allCustomers.add(newCustomer);
    selectCustomer(newCustomer);
    
    // Hide modal
    hideAddCustomerModal();

    Get.snackbar(
      'Success',
      'Customer added successfully!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF0094DA),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  // ── Line item actions ─────────────────────────────────────────────────────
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

  // ── Send receipt ──────────────────────────────────────────────────────────
  void onSendReceipt() {
    if (selectedCustomer.value == null) {
      Get.snackbar(
        'Customer Required',
        'Please select a customer before sending.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }
    // TODO: call API
    Get.snackbar(
      'Success',
      'Receipt sent to ${selectedCustomer.value!.name}!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF0094DA),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  @override
  void onClose() {
    searchController.dispose();
    customerEmailController.dispose();
    customerNameController.dispose();
    super.onClose();
  }
}