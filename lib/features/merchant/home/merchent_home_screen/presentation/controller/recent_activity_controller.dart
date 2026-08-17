import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../../../config/api/api_end_point.dart';
import '../../../../../../services/api/api_service.dart';
import 'merchant_home_controller.dart';

enum ActivityTab { all, sent, draft }

class RecentActivityController extends GetxController {
  final Rx<ActivityTab> selectedTab = ActivityTab.all.obs;
  final RxString searchQuery = ''.obs;
  final RxList<RecentActivityModel> allItems = <RecentActivityModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;

  int currentPage = 1;
  int totalPages = 1;
  final int limit = 10;
  final ScrollController scrollController = ScrollController();
  final TextEditingController searchController = TextEditingController();
  Timer? _debounceTimer;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    fetchRecentActivities(isRefresh: true);
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    scrollController.dispose();
    searchController.dispose();
    super.onClose();
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    fetchRecentActivities(isRefresh: true);
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    final maxScroll = scrollController.position.maxScrollExtent;
    final currentScroll = scrollController.position.pixels;
    if (currentScroll >= (maxScroll - 150)) {
      if (!isLoading.value && !isLoadingMore.value && currentPage < totalPages) {
        fetchRecentActivities(isRefresh: false);
      }
    }
  }

  void selectTab(ActivityTab tab) {
    if (selectedTab.value == tab) return;
    selectedTab.value = tab;
    fetchRecentActivities(isRefresh: true);
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      fetchRecentActivities(isRefresh: true);
    });
  }

  Future<void> fetchRecentActivities({bool isRefresh = false}) async {
    if (isRefresh) {
      currentPage = 1;
      isLoading.value = true;
    } else {
      if (currentPage >= totalPages) return;
      currentPage++;
      isLoadingMore.value = true;
    }

    try {
      final List<String> params = [
        'page=$currentPage',
        'limit=$limit',
      ];

      final String search = searchQuery.value.trim();
      if (search.isNotEmpty) {
        params.add('searchTerm=${Uri.encodeComponent(search)}');
      }

      if (selectedTab.value == ActivityTab.sent) {
        params.add('status=sent');
      } else if (selectedTab.value == ActivityTab.draft) {
        params.add('status=draft');
      }

      final String url = '${ApiEndPoint.receipts}?${params.join('&')}';
      debugPrint('🔍 Fetching receipts with backend URL: $url');

      final response = await ApiService.get(url);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['pagination'] is Map) {
          final p = data['pagination'];
          totalPages = int.tryParse(p['totalPage']?.toString() ??
                  p['totalPages']?.toString() ??
                  p['total_page']?.toString() ??
                  '1') ??
              1;
        }

        final dataList = data['data'];
        if (dataList is List) {
          if (isRefresh) {
            allItems.clear();
          }
          for (var item in dataList) {
            if (item is Map) {
              final map = Map<String, dynamic>.from(item);

              final String uid =
                  map['uid']?.toString() ?? map['_id']?.toString() ?? '';
              final double total =
                  double.tryParse(map['total']?.toString() ?? '0') ?? 0.0;
              final String rawStatus =
                  map['status']?.toString().toLowerCase() ?? 'sent';
              final String createdAt = map['createdAt']?.toString() ?? '';

              ActivityStatus activityStatus;
              if (rawStatus == 'sent') {
                activityStatus = ActivityStatus.sent;
              } else if (rawStatus == 'draft') {
                activityStatus = ActivityStatus.draft;
              } else {
                activityStatus = ActivityStatus.pending;
              }

              String formattedDate = createdAt;
              if (createdAt.isNotEmpty) {
                try {
                  final dateTime = DateTime.parse(createdAt).toLocal();
                  final formattedDateStr =
                      DateFormat('MMM dd, yyyy · h:mm a').format(dateTime);
                  formattedDate = 'Created $formattedDateStr';
                } catch (_) {
                  formattedDate = 'Created $createdAt';
                }
              }

              final newModel = RecentActivityModel(
                id: uid,
                date: formattedDate,
                amount: total,
                status: activityStatus,
                rawData: map,
              );

              if (!allItems.any((element) => element.id == uid)) {
                allItems.add(newModel);
              }
            }
          }
        }
      }
    } catch (e, s) {
      debugPrint('❌ RecentActivityController error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  List<RecentActivityModel> get filteredItems => allItems;
}