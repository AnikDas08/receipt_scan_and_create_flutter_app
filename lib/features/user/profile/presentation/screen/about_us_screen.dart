import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/component/appbar/common_app_bar_screen.dart';
import 'package:rizipt_receipt_app/utils/constants/app_colors.dart';

import '../controller/about_us_controller.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AboutUsController());

    return Scaffold(
      backgroundColor: const Color(0xffE6F3FA),
      appBar: CustomAppBar(title: "About Us"),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: Platform.isIOS
                ? const CupertinoActivityIndicator(radius: 16)
                : const CircularProgressIndicator(
                    color: AppColors.primaryColor,
                  ),
          );
        }

        if (controller.content.value.isEmpty) {
          return Center(
            child: Text(
              "No data found",
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.grey,
              ),
            ),
          );
        }

        return SingleChildScrollView(
          padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 4.h, bottom: 20.h),
          child: Html(
            data: controller.content.value,
            style: {
              "body": Style(
                margin: Margins.zero,
                padding: HtmlPaddings.zero,
              ),
              "div": Style(
                margin: Margins.zero,
                padding: HtmlPaddings.zero,
              ),
              "h1": Style(
                margin: Margins.only(bottom: 10),
              ),
            },
          ),
        );
      }),
    );
  }
}
