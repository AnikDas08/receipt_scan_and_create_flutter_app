import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../../config/api/api_end_point.dart';
import '../api/api_service.dart';

class ReceiptOcrService {
  ReceiptOcrService._();

  static final TextRecognizer _recognizer =
      TextRecognizer(script: TextRecognitionScript.latin);

  /// Extracts raw OCR text from an image file using Google ML Kit
  static Future<String> extractRawText(String imagePath) async {
    try {
      final file = File(imagePath);
      if (!file.existsSync()) {
        debugPrint('❌ OCR Error: Image file does not exist at $imagePath');
        return '';
      }

      final inputImage = InputImage.fromFilePath(imagePath);
      final RecognizedText recognizedText =
          await _recognizer.processImage(inputImage);

      final text = recognizedText.text.trim();
      debugPrint('📷 >>> Extracted Raw OCR Text (${text.length} chars):\n$text');
      return text;
    } catch (e, s) {
      debugPrint('❌ Google ML Kit Text Recognition error: $e');
      debugPrintStack(stackTrace: s);
      return '';
    }
  }

  /// Extracts raw text using ML Kit and sends it to receipts/ocr-ai-extraction
  static Future<Map<String, dynamic>?> scanAndExtractWithAi(
      String imagePath) async {
    // 1. On-device OCR with Google ML Kit
    final String rawOcrText = await extractRawText(imagePath);

    if (rawOcrText.isEmpty) {
      debugPrint('⚠️ Warning: No text was recognized from image.');
      return null;
    }

    // 2. Post raw OCR text to Backend AI Extraction Endpoint
    try {
      debugPrint('🚀 Sending raw OCR text to ${ApiEndPoint.ocrAiExtraction}...');
      final response = await ApiService.post(
        ApiEndPoint.ocrAiExtraction,
        body: {
          'rawOcrText': rawOcrText,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> bodyData =
            response.data['data'] is Map
                ? Map<String, dynamic>.from(response.data['data'])
                : Map<String, dynamic>.from(response.data);

        // Fallback: extract date from raw OCR text if not provided in backend data
        if (bodyData['date'] == null && bodyData['createdAt'] == null) {
          final dateMatch = RegExp(
            r'(\d{1,2}/\d{1,2}/\d{4}(?:\s+\d{1,2}:\d{2}(?:\s+[AP]M)?)?)',
            caseSensitive: false,
          ).firstMatch(rawOcrText);
          if (dateMatch != null) {
            bodyData['date'] = dateMatch.group(1);
          }
        }

        // Fallback: extract reference from raw OCR text if not provided in backend data
        if (bodyData['reference'] == null) {
          final refMatch = RegExp(
            r'RECEIPT\s*#\s*([\w\-]+)',
            caseSensitive: false,
          ).firstMatch(rawOcrText);
          if (refMatch != null) {
            bodyData['reference'] = refMatch.group(1);
          }
        }

        debugPrint('✅ AI Extraction Response received: $bodyData');
        return bodyData;
      } else {
        debugPrint(
            '❌ AI Extraction failed with status code ${response.statusCode}: ${response.message}');
        return null;
      }
    } catch (e, s) {
      debugPrint('❌ Exception during AI extraction API call: $e');
      debugPrintStack(stackTrace: s);
      return null;
    }
  }

  static void dispose() {
    _recognizer.close();
  }
}
