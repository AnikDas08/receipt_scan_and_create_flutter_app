
import 'package:core_kit/app_bar/common_app_bar.dart';
import 'package:core_kit/core_kit.dart';
import 'package:flutter/material.dart';
import 'package:core_kit/utils/core_screen_utils.dart';
import 'package:get/get.dart';

import '../../../../../../utils/constants/app_colors.dart';
import '../../entity/change_password_entity.dart';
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
      backgroundColor: const Color(0xFFF2F6FB),
      appBar: CommonAppBar(
        title: "Change Password",
appbarConfig: AppbarConfig(

)
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: FormBuilder(
          entity:  ChangePasswordEntity(),
          builder:(_, formKey, entity)=> Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: [
                SizedBox(height: 24.h),

                CommonTextField(
                  hintText: 'Current Password',
                    validationType: .validatePassword,
                    onSaved: (value, _){
                      entity.currentPassword = value;
                    },

                ),CommonTextField(
                  hintText: 'New Password',
                    validationType: .validatePassword,
                    onSaved: (value, _){
                      entity.newPassword = value;
                    },

                ),CommonTextField(
                  prefixIcon: Icon(Icons.lock, color: AppColors.primaryColor),

                  hintText: 'Confirm Password',
                    validationType: .validateConfirmPassword,
                    originalPassword: ()=> entity.newPassword ?? '',
                    onSaved: (value, _){
                      entity.confirmPassword = value;
                    },

                ),


                CommonButton(titleText: 'Save',
                 padding: .symmetric(horizontal: 10),
                 onTap: (){
                    if(formKey.validateAndSave()){
                      print(entity.currentPassword);
                      print(entity.newPassword);
                      print(entity.confirmPassword);
                    }
                 },
                )


              ],
            ),
          ),
        ),
      ),
    );
  }
}