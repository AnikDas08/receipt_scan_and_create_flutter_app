import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../config/api/api_end_point.dart';
import '../../../../../../services/api/api_service.dart';
import '../../../../../../utils/app_snackbar.dart';
import '../../../../../../utils/helpers/validation.dart';
import '../widget/success_popup.dart';

class ChangePasswordController extends GetxController {
  bool isLoading = false;

  final TextEditingController currentPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  /// Change password function
  Future<void> changePasswordRepo() async {
    final currentPass = currentPasswordController.text.trim();
    final newPass = newPasswordController.text.trim();
    final confirmPass = confirmPasswordController.text.trim();

    if (currentPass.isEmpty) {
      AppSnackbar.error(
          title: 'Error', message: 'Please enter your current password');
      return;
    }
    if (newPass.isEmpty) {
      AppSnackbar.error(
          title: 'Error', message: 'Please enter your new password');
      return;
    }
    if (!PasswordRules.isStrong(newPass)) {
      AppSnackbar.error(
          title: 'Weak Password',
          message: 'Your new password does not meet all the requirements.');
      return;
    }
    if (confirmPass.isEmpty) {
      AppSnackbar.error(
          title: 'Error', message: 'Please confirm your new password');
      return;
    }
    if (newPass != confirmPass) {
      AppSnackbar.error(
          title: 'Error',
          message: 'New password and confirm password do not match');
      return;
    }

    try {
      isLoading = true;
      update();

      final Map<String, dynamic> body = {
        'currentPassword': currentPass,
        'newPassword': newPass,
        'confirmPassword': confirmPass,
      };

      var response = await ApiService.post(
        ApiEndPoint.changePassword,
        body: body,
      );

      if (response.statusCode == 405) {
        response = await ApiService.patch(
          ApiEndPoint.changePassword,
          body: body,
        );
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        currentPasswordController.clear();
        newPasswordController.clear();
        confirmPasswordController.clear();

        _showSuccessPopup();
      } else {
        AppSnackbar.error(
          title: 'Error',
          message: response.message.isNotEmpty
              ? response.message
              : 'Failed to change password.',
        );
      }
    } catch (e, s) {
      debugPrint('❌ changePasswordRepo error: $e');
      debugPrintStack(stackTrace: s);
      AppSnackbar.error(title: 'Error', message: e.toString());
    } finally {
      isLoading = false;
      update();
    }
  }

  /// Show success popup
  void _showSuccessPopup() {
    Get.dialog(
      const SuccessPopup(),
      barrierDismissible: false,
    );
  }

  @override
  void onClose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}