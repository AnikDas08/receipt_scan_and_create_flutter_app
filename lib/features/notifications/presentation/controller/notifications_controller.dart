import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../../config/api/api_end_point.dart';
import '../../../../services/api/api_service.dart';
import '../../data/model/notification_model.dart';

export '../../data/model/notification_model.dart';

enum NotificationIcon { warning, event, confirmed, reminder, bell }

class NotificationController extends GetxController {
  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isMoreLoading = false.obs;
  final RxInt unreadCount = 0.obs;

  int currentPage = 1;
  int totalPage = 1;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  Future<void> fetchNotifications({bool isRefresh = false}) async {
    try {
      if (isRefresh) {
        currentPage = 1;
      }

      if (currentPage == 1) {
        isLoading.value = true;
      }

      final url = '${ApiEndPoint.myNotifications}?page=$currentPage&limit=15';
      final response = await ApiService.get(url);

      if (response.statusCode == 200) {
        final resData = response.data['data'];
        if (resData is Map<String, dynamic>) {
          unreadCount.value = (resData['unreadCount'] is int)
              ? resData['unreadCount']
              : int.tryParse(resData['unreadCount']?.toString() ?? '0') ?? 0;

          final List rawList = resData['data'] ?? [];
          final items =
              rawList.map((e) => NotificationModel.fromJson(e)).toList();

          if (currentPage == 1) {
            notifications.assignAll(items);
          } else {
            notifications.addAll(items);
          }
        } else if (resData is List) {
          final items =
              resData.map((e) => NotificationModel.fromJson(e)).toList();
          if (currentPage == 1) {
            notifications.assignAll(items);
          } else {
            notifications.addAll(items);
          }
          unreadCount.value = notifications.where((n) => !n.isRead.value).length;
        }

        final pagination = response.data['pagination'];
        if (pagination is Map<String, dynamic>) {
          totalPage = pagination['totalPage'] ?? 1;
        }
      }
    } catch (e, s) {
      debugPrint('❌ fetchNotifications error: $e');
      debugPrintStack(stackTrace: s);
    } finally {
      isLoading.value = false;
      isMoreLoading.value = false;
    }
  }

  Future<void> loadMoreNotifications() async {
    if (currentPage >= totalPage || isMoreLoading.value || isLoading.value) {
      return;
    }
    currentPage++;
    isMoreLoading.value = true;
    await fetchNotifications();
  }

  Future<void> markAllAsRead() async {
    for (final n in notifications) {
      n.isRead.value = true;
    }
    unreadCount.value = 0;
    try {
      await ApiService.patch(ApiEndPoint.readAllNotifications);
    } catch (e) {
      debugPrint('markAllAsRead error: $e');
    }
  }

  Future<void> markAsRead(dynamic target) async {
    NotificationModel? n;
    if (target is NotificationModel) {
      n = target;
    } else if (target is String) {
      n = notifications.firstWhereOrNull((item) => item.id == target);
    }

    if (n != null && !n.isRead.value) {
      n.isRead.value = true;
      if (unreadCount.value > 0) {
        unreadCount.value--;
      }
      try {
        await ApiService.patch('${ApiEndPoint.readNotification}${n.id}');
      } catch (e) {
        debugPrint('markAsRead error: $e');
      }
    }
  }
}