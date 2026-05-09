import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/features/common/auth/sign%20up/presentation/screen/business_setup_screen.dart';
import '../../../../../../config/api/api_end_point.dart';
import '../../../../../../config/route/app_routes.dart';
import '../../../../../../services/api/api_client.dart';
import '../../../../../../services/api/api_service.dart';
import '../../../../../../services/storage/storage_services.dart';
import '../../../../../../utils/app_snackbar.dart';

class SignInController extends GetxController {
  /// Sign in Button Loading variable
  bool isLoading = false;

  /// email and password Controller here
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  /// Remember me state
  bool rememberMe = false;

  final ApiClient apiClient = DioApiClient();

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
      if(LocalStorage.role=="USER"){
        Get.toNamed(AppRoutes.homeNav);
      }
      else{
        Get.to(()=> BusinessSetupStep1Screen());
      }
      Get.toNamed(AppRoutes.homeNav);
      return;

      final Map<String, String> body = {
        'email': emailController.text.trim(),
        'password': passwordController.text.trim(),
      };

      final response = await apiClient.post(ApiEndPoint.signIn, body: body);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = response.data['data'] ?? '';
        /*LocalStorage.saveToken(data['accessToken'] ?? '');
        LocalStorage.saveRefreshToken(data['refreshToken'] ?? '');
        LocalStorage.saveUser(data['user'] ?? '');*/

        /// clear
        emailController.clear();
        passwordController.clear();

        /// navigate
        Get.offAllNamed(AppRoutes.homeNav);
      } else {
        AppSnackbar.error(
          title: response.statusCode.toString(),
          message: response.message,
        );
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
