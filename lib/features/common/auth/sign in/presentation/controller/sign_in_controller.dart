import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/features/common/auth/sign%20up/presentation/screen/business_setup_screen.dart';
import 'package:rizipt_receipt_app/services/storage/storage_keys.dart';
import '../../../../../../config/api/api_end_point.dart';
import '../../../../../../config/route/app_routes.dart';
import '../../../../../../services/api/api_client.dart';
import '../../../../../../services/api/api_service.dart';
import '../../../../../../services/storage/storage_services.dart';
import '../../../../../../utils/app_snackbar.dart';

import '../../../sign up/presentation/controller/sign_up_controller.dart';

class SignInController extends GetxController {
  /// Sign in Button Loading variable
  bool isLoading = false;

  /// email and password Controller here
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  /// Remember me state
  bool rememberMe = false;

  /// Toggle remember me state
  void toggleRememberMe() {
    rememberMe = !rememberMe;
    update();
  }

  /// Sign in Api call here
  Future<void> signInUser() async {
    if (isLoading) return;

    try {
      isLoading = true;
      update();
      final Map<String, String> body = {
        'email': emailController.text.trim(),
        'password': passwordController.text.trim(),
      };

      final response = await ApiService.post(ApiEndPoint.signIn, body: body);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = response.data['data'] ?? {};
        final token = data['accessToken'] ?? '';
        final refreshToken = data['refreshToken'] ?? '';
        final userId = data['_id'] ?? '';
        final role = data['role'] ?? LocalStorage.role;

        final bool isMerchantProfileFulfilled = data['isMerchantProfileFulfilled'] ?? false;

        LocalStorage.token = token;
        LocalStorage.refreshToken = refreshToken;
        LocalStorage.userId = userId;
        LocalStorage.role = role;

        await LocalStorage.setString(LocalStorageKeys.token, token);
        await LocalStorage.setString(LocalStorageKeys.refreshToken, refreshToken);
        await LocalStorage.setString(LocalStorageKeys.userId, userId);
        await LocalStorage.setString(LocalStorageKeys.role, role);

        /// clear
        emailController.clear();
        passwordController.clear();

        /// navigate based on role & isMerchantProfileFulfilled
        if (role.toString().toLowerCase() == "user") {
          Get.offAllNamed(AppRoutes.homeNav);
        } else {
          if (isMerchantProfileFulfilled) {
            Get.offAllNamed(AppRoutes.homeNav);
          } else {
            Get.offAll(() => BusinessSetupStep1Screen());
          }
        }
      } else if (response.statusCode == 407) {
        final Map<String, dynamic> data = response.data['data'] ?? response.data ?? {};
        final token = data['signUpToken'] ?? response.data['signUpToken'] ?? '';

        SignUpController signUpController;
        if (Get.isRegistered<SignUpController>()) {
          signUpController = Get.find<SignUpController>();
        } else {
          signUpController = Get.put(SignUpController());
        }
        signUpController.signUpToken = token;
        signUpController.signUpEntity.email = emailController.text.trim();
        signUpController.startTimer();
        AppSnackbar.error(
          title: 'Notice',
          message: 'User need verify first',
        );

        Get.toNamed(AppRoutes.verifyUser);
      } else {
        if (response.message.toLowerCase().contains('already exist')) {
          Get.offAllNamed(AppRoutes.signIn);
          AppSnackbar.error(
            title: 'Notice',
            message: "Email already exist please sign in",
          );
        } else {
          AppSnackbar.error(
            title: 'Error',
            message: response.message,
          );
        }
      }
    } catch (e) {
      AppSnackbar.error(title: 'Error', message: e.toString());
    } finally {
      isLoading = false;
      update();
    }
  }
  @override
  void dispose() {
    // emailController.dispose();
    // passwordController.dispose();
    super.dispose();
  }

  @override
  void onClose() {
    // emailController.dispose();
    // passwordController.dispose();
    super.onClose();
  }
}
