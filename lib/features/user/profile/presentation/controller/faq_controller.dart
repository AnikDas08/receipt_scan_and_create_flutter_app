import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../../../config/api/api_end_point.dart';
import '../../../../../services/api/api_service.dart';

class FaqModel {
  final String id;
  final String question;
  final String answer;

  FaqModel({
    required this.id,
    required this.question,
    required this.answer,
  });

  factory FaqModel.fromJson(Map<String, dynamic> json) {
    return FaqModel(
      id: json['_id']?.toString() ?? '',
      question: json['question']?.toString() ?? '',
      answer: json['answer']?.toString() ?? '',
    );
  }
}

class FaqsController extends GetxController {
  // Index of the currently expanded FAQ (-1 means none expanded)
  final RxInt expandedIndex = (-1).obs;
  final RxList<FaqModel> faqs = <FaqModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchFaqs();
  }

  Future<void> fetchFaqs() async {
    try {
      isLoading.value = true;
      final response = await ApiService.get(ApiEndPoint.faq);
      if (response.statusCode == 200) {
        final Map<String, dynamic> body =
            response.data is Map ? response.data : {};
        final List<dynamic> data = body['data'] is List ? body['data'] : [];

        faqs.assignAll(
          data
              .map((e) => FaqModel.fromJson(Map<String, dynamic>.from(e)))
              .toList(),
        );
      }
    } catch (e, s) {
      debugPrint('❌ FaqsController fetchFaqs error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isLoading.value = false;
    }
  }

  void toggleFaq(int index) {
    if (expandedIndex.value == index) {
      // Tap same item → collapse
      expandedIndex.value = -1;
    } else {
      // Tap different item → expand it (collapses previous automatically)
      expandedIndex.value = index;
    }
  }
}