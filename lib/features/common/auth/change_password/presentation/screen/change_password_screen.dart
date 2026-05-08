import 'package:core_kit/app_bar/common_app_bar.dart';
import 'package:core_kit/utils/core_screen_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/component/button/common_button.dart';
import 'package:rizipt_receipt_app/utils/constants/app_colors.dart';

import '../controller/change_password_controller.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  late final ChangePasswordController _c;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _c = Get.isRegistered<ChangePasswordController>()
        ? Get.find<ChangePasswordController>()
        : Get.put(ChangePasswordController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CommonAppBar(
        title: "Change Password",
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Form(
          key: _formKey,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: [
                SizedBox(height: 24.h),

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: _buildPasswordField(
                    controller: _c.currentPasswordController,
                    hintText: 'Enter your current password',
                    obscureObs: _c.obscureCurrent,
                    validator: (val) {
                      if (val == null || val.isEmpty) {
                        return 'Current password is required';
                      }
                      return null;
                    },
                    showDivider: true,
                  ),
                ),
                12.height,

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: _buildPasswordField(
                    controller: _c.newPasswordController,
                    hintText: 'Enter new password',
                    obscureObs: _c.obscureNew,
                    validator: (val) {
                      if (val == null || val.isEmpty) {
                        return 'New password is required';
                      }
                      if (val.length < 8) {
                        return 'Password must be at least 8 characters';
                      }
                      return null;
                    },
                    showDivider: true,
                  ),
                ),
                12.height,

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: _buildPasswordField(
                    controller: _c.confirmPasswordController,
                    hintText: 'Re-enter new password',
                    obscureObs: _c.obscureConfirm,
                    validator: (val) {
                      if (val == null || val.isEmpty) {
                        return 'Please confirm your password';
                      }
                      if (val != _c.newPasswordController.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                    showDivider: false,
                  ),
                ),

                SizedBox(height: 40.h),

                AppButton(
                    titleText: "Save",
                  isGradient: true,
                  gradientColors: AppColors.buttonGradient,
                ),

                SizedBox(height: 40.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Single password field row
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hintText,
    required RxBool obscureObs,
    required String? Function(String?) validator,
    required bool showDivider,
  }) {
    return Column(
      children: [
        Obx(
              () => TextFormField(
            controller: controller,
            obscureText: obscureObs.value,
            validator: validator,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textColor,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(
                fontSize: 12,
                color: Color(0xFF99A1AF),
                fontWeight: FontWeight.w400,
              ),
              prefixIcon: const Padding(
                padding: EdgeInsets.all(12),
                child: Icon(
                  Icons.lock_outline,
                  size: 20,
                  color: Color(0xFF99A1AF),
                ),
              ),
              suffixIcon: GestureDetector(
                onTap: () => obscureObs.value = !obscureObs.value,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Icon(
                    obscureObs.value
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                    color: const Color(0xFF99A1AF),
                  ),
                ),
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 18,
              ),
              errorStyle: const TextStyle(
                fontSize: 11,
                color: Color(0xFFE03131),
              ),
            ),
          ),
        ),
        if (showDivider)
          const Divider(
            height: 1,
            thickness: 1,
            indent: 16,
            endIndent: 16,
            color: Color(0xFFF2F4F7),
          ),
      ],
    );
  }

}