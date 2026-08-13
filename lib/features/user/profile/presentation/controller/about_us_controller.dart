import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../../../config/api/api_end_point.dart';
import '../../../../../services/api/api_service.dart';

class AboutUsController extends GetxController {
  final RxString content = ''.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAboutUs();
  }

  Future<void> fetchAboutUs() async {
    try {
      isLoading.value = true;
      final response = await ApiService.get(ApiEndPoint.aboutUs);

      if (response.statusCode == 200) {
        final Map<String, dynamic> resData =
            response.data is Map ? response.data : {};
        final Map<String, dynamic> rawData =
            resData['data'] is Map ? resData['data'] : {};

        content.value = rawData['content']?.toString() ?? '';
      }
    } catch (e, s) {
      debugPrint('❌ fetchAboutUs error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isLoading.value = false;
    }
  }
}
