import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../../config/api/api_end_point.dart';
import '../../../../../../config/route/app_routes.dart';
import '../../../../../../services/api/api_client.dart';
import '../../../../../../services/api/api_service.dart';
import '../../../../../../utils/app_snackbar.dart';
import '../../../../../../utils/enum/enum.dart';
import '../../../change_password/presentation/widget/success_popup.dart';

class ForgetPasswordController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    setValue();
  }

  static ForgetPasswordController get instance =>
      Get.find<ForgetPasswordController>();
  final ApiClient apiClient = DioApiClient();

  void setValue() {
    // Test values only for debug builds. Never prefill in release.
    if (!kDebugMode) return;
    emailController.text = 'developernaimul00@gmail.com';
    otp = '123456';
    passwordController.text = 'Hello@123';
    confirmPasswordController.text = 'Hello@123';
  }

  bool isLoading = false;
  ForgetPasswordStep currentStep = ForgetPasswordStep.email;
  String forgetPasswordToken = '';
  static const int _otpDurationSeconds = 180;
  int _seconds = 0;           // ← renamed from remainingSeconds to match SignUpController
  Timer? _timer;

  String otp = '';
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  /// ===================== TIMER =====================

  /// Matches SignUpController's `time` getter — returns "MM:SS"
  String get time {
    final minutes = (_seconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// Kept for backward compatibility (used elsewhere in the project)
  String get timerText => time;

  bool get canResendOtp => _seconds == 0;

  /// Renamed from startOtpTimer → startTimer to match SignUpController
  void startTimer() {
    _timer?.cancel();
    _seconds = _otpDurationSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_seconds == 0) {
        timer.cancel();
      } else {
        _seconds--;
        update();
      }
    });
  }

  /// Kept for backward compatibility (called from older code paths)
  void startOtpTimer() => startTimer();

  /// ===================== Forget Password Repo =====================
  Future<void> sendForgetPasswordEmail() async {
    try {
      _setLoading(true);
      final body = {'email': emailController.text.trim()};
      final response = await ApiService.post(
        ApiEndPoint.forgotPassword,
        body: body,
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        AppSnackbar.success(title: 'Success', message: response.message);
        currentStep = ForgetPasswordStep.otp;
        startTimer();
        Get.toNamed(AppRoutes.verifyEmail);
      } else {
        AppSnackbar.error(
          title: 'Error',
          message: response.message,
        );
      }
    } catch (e, s) {
      debugPrint('❌ sendForgetPasswordEmail error: $e');
      debugPrintStack(stackTrace: s);
      AppSnackbar.error(
        title: 'Error',
        message: 'Failed to send verification email. Please try again.',
      );
    } finally {
      _setLoading(false);
    }
  }

  /// ===================== VERIFY OTP Repo =====================
  Future<void> verifyOtp() async {
    try {
      _setLoading(true);
      final int otpValue = int.tryParse(otp.trim()) ?? 0;
      final response = await ApiService.post(
        ApiEndPoint.verifyOtp,
        body: {
          'email': emailController.text.trim(),
          'oneTimeCode': otpValue,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = response.data['data'] ?? response.data ?? {};
        forgetPasswordToken = data['resetToken'] ?? data['forgetPasswordToken'] ?? data['token'] ?? '';

        currentStep = ForgetPasswordStep.resetPassword;
        Get.toNamed(AppRoutes.createPassword);
      } else {
        AppSnackbar.error(title: 'Error', message: response.message);
      }
    } catch (e, s) {
      debugPrint('❌ verifyOtp error: $e');
      debugPrintStack(stackTrace: s);
      AppSnackbar.error(title: 'Error', message: 'OTP verification failed.');
    } finally {
      _setLoading(false);
    }
  }

  /// ===================== RESET PASSWORD Repo =====================
  Future<void> resetPassword() async {
    try {
      _setLoading(true);
      final body = {
        'newPassword': passwordController.text.trim(),
        'confirmPassword': confirmPasswordController.text.trim(),
      };
      final Map<String, String> headers = {};
      if (forgetPasswordToken.isNotEmpty) {
        headers['Authorization'] = forgetPasswordToken;
      }
      final response = await ApiService.post(
        ApiEndPoint.resetPassword,
        header: headers.isNotEmpty ? headers : null,
        body: body,
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        _clearAll();
        Get.offAllNamed(AppRoutes.signIn);
        AppSnackbar.success(
          title: "Successful",
          message: response.message.isNotEmpty ? response.message : "Password Change Successfully",
        );
      } else {
        AppSnackbar.error(title: 'Error', message: response.message);
      }
    } catch (e, s) {
      debugPrint('❌ resetPassword error: $e');
      debugPrintStack(stackTrace: s);
      AppSnackbar.error(title: 'Error', message: 'Password reset failed.');
    } finally {
      _setLoading(false);
    }
  }

  /// ===================== HELPERS =====================
  void _setLoading(bool value) {
    isLoading = value;
    update();
  }

  void _clearAll() {
    /*emailController.clear();
    otpController.clear();
    passwordController.clear();
    confirmPasswordController.clear();*/
    _timer?.cancel();
    _seconds = 0;
  }

  @override
  void onClose() {
    _timer?.cancel();
    // emailController.dispose();
    // otpController.dispose();
    // passwordController.dispose();
    // confirmPasswordController.dispose();
    super.onClose();
  }
}