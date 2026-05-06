import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../../../../../../config/api/api_end_point.dart';
import '../../../../../../services/api/api_client.dart';
import '../../../../../../services/api/api_service.dart';
import '../../../../../../utils/app_snackbar.dart';
import '../widget/success_popup.dart';

class ChangePasswordController extends GetxController {
  bool isLoading = false;

  TextEditingController currentPasswordController = TextEditingController();
  TextEditingController newPasswordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();

  final ApiClient apiClient = DioApiClient();

  ///  change password function
  Future<void> changePasswordRepo() async {
    // Show success popup for demo
    _showSuccessPopup();
    return;
    
    isLoading = true;
    update();
    final Map<String, String> body = {
      'oldPassword': currentPasswordController.text,
      'newPassword': newPasswordController.text,
    };
    final response = await apiClient.patch(
      ApiEndPoint.changePassword,
      body: body,
    );

    if (response.statusCode == 200) {
      currentPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();
      
      _showSuccessPopup();
    } else {
      Get.snackbar(response.statusCode.toString(), response.message);
    }
    isLoading = false;
    update();
  }

  /// Show success popup
  void _showSuccessPopup() {
    Get.dialog(
      const SuccessPopup(),
      barrierDismissible: false,
    );
  }

  /// dispose Controller
  @override
  void dispose() {
    // currentPasswordController.dispose();
    // newPasswordController.dispose();
    // confirmPasswordController.dispose();
    super.dispose();
  }
}
