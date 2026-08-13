import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../config/api/api_end_point.dart';
import '../../../../../services/api/api_service.dart';

class MyCouponController extends GetxController {
  final TextEditingController searchController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  Timer? _debounce;

  final RxList<dynamic> filteredRedeems = <dynamic>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isMoreLoading = false.obs;
  final RxInt currentPage = 1.obs;
  final RxInt totalPage = 1.obs;
  final int limit = 10;

  @override
  void onInit() {
    super.onInit();
    fetchMyRedeems();

    scrollController.addListener(_onScroll);
    searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      fetchMyRedeems();
    });
  }

  void _onScroll() {
    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 200) {
      if (!isMoreLoading.value && currentPage.value < totalPage.value) {
        currentPage.value++;
        fetchMyRedeems(isLoadMore: true);
      }
    }
  }

  Future<void> fetchMyRedeems({bool isLoadMore = false}) async {
    if (isLoadMore) {
      if (isMoreLoading.value || currentPage.value > totalPage.value) return;
      isMoreLoading.value = true;
    } else {
      isLoading.value = true;
      currentPage.value = 1;
      filteredRedeems.clear();
    }

    try {
      final String search = searchController.text.trim();
      final String url = search.isNotEmpty
          ? '${ApiEndPoint.myRedeems}?searchTerm=${Uri.encodeComponent(search)}&page=${currentPage.value}&limit=$limit'
          : '${ApiEndPoint.myRedeems}?page=${currentPage.value}&limit=$limit';

      final response = await ApiService.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> resData =
            response.data is Map ? response.data : {};
        final List<dynamic> items =
            resData['data'] is List ? resData['data'] : [];
        final Map<String, dynamic> pagination =
            resData['pagination'] is Map ? resData['pagination'] : {};

        totalPage.value = pagination['totalPage'] ?? 1;

        if (isLoadMore) {
          filteredRedeems.addAll(items);
        } else {
          filteredRedeems.assignAll(items);
        }
      }
    } catch (e, s) {
      debugPrint('❌ fetchMyRedeems error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isLoading.value = false;
      isMoreLoading.value = false;
    }
  }

  String formatDate(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return 'N/A';
    try {
      final DateTime dt = DateTime.parse(isoDate).toLocal();
      final day = dt.day.toString().padLeft(2, '0');
      final month = dt.month.toString().padLeft(2, '0');
      final year = dt.year;
      return '$day/$month/$year';
    } catch (_) {
      return isoDate.split('T').first;
    }
  }

  @override
  void onClose() {
    _debounce?.cancel();
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.onClose();
  }
}
