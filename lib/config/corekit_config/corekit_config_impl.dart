import 'package:core_kit/core_kit.dart';
import 'package:core_kit/network/dio_service_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/config/api/api_end_point.dart';

import '../../utils/constants/app_colors.dart';


class CorekitConfigImpl extends CoreKitConfig with CoreKitConfigDefaults {
  @override
  Size get designSize => const Size(392, 852);



  @override
  DioServiceConfig get dioConfig => DioServiceConfig(
    baseUrl: ApiEndPoint.baseUrl,

    refreshTokenEndpoint: ApiEndPoint.refreshToken,
    onLogout: () {

      // StorageService().removeTokens();
      // Get.offAllNamed(AppRoute.splashscreen);
    },
    enableDebugLogs: kDebugMode,
  );

  @override
  String get imageBaseUrl => ApiEndPoint.imageUrl;

  @override
  TokenProvider get tokenProvider => TokenProvider(
    accessToken: () async => '',
    refreshToken: () async => '',
    updateTokens: (data) async {
      // if (data['accessToken'] != null) {
      //   StorageService().saveAccessToken(data['accessToken']);
      // }
    },
  );

  @override
  AppbarConfig? get appbarConfig => AppbarConfig(

    onBack: () {
      Get.back();
    },
    // titleColor: () => AppColors.titleColor,

    titleAlignment: .center,
    leadingAlignment: .centerLeft,
    leadingPadding: EdgeInsets.only(left: 10, top: 10, right: 10, bottom: 10),

    backButton: Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color:  AppColors.primaryColor,
          width: 1,
        ),
      ),
      child: Icon(
        Icons.arrow_back_ios_new_rounded,
        color:  AppColors.primaryColor,
        size: 18,
      ),
    ),
    titleBuilder: (title) {
      return CommonText(
        text: title,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.titleColor,
          letterSpacing: -1,
        ),
      );
    },
  );
}