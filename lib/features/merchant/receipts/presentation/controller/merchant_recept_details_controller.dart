import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rizipt_receipt_app/component/text/common_text.dart';
import 'package:rizipt_receipt_app/component/text_field/common_text_field.dart';
import 'package:rizipt_receipt_app/features/merchant/home/merchent_home_screen/presentation/controller/merchant_home_controller.dart';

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

class ReceiptDetailsController extends GetxController {
  // Passed from previous screen
  late final RecentActivityModel receipt;

  // Customer search (for draft mode)
  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;
  final RxList<CustomerResult> searchResults = <CustomerResult>[].obs;
  final Rx<CustomerResult?> selectedCustomer = Rx<CustomerResult?>(null);

  // Add new customer popup controllers
  final TextEditingController newEmailController = TextEditingController();
  final TextEditingController newNameController = TextEditingController();

  // Static receipt data (replace with API)
  final String merchantName = 'Global Merchant';
  final String receiptDate = 'Oct 24, 2023 · 14:22 PM';
  final String receiptId = '#TRX-99021-X';
  final double taxRate = 0.0;

  final List<PurchaseItem> purchaseItems = [
    PurchaseItem(
      name: 'Bespoke Design System Consulting',
      subtitle: 'Enterprise 3 Audit + Implementation',
      amount: 850.00,
      qty: 'Qty: 1',
    ),
    PurchaseItem(
      name: 'Annual Hosting License',
      subtitle: 'Enterprise Cloud Cluster',
      amount: 350.00,
      qty: 'Qty: 1',
    ),
    PurchaseItem(
      name: 'Premium Support Add-on',
      subtitle: '24/7 Slack Connect',
      amount: 40.50,
      qty: 'Qty: 1',
    ),
  ];

  // Dummy customer list for search
  final List<CustomerResult> _allCustomers = [
    CustomerResult(name: 'Julian Alexander', email: 'julian.a@designcorp.com', initials: 'JA'),
    CustomerResult(name: 'Jane Smith', email: 'jane@example.com', initials: 'JS'),
    CustomerResult(name: 'Robert Brown', email: 'robert@example.com', initials: 'RB'),
  ];

  double get subtotal => purchaseItems.fold(0, (s, i) => s + i.amount);
  double get taxAmount => subtotal * taxRate;
  double get totalPaid => subtotal + taxAmount;

  bool get isSent => receipt.status == ActivityStatus.sent;
  bool get isDraft => receipt.status == ActivityStatus.draft;

  void onSearchChanged(String query) {
    searchQuery.value = query;
    if (query.isEmpty) {
      searchResults.clear();
      return;
    }
    searchResults.value = _allCustomers
        .where((c) =>
    c.name.toLowerCase().contains(query.toLowerCase()) ||
        c.email.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  void selectCustomer(CustomerResult c) {
    selectedCustomer.value = c;
    searchController.clear();
    searchResults.clear();
    searchQuery.value = '';
  }

  void showAddNewCustomerPopup(BuildContext context) {
    newEmailController.clear();
    newNameController.clear();
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const AppText(
                    text: 'Add New Customer',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF101828),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(ctx).pop(),
                    child: const Icon(Icons.close,
                        color: Color(0xFF667085), size: 20),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Email field
              const AppText(
                text: 'E-Mail',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF344054),
                bottom: 6,
              ),
              AppTextField(
                controller: newEmailController,
                keyboardType: TextInputType.emailAddress,
                hintText: 'info.youremail@yourprovider.com',
              ),

              const SizedBox(height: 12),

              // Name field
              const AppText(
                text: 'Name',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF344054),
                bottom: 6,
              ),
              AppTextField(
                controller: newNameController,
                hintText: 'Alex Fong Ho',
              ),

              const SizedBox(height: 20),

              // Add button
              SizedBox(
                width: double.infinity,
                child: GestureDetector(
                  onTap: () {
                    final email = newEmailController.text.trim();
                    final name = newNameController.text.trim();
                    if (email.isNotEmpty && name.isNotEmpty) {
                      final initials = name
                          .split(' ')
                          .take(2)
                          .map((w) => w[0].toUpperCase())
                          .join();
                      final newCustomer = CustomerResult(
                          name: name, email: email, initials: initials);
                      _allCustomers.add(newCustomer);
                      selectCustomer(newCustomer);
                      Navigator.of(ctx).pop();
                      Get.snackbar(
                        'Added',
                        '$name added successfully!',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: const Color(0xFF0094DA),
                        colorText: Colors.white,
                        margin: const EdgeInsets.all(16),
                        borderRadius: 12,
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF008DFE), Color(0xFF00D2FB)],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: const AppText(
                      text: 'Add!',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void onShareReceipt() async {
    try {
      // For now, we simulate sharing a text message since there's no PDF generation logic yet.
      // In a real app, you'd generate a PDF file, save it to a temporary path, and share that path.
      final String shareText = 'Receipt from $merchantName\n'
          'ID: $receiptId\n'
          'Date: $receiptDate\n'
          'Total: \$${totalPaid.toStringAsFixed(2)}';

      // Example of sharing a file path (if we had a file)
      // final directory = await getTemporaryDirectory();
      // final file = File('${directory.path}/receipt_$receiptId.txt');
      // await file.writeAsString(shareText);
      // await Share.shareXFiles([XFile(file.path)], text: 'Check out this receipt!');

      //await Share.share(shareText, subject: 'Receipt $receiptId');
    } catch (e) {
      Get.snackbar('Error', 'Failed to share receipt: $e',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  void onPrintPdf() {
    // TODO: implement print/PDF
    Get.snackbar('Print', 'Generating PDF...',
        snackPosition: SnackPosition.BOTTOM);
  }

  void onSendDraft() {
    if (selectedCustomer.value == null) {
      Get.snackbar(
        'Required',
        'Please select a customer.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }
    Get.snackbar(
      'Sent!',
      'Receipt sent to ${selectedCustomer.value!.name}.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF0094DA),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  @override
  void onInit() {
    super.onInit();
    // Get receipt passed from previous screen
    if (Get.arguments != null && Get.arguments is RecentActivityModel) {
      receipt = Get.arguments as RecentActivityModel;
    } else {
      // fallback default
      receipt = RecentActivityModel(
        id: '#TRX-99021-X',
        date: 'Created Oct 24, 2023 · 2:45 PM',
        amount: 1240.50,
        status: ActivityStatus.sent,
      );
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    newEmailController.dispose();
    newNameController.dispose();
    super.onClose();
  }
}

class CustomerResult {
  final String name;
  final String email;
  final String initials;

  CustomerResult({
    required this.name,
    required this.email,
    required this.initials,
  });
}