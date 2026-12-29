import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import '../../../../../../component/password/password_requirements.dart';
import '../../../../../../component/text/common_text.dart';
import '../../../../../../component/text_field/common_text_field.dart';
import '../../../../../../utils/constants/app_colors.dart';
import '../../../../../../utils/constants/app_string.dart';
import '../../../../../../utils/helpers/validation.dart';
import '../controller/sign_up_controller.dart';

class SignUpAllField extends StatelessWidget {
  const SignUpAllField({super.key, required this.controller});

  final SignUpController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// First Name here
        const AppText(
          text: AppString.firstName,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.textColor,
          bottom: 8,
        ),
        AppTextField(
          prefixIcon: const Icon(
            Icons.person_outline,
            color: Color(0xFF6A7282),
            size: 18,
          ),
          hintText: AppString.firstName,
          onChanged: (value) {
            controller.signUpEntity.firstName = value;
          },
          validator: AppValidation.required,
          paddingVertical: 12,
          paddingHorizontal: 16,
        ),

        /// Last Name here
        const AppText(
          text: AppString.lastName,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.textColor,
          top: 24,
          bottom: 8,
        ),
        AppTextField(
          prefixIcon: const Icon(
            Icons.person_outline,
            color: Color(0xFF6A7282),
            size: 18,
          ),
          hintText: AppString.lastName,
          onChanged: (value) {
            controller.signUpEntity.lastName = value;
          },
          validator: AppValidation.required,
          paddingVertical: 12,
          paddingHorizontal: 16,
        ),

        /// User Email here
        const AppText(
          text: AppString.email,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.textColor,
          top: 24,
          bottom: 8,
        ),
        AppTextField(
          prefixIcon: const Icon(
            Icons.email_outlined,
            color: Color(0xFF6A7282),
            size: 18,
          ),
          hintText: "Enter your email address",
          validator: AppValidation.email,
          paddingVertical: 12,
          onChanged: (value) {
            controller.signUpEntity.email = value;
          },
          paddingHorizontal: 16,
        ),

        /// Location here
        const AppText(
          text: AppString.location,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.textColor,
          top: 24,
          bottom: 8,
        ),
        AppTextField(
          controller: controller.locationController,
          prefixIcon: GestureDetector(
            onTap: () => controller.fetchDeviceLocation(isManualClick: true),
            child: const Icon(
              Icons.location_on_outlined,
              color: Color(0xFF6A7282),
              size: 18,
            ),
          ),
          suffixIcon: IconButton(
            icon: controller.isFetchingLocation
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(
                    Icons.my_location,
                    color: AppColors.primaryColor,
                    size: 18,
                  ),
            onPressed: () => controller.fetchDeviceLocation(isManualClick: true),
          ),
          hintText: AppString.location,
          validator: AppValidation.required,
          paddingVertical: 12,
          onChanged: (value) {
            controller.signUpEntity.location = value;
          },
          paddingHorizontal: 16,
        ),

        /// Phone Number here
        const AppText(
          text: AppString.phoneNumber,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.textColor,
          top: 24,
          bottom: 8,
        ),
        AppTextField(
          prefixIcon: const Icon(
            Icons.phone_outlined,
            color: Color(0xFF6A7282),
            size: 18,
          ),
          hintText: AppString.phoneNumber,
          validator: AppValidation.required,
          paddingVertical: 12,
          onChanged: (value) {
            controller.signUpEntity.phoneNumber = value;
          },
          paddingHorizontal: 16,
          keyboardType: TextInputType.phone,
        ),

        /// User Password here
        const AppText(
          text: AppString.password,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.textColor,
          top: 24,
          bottom: 8,
        ),
        AppTextField(
          controller: controller.passwordController,
          isPassword: true,
          prefixIcon: const Icon(
            Icons.lock_open_outlined,
            color: Color(0xFF6A7282),
            size: 18,
          ),
          hintText: AppString.password,
          validator: AppValidation.strongPassword,
          paddingVertical: 12,
          onChanged: (value) {
            controller.signUpEntity.password = value;
          },
          paddingHorizontal: 16,
        ),
        PasswordRequirements(controller: controller.passwordController),

        /// User Confirm Password here
        const AppText(
          text: AppString.confirmPassword,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.textColor,
          top: 24,
          bottom: 8,
        ),
        AppTextField(
          isPassword: true,
          prefixIcon: const Icon(
            Icons.lock_open_outlined,
            color: Color(0xFF6A7282),
            size: 18,
          ),
          hintText: AppString.confirmPassword,
          validator: (value) => AppValidation.confirmPassword(
            value,
            controller.passwordController,
          ),
          paddingVertical: 12,
          onChanged: (value) {
            controller.signUpEntity.confirmPassword = value;
          },
          paddingHorizontal: 16,
        ),

        /// Terms and Condition checkbox
        Padding(
          padding: const EdgeInsets.only(top: 24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              GetBuilder<SignUpController>(
                builder: (controller) {
                  return GestureDetector(
                    onTap: () => controller.toggleTermsAccepted(),
                    child: Container(
                      width: 20,
                      height: 20,
                      margin: const EdgeInsets.only(top: 2),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color(0xFF0082CE),
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(4),
                        color: controller.termsAccepted
                            ? const Color(0xFF0082CE)
                            : Colors.transparent,
                      ),
                      child: controller.termsAccepted
                          ? const Icon(
                        Icons.check,
                        size: 14,
                        color: Colors.white,
                      )
                          : null,
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF6A7282),
                    ),
                    children: [
                      const TextSpan(text: 'I agree to the '),
                      TextSpan(
                        text: 'Privacy Policy',
                        style: const TextStyle(
                          color: Color(0xFF0082CE),
                          decoration: TextDecoration.underline,
                          decorationColor: Color(0xFF0082CE),
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            // TODO: Navigate to Privacy Policy
                          },
                      ),
                      const TextSpan(text: ' and '),
                      TextSpan(
                        text: 'Terms & Conditions',
                        style: const TextStyle(
                          color: Color(0xFF0082CE),
                          decoration: TextDecoration.underline,
                          decorationColor: Color(0xFF0082CE),
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            // TODO: Navigate to Terms & Conditions
                          },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

      ],
    );
  }
}
