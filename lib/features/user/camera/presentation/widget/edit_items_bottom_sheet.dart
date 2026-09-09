import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controller/details_controller.dart';

/// Helper model for managing individual editable item controllers
class EditableItemModel {
  final TextEditingController nameController;
  final TextEditingController qtyController;
  final TextEditingController priceController;

  EditableItemModel({
    required String name,
    required int quantity,
    required double price,
  })  : nameController = TextEditingController(text: name),
        qtyController = TextEditingController(text: quantity.toString()),
        priceController = TextEditingController(
          text: price > 0 ? price.toStringAsFixed(2) : '',
        );

  void dispose() {
    nameController.dispose();
    qtyController.dispose();
    priceController.dispose();
  }
}

class EditItemsBottomSheet extends StatefulWidget {
  const EditItemsBottomSheet({super.key});

  @override
  State<EditItemsBottomSheet> createState() => _EditItemsBottomSheetState();
}

class _EditItemsBottomSheetState extends State<EditItemsBottomSheet> {
  late final ScannedDetailsController controller;
  final List<EditableItemModel> _items = [];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    controller = Get.find<ScannedDetailsController>();

    // Populate from current controller items
    if (controller.items.isNotEmpty) {
      for (final item in controller.items) {
        _addModel(
          name: item.name,
          quantity: item.quantity,
          price: item.amount,
          notifyRealtime: false,
        );
      }
    } else {
      // Start with at least one empty item if list is empty
      _addModel(name: '', quantity: 1, price: 0.0, notifyRealtime: false);
    }
  }

  @override
  void dispose() {
    for (final model in _items) {
      model.dispose();
    }
    super.dispose();
  }

  void _addModel({
    required String name,
    required int quantity,
    required double price,
    bool atTop = false,
    bool notifyRealtime = true,
  }) {
    final model = EditableItemModel(
      name: name,
      quantity: quantity,
      price: price,
    );

    // Listen to text changes to update in real time
    model.nameController.addListener(_syncRealtime);
    model.qtyController.addListener(_syncRealtime);
    model.priceController.addListener(_syncRealtime);

    if (atTop) {
      _items.insert(0, model);
    } else {
      _items.add(model);
    }

    if (notifyRealtime) {
      _syncRealtime();
    }
  }

  void _syncRealtime() {
    final updatedList = <PurchaseItem>[];

    for (final model in _items) {
      final name = model.nameController.text.trim();
      final qty = int.tryParse(model.qtyController.text.trim()) ?? 1;
      final price = double.tryParse(model.priceController.text.trim()) ?? 0.0;

      if (name.isNotEmpty || price > 0) {
        updatedList.add(PurchaseItem(
          name: name.isNotEmpty ? name : 'Item',
          description: '',
          amount: price,
          quantity: qty > 0 ? qty : 1,
        ));
      }
    }

    controller.items.assignAll(updatedList);
    controller.recalculateTotals();
  }

  void _addNewItemAtTop() {
    setState(() {
      _addModel(name: '', quantity: 1, price: 0.0, atTop: true);
    });
  }

  void _removeItem(int index) {
    if (index >= 0 && index < _items.length) {
      setState(() {
        final removed = _items.removeAt(index);
        removed.dispose();
      });
      _syncRealtime();
    }
  }

  Future<void> _applyChanges() async {
    FocusManager.instance.primaryFocus?.unfocus();
    _syncRealtime();
    if (mounted) {
      Navigator.of(context).pop();
    }
    await controller.saveEditedItems();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      height: MediaQuery.of(context).size.height * 0.80,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
              SizedBox(height: 10.h),
              // Drag Handle
              Center(
                child: Container(
                  width: 44.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(height: 14.h),

              // ── Header Row ───────────────────────────────────────────────
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  children: [
                    Text(
                      'Edit Items',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const Spacer(),

                    // Close Keyboard Button
                    GestureDetector(
                      onTap: () =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: const Color(0xFF00D2FB),
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: const Color(0xFF00D2FB),
                              size: 14.sp,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              'Close Keyboard',
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF00D2FB),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),

                    // Add Item Button (Adds to the top)
                    GestureDetector(
                      onTap: _addNewItemAtTop,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 12.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00D2FB),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.add_circle,
                              color: Colors.white,
                              size: 14.sp,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              'Add Item',
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 14.h),
              const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),

              // ── Scrollable Items List ─────────────────────────────────────
              Expanded(
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                  itemCount: _items.length,
                  separatorBuilder: (_, __) => SizedBox(height: 14.h),
                  itemBuilder: (context, index) {
                    final model = _items[index];
                    return _buildItemCard(index, model);
                  },
                ),
              ),

              // ── Sticky Bottom Bar (shown only when keyboard is closed) ───
              if (bottomInset == 0)
                _buildBottomBar(),
            ],
          ),
        ),
      );
  }

  Widget _buildItemCard(int index, EditableItemModel model) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF3F8),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Item Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ITEM #${index + 1}',
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF64748B),
                  letterSpacing: 0.5,
                ),
              ),

              // Delete button (Pink/Red circle)
              GestureDetector(
                onTap: () => _removeItem(index),
                child: Container(
                  width: 28.r,
                  height: 28.r,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1F2),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFFFE4E6)),
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: Color(0xFFE11D48),
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),

          // ITEM TITLE / NAME
          Text(
            'ITEM TITLE / NAME',
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF64748B),
              letterSpacing: 0.5,
            ),
          ),
          SizedBox(height: 6.h),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: TextField(
              controller: model.nameController,
              scrollPadding: EdgeInsets.only(bottom: 24.h),
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1E293B),
              ),
              decoration: InputDecoration(
                hintText: 'Enter item name',
                hintStyle: TextStyle(
                  fontSize: 13.sp,
                  color: const Color(0xFF94A3B8),
                  fontWeight: FontWeight.w400,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12.w,
                  vertical: 10.h,
                ),
                border: InputBorder.none,
              ),
            ),
          ),
          SizedBox(height: 12.h),

          // QTY & PRICE Row
          Row(
            children: [
              // QTY
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'QTY',
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF64748B),
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: TextField(
                        controller: model.qtyController,
                        scrollPadding: EdgeInsets.only(bottom: 24.h),
                        keyboardType: TextInputType.number,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1E293B),
                        ),
                        decoration: InputDecoration(
                          hintText: '1',
                          hintStyle: TextStyle(
                            fontSize: 13.sp,
                            color: const Color(0xFF94A3B8),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 10.h,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 14.w),

              // PRICE ($)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PRICE (\$)',
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF64748B),
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: TextField(
                        controller: model.priceController,
                        scrollPadding: EdgeInsets.only(bottom: 24.h),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1E293B),
                        ),
                        decoration: InputDecoration(
                          hintText: '0.00',
                          hintStyle: TextStyle(
                            fontSize: 13.sp,
                            color: const Color(0xFF94A3B8),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 10.h,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFF1F5F9), width: 1),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Status + Done / Close Keyboard pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.keyboard_outlined,
                    size: 16.sp,
                    color: const Color(0xFF0094DA),
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    'Editing active',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: const Color(0xFF0094DA),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00D2FB),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.white,
                        size: 14.sp,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        'Done / Close Keyboard',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          // Apply Changes Button
          GestureDetector(
            onTap: _isSaving ? null : _applyChanges,
            child: Container(
              width: double.infinity,
              height: 48.h,
              decoration: BoxDecoration(
                color: const Color(0xFF00D2FB),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Center(
                child: _isSaving
                    ? SizedBox(
                        width: 20.r,
                        height: 20.r,
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        'Apply Changes',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
