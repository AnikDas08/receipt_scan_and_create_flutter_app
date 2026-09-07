import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/component/appbar/common_app_bar.dart';
import 'package:rizipt_receipt_app/features/user/home/presentation/screen/offer_details_screen.dart';
import 'package:rizipt_receipt_app/features/merchant/receipts/presentation/screen/merchant_receipt_details_screen.dart';
import 'package:rizipt_receipt_app/features/user/camera/presentation/screens/details_screen.dart';
import 'package:rizipt_receipt_app/services/storage/storage_services.dart';

import '../controller/notifications_controller.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late final NotificationController _c;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _c = Get.isRegistered<NotificationController>()
        ? Get.find<NotificationController>()
        : Get.put(NotificationController());

    // Fetch fresh notifications when entering screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _c.fetchNotifications(isRefresh: true);
    });

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200) {
      _c.loadMoreNotifications();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6F3FA),
      appBar: CommonAppBar(title: "Notifications"),
      body: RefreshIndicator(
        onRefresh: () => _c.fetchNotifications(isRefresh: true),
        color: const Color(0xFF0094DA),
        child: Column(
          children: [
            // ── Mark all as read ─────────────────────────────────────────
            Obx(() {
              if (_c.notifications.isEmpty) return const SizedBox.shrink();
              return Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: _c.markAllAsRead,
                  child: Padding(
                    padding:
                        EdgeInsets.only(right: 16.w, top: 12.h, bottom: 4.h),
                    child: Text(
                      'Mark all as read',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: _c.unreadCount.value > 0
                            ? const Color(0xFF0094DA)
                            : const Color(0xFFB0B8C1),
                      ),
                    ),
                  ),
                ),
              );
            }),

            // ── Notification list ─────────────────────────────────────────
            Expanded(
              child: Obx(() {
                if (_c.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF0094DA)),
                  );
                }

                if (_c.notifications.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(height: 160.h),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.notifications_none_outlined,
                              size: 56.sp,
                              color: const Color(0xFFB0B8C1),
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              'No notifications yet',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF667085),
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              'We will notify you when something arrives',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: const Color(0xFF98A2B3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  itemCount: _c.notifications.length +
                      (_c.isMoreLoading.value ? 1 : 0),
                  itemBuilder: (_, index) {
                    if (index == _c.notifications.length) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF0094DA),
                          ),
                        ),
                      );
                    }
                    return _buildNotificationCard(_c.notifications[index]);
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Notification card
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildNotificationCard(NotificationModel notification) {
    return Obx(() {
      final bool isUnread = !notification.isRead.value;

      return GestureDetector(
        onTap: () {
          _c.markAsRead(notification);

          if ((notification.type == 'coupon_created' ||
                  notification.type == 'coupon') &&
              notification.referenceId.isNotEmpty) {
            Get.to(
              () => const OfferDetailScreen(),
              arguments: notification.referenceId,
            );
          } else if ((notification.type == 'receipt_created' ||
                  notification.type == 'receipt') &&
              notification.referenceId.isNotEmpty) {
            if (LocalStorage.role.toLowerCase() == 'merchant') {
              Get.to(
                () => const ReceiptDetailsScreen(),
                arguments: notification.referenceId,
              );
            } else {
              Get.to(
                () => const ScannedDetailsScreen(),
                arguments: notification.referenceId,
              );
            }
          }
        },
        child: Container(
          margin: EdgeInsets.only(bottom: 10.h),
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Icon box ─────────────────────────────────────────────
              Container(
                width: 42.w,
                height: 42.h,
                decoration: BoxDecoration(
                  color: notification.iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  notification.iconData,
                  color: notification.iconColor,
                  size: 20,
                ),
              ),

              SizedBox(width: 12.w),

              // ── Content ──────────────────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title + unread blue dot
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            notification.title.isNotEmpty
                                ? notification.title
                                : 'Notification',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: isUnread
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: const Color(0xFF101828),
                            ),
                          ),
                        ),
                        if (isUnread)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 3, left: 6),
                            decoration: const BoxDecoration(
                              color: Color(0xFF0094DA),
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),

                    if (notification.message.isNotEmpty) ...[
                      SizedBox(height: 5.h),
                      Text(
                        notification.message,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF667085),
                          height: 1.5,
                        ),
                      ),
                    ],

                    if (notification.time.isNotEmpty) ...[
                      SizedBox(height: 8.h),
                      Text(
                        notification.time,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFFB0B8C1),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}