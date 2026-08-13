import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../../../config/api/api_end_point.dart';
import '../../../../../services/api/api_service.dart';
import '../../../../../utils/app_snackbar.dart';
import '../../data/models/single_coupon_model.dart';
import '../controller/user_home_controller.dart';
import '../screen/offer_redeem_screen.dart';

class OfferDetailController extends GetxController {
  bool isLoading = false;
  SingleCouponDetailModel? couponDetail;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    String couponId = '';
    if (args is String) {
      couponId = args;
    } else if (args is CuratedOffer) {
      couponId = args.id;
      if (couponId.isEmpty && args.rawCoupon != null) {
        couponId = args.rawCoupon!.id;
      }
    }
    if (couponId.isNotEmpty) {
      fetchCouponDetails(couponId);
    }
  }

  Future<void> fetchCouponDetails(String couponId) async {
    try {
      isLoading = true;
      update();

      final response = await ApiService.get('${ApiEndPoint.singleCoupon}$couponId');
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = response.data['data'] ?? response.data ?? {};
        couponDetail = SingleCouponDetailModel.fromJson(data);
      } else {
        AppSnackbar.error(title: 'Error', message: response.message);
      }
    } catch (e, s) {
      debugPrint('❌ fetchCouponDetails error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isLoading = false;
      update();
    }
  }

  String get offerImage => couponDetail?.image ?? '';
  String get brandLogo => couponDetail?.createdBy?.roleRef?.logo ?? '';
  String get brandName => (couponDetail?.createdBy?.roleRef?.businessName.isNotEmpty == true)
      ? couponDetail!.createdBy!.roleRef!.businessName
      : '${couponDetail?.createdBy?.firstName ?? ""} ${couponDetail?.createdBy?.lastName ?? ""}'.trim();
  String get brandSubtitle => (couponDetail?.createdBy?.roleRef?.businessType.isNotEmpty == true)
      ? couponDetail!.createdBy!.roleRef!.businessType
      : 'Exclusive Partner Offer';
  String get endsIn => couponDetail?.daysLeftText ?? 'Ends in 4 Days';
  String get discountPercentage => '${couponDetail?.discountPercentage ?? 0}% Off';
  String get expiryDate => couponDetail?.formattedExpiryDate ?? 'N/A';
  String get title => couponDetail?.title ?? '';
  String get description => couponDetail?.description ?? '';
  String get couponCode => couponDetail?.code ?? '';

  bool isRedeeming = false;

  Future<void> onRedeemNow() async {
    final couponId = couponDetail?.id ?? '';
    if (couponId.isEmpty) {
      AppSnackbar.error(title: 'Error', message: 'Coupon ID not found');
      return;
    }

    try {
      isRedeeming = true;
      update();

      final response = await ApiService.post(
        ApiEndPoint.createRedeem,
        body: {
          'coupon': couponId,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        AppSnackbar.success(
          title: 'Success',
          message: response.message.isNotEmpty
              ? response.message
              : 'Coupon redeemed successfully!',
        );

        Get.to(
          () => const OfferRedeemedScreen(),
          arguments: {
            'code': couponCode,
            'validUntil': expiryDate,
            'brandName': brandName,
            'brandLogo': brandLogo,
          },
        );
      } else {
        AppSnackbar.error(title: 'Error', message: response.message);
      }
    } catch (e, s) {
      debugPrint('❌ onRedeemNow error: $e');
      debugPrintStack(stackTrace: s);
      AppSnackbar.error(title: 'Error', message: e.toString());
    } finally {
      isRedeeming = false;
      update();
    }
  }
}