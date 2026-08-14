// lib/features/merchant/offer/presentation/controller/offer_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../../config/api/api_end_point.dart';
import '../../../../../../services/api/api_service.dart';
import '../data/offer_model.dart';

class OfferController extends GetxController {
  final ScrollController scrollController = ScrollController();

  List<OfferModel> offers = [];
  bool isLoading = false;
  bool isMoreLoading = false;
  bool hasMore = true;

  int currentPage = 1;
  final int limit = 10;
  int totalPage = 1;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    fetchMyCoupons(isRefresh: true);
  }

  void _onScroll() {
    if (scrollController.position.pixels >=
            scrollController.position.maxScrollExtent - 200 &&
        !isLoading &&
        !isMoreLoading &&
        hasMore) {
      loadMoreCoupons();
    }
  }

  Future<void> fetchMyCoupons({bool isRefresh = false}) async {
    if (isRefresh) {
      currentPage = 1;
      hasMore = true;
      isLoading = true;
      update();
    }

    try {
      final response = await ApiService.get(
        '${ApiEndPoint.myCoupons}?page=$currentPage&limit=$limit',
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body =
            response.data is Map ? response.data : {};
        final List<dynamic> list = body['data'] is List ? body['data'] : [];

        final Map<String, dynamic> pagination =
            body['pagination'] is Map ? body['pagination'] : {};
        totalPage = pagination['totalPage'] is int
            ? pagination['totalPage']
            : int.tryParse(pagination['totalPage']?.toString() ?? '1') ?? 1;

        final newOffers = list
            .whereType<Map<String, dynamic>>()
            .map((json) => OfferModel.fromJson(json))
            .toList();

        if (isRefresh || currentPage == 1) {
          offers = newOffers;
        } else {
          offers.addAll(newOffers);
        }

        hasMore = currentPage < totalPage;
      }
    } catch (e, s) {
      debugPrint('❌ fetchMyCoupons error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isLoading = false;
      isMoreLoading = false;
      update();
    }
  }

  Future<void> loadMoreCoupons() async {
    if (!hasMore || isMoreLoading || isLoading) return;
    isMoreLoading = true;
    update();
    currentPage++;
    await fetchMyCoupons(isRefresh: false);
  }

  Future<void> refreshOffers() async {
    await fetchMyCoupons(isRefresh: true);
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }
}