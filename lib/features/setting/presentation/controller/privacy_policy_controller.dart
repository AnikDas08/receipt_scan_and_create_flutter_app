import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../../config/api/api_end_point.dart';
import '../../../../services/api/api_service.dart';
import '../../../../utils/app_snackbar.dart';
import '../../../../utils/enum/enum.dart';
import '../../data/model/html_model.dart';

class PrivacyPolicyController extends GetxController {
  /// API status
  Status status = Status.completed;

  /// HTML data
  HtmlModel data = const HtmlModel(id: '', content: '');

  /// Instance (for lazyPut/bindings)
  static PrivacyPolicyController get instance =>
      Get.find<PrivacyPolicyController>();

  /// Fetch privacy policy
  Future<void> getPrivacyPolicy() async {
    try {
      status = Status.loading;
      update();

      final response = await ApiService.get(ApiEndPoint.privacyPolicies);

      if (response.statusCode == 200) {
        final Map<String, dynamic> resData =
            response.data is Map ? response.data : {};
        final Map<String, dynamic> rawData =
            resData['data'] is Map ? resData['data'] : {};

        data = HtmlModel.fromJson(rawData);
        status = Status.completed;
      } else {
        status = Status.error;
        AppSnackbar.error(
          title: 'Error',
          message: response.message.isNotEmpty
              ? response.message
              : 'Failed to fetch privacy policy.',
        );
      }
    } catch (e, s) {
      debugPrint('❌ getPrivacyPolicy error: $e');
      debugPrintStack(stackTrace: s);
      status = Status.error;
      AppSnackbar.error(title: 'Error', message: e.toString());
    } finally {
      update();
    }
  }

  @override
  void onInit() {
    super.onInit();
    getPrivacyPolicy();
  }
}
