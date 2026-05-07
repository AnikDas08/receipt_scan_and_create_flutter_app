/*
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

// ─────────────────────────────────────────────────────────────────────────────
// MODEL
// ─────────────────────────────────────────────────────────────────────────────

class ScannedReceiptData {
  final String merchantName;
  final String merchantCategory;
  final String date;
  final String reference;
  final List<PurchaseItem> items;
  final double subtotal;
  final double tax;
  final double totalPaid;

  const ScannedReceiptData({
    required this.merchantName,
    required this.merchantCategory,
    required this.date,
    required this.reference,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.totalPaid,
  });

  factory ScannedReceiptData.fromJson(Map<String, dynamic> json) {
    return ScannedReceiptData(
      merchantName: json['merchantName'] ?? 'Unknown Merchant',
      merchantCategory: json['merchantCategory'] ?? 'General',
      date: json['date'] ?? '',
      reference: json['reference'] ?? '',
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => PurchaseItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      tax: (json['tax'] as num?)?.toDouble() ?? 0.0,
      totalPaid: (json['totalPaid'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class PurchaseItem {
  final String name;
  final String description;
  final double amount;
  final int qty;

  const PurchaseItem({
    required this.name,
    required this.description,
    required this.amount,
    required this.qty,
  });

  factory PurchaseItem.fromJson(Map<String, dynamic> json) {
    return PurchaseItem(
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      qty: (json['qty'] as num?)?.toInt() ?? 1,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// OCR SERVICE  (calls Claude Vision via Anthropic API)
// ─────────────────────────────────────────────────────────────────────────────

class ReceiptOcrService {
  static const String _apiKey = 'YOUR_ANTHROPIC_API_KEY'; // <-- replace
  static const String _endpoint = 'https://api.anthropic.com/v1/messages';

  static Future<ScannedReceiptData> scanReceipt(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(bytes);

    // Detect media type
    final ext = imageFile.path.split('.').last.toLowerCase();
    final mediaType = ext == 'png' ? 'image/png' : 'image/jpeg';

    const prompt = '''
You are a receipt OCR engine. Analyze this receipt image and extract all information.
Return ONLY a valid JSON object (no markdown, no explanation) with this exact structure:
{
  "merchantName": "string",
  "merchantCategory": "string (e.g. FOOD & DRINK, RETAIL, SERVICES)",
  "date": "string (formatted as Month DD, YYYY, HH:MM AM/PM)",
  "reference": "string (e.g. #APL-123456)",
  "items": [
    {
      "name": "string",
      "description": "string (subtitle/description)",
      "amount": number,
      "qty": number
    }
  ],
  "subtotal": number,
  "tax": number,
  "totalPaid": number
}
If a field is not found, use sensible defaults (empty string or 0).
''';

    final response = await http.post(
      Uri.parse(_endpoint),
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': _apiKey,
        'anthropic-version': '2023-06-01',
      },
      body: jsonEncode({
        'model': 'claude-opus-4-5',
        'max_tokens': 1024,
        'messages': [
          {
            'role': 'user',
            'content': [
              {
                'type': 'image',
                'source': {
                  'type': 'base64',
                  'media_type': mediaType,
                  'data': base64Image,
                },
              },
              {'type': 'text', 'text': prompt},
            ],
          }
        ],
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('OCR API error: ${response.statusCode} ${response.body}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final content = decoded['content'] as List<dynamic>;
    final rawText = (content.first as Map<String, dynamic>)['text'] as String;

    // Strip any accidental markdown fences
    final clean = rawText
        .replaceAll(RegExp(r'```json'), '')
        .replaceAll(RegExp(r'```'), '')
        .trim();

    final parsed = jsonDecode(clean) as Map<String, dynamic>;
    return ScannedReceiptData.fromJson(parsed);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class DocumentScannedDetailsScreen extends StatefulWidget {
  final File imageFile;

  const DocumentScannedDetailsScreen({super.key, required this.imageFile});

  @override
  State<DocumentScannedDetailsScreen> createState() =>
      _DocumentScannedDetailsScreenState();
}

class _DocumentScannedDetailsScreenState
    extends State<DocumentScannedDetailsScreen> {
  ScannedReceiptData? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _runOcr();
  }

  Future<void> _runOcr() async {
    try {
      final result = await ReceiptOcrService.scanReceipt(widget.imageFile);
      if (mounted) setState(() { _data = result; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F4FB),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: _loading
                  ? _buildLoading()
                  : _error != null
                  ? _buildError()
                  : _buildContent(),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  // ── Top bar ────────────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Container(
      color: const Color(0xFFE8F4FB),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              width: 36.w,
              height: 36.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.close, size: 18, color: Colors.black54),
            ),
          ),
          Expanded(
            child: Text(
              'Scanned Details',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          SizedBox(width: 36.w), // balance
        ],
      ),
    );
  }

  // ── Loading ────────────────────────────────────────────────────────────────
  Widget _buildLoading() {
    return Column(
      children: [
        // Receipt thumbnail
        _buildReceiptThumbnail(),
        const Spacer(),
        const CircularProgressIndicator(color: Color(0xFF00ADEF)),
        SizedBox(height: 16.h),
        Text(
          'Scanning receipt...',
          style: TextStyle(
            fontSize: 14.sp,
            color: Colors.black54,
          ),
        ),
        const Spacer(),
      ],
    );
  }

  // ── Error ──────────────────────────────────────────────────────────────────
  Widget _buildError() {
    return Column(
      children: [
        _buildReceiptThumbnail(),
        const Spacer(),
        const Icon(Icons.error_outline, color: Colors.redAccent, size: 40),
        SizedBox(height: 12.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Text(
            'Could not scan receipt.\n$_error',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.sp, color: Colors.black54),
          ),
        ),
        SizedBox(height: 16.h),
        GestureDetector(
          onTap: () { setState(() { _loading = true; _error = null; }); _runOcr(); },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: const Color(0xFF00ADEF),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text('Retry', style: TextStyle(color: Colors.white, fontSize: 14.sp, fontWeight: FontWeight.w600)),
          ),
        ),
        const Spacer(),
      ],
    );
  }

  // ── Main content ───────────────────────────────────────────────────────────
  Widget _buildContent() {
    final d = _data!;
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Receipt image thumbnail (curled paper style)
          _buildReceiptThumbnail(),

          SizedBox(height: 16.h),

          // White card body
          Container(
            margin: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Merchant row ────────────────────────────────────────────
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
                  child: Row(
                    children: [
                      // Merchant logo placeholder (landscape/nature image style)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10.r),
                        child: Container(
                          width: 48.w,
                          height: 48.h,
                          color: const Color(0xFF4CAF82),
                          child: const Icon(Icons.store, color: Colors.white, size: 24),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              d.merchantName,
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              'Merchant',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.black38,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Category tag
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F4FB),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Text(
                          d.merchantCategory.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0094DA),
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Divider(height: 1, color: Colors.grey.shade100),

                // ── Date + Reference ────────────────────────────────────────
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'DATE',
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.black38,
                                letterSpacing: 0.5,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              d.date,
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'REFERENCE',
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.black38,
                              letterSpacing: 0.5,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            d.reference,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Divider(height: 1, color: Colors.grey.shade100),

                // ── Purchase Breakdown ──────────────────────────────────────
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 0),
                  child: Text(
                    'PURCHASE BREAKDOWN',
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black38,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),

                ...d.items.map((item) => _buildLineItem(item)),

                Divider(height: 1, color: Colors.grey.shade100, indent: 16.w, endIndent: 16.w),

                // ── Subtotal / Tax ──────────────────────────────────────────
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 0),
                  child: _buildSummaryRow('Subtotal', d.subtotal, bold: false),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 0),
                  child: _buildSummaryRow('Tax (${d.tax == 0 ? '0%' : ''})', d.tax, bold: false),
                ),

                Divider(height: 20, color: Colors.grey.shade100, indent: 16.w, endIndent: 16.w),

                // ── Total Paid ──────────────────────────────────────────────
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 20.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Paid',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        '\$${d.totalPaid.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 20.h),
        ],
      ),
    );
  }

  // ── Receipt thumbnail ──────────────────────────────────────────────────────
  Widget _buildReceiptThumbnail() {
    return Center(
      child: Container(
        margin: EdgeInsets.only(top: 8.h),
        width: 140.w,
        height: 110.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(4.r),
            topRight: Radius.circular(4.r),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(4.r),
            topRight: Radius.circular(4.r),
          ),
          child: Image.file(
            widget.imageFile,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  // ── Line item ──────────────────────────────────────────────────────────────
  Widget _buildLineItem(PurchaseItem item) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                if (item.description.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Text(
                    item.description,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: Colors.black38,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${item.amount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                'Qty: ${item.qty}',
                style: TextStyle(
                  fontSize: 11.sp,
                  color: Colors.black38,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Summary row ────────────────────────────────────────────────────────────
  Widget _buildSummaryRow(String label, double amount, {required bool bold}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
            color: bold ? Colors.black87 : Colors.black54,
          ),
        ),
        Text(
          '\$${amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
            color: bold ? Colors.black87 : Colors.black54,
          ),
        ),
      ],
    );
  }

  // ── Bottom bar ─────────────────────────────────────────────────────────────
  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Edit button
          GestureDetector(
            onTap: () {},
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.edit_outlined, size: 20, color: Colors.black54),
                SizedBox(height: 2.h),
                Text(
                  'EDIT',
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black54,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 24.w),
          // Save button
          Expanded(
            child: GestureDetector(
              onTap: () {},
              child: Container(
                height: 48.h,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF008DFE), Color(0xFF00D2FB)],
                  ),
                  borderRadius: BorderRadius.circular(30.r),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Save',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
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
}*/
