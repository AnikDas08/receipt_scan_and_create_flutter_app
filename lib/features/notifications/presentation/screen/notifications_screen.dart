import 'package:rizipt_receipt_app/component/appbar/common_app_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/notifications_controller.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late final NotificationController _c;

  @override
  void initState() {
    super.initState();
    _c = Get.isRegistered<NotificationController>()
        ? Get.find<NotificationController>()
        : Get.put(NotificationController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6F3FA),
      appBar: CommonAppBar(title: "Notifications",),
      body: Column(
        children: [
          // ── Mark all as read ─────────────────────────────────────────
          Obx(() => Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: _c.markAllAsRead,
              child: Padding(
                padding: EdgeInsets.only(right: 16.w, top: 12.h, bottom: 4.h),
                child: Text(
                  'Mark all as read',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: _c.unreadCount > 0
                        ? const Color(0xFF0094DA)
                        : const Color(0xFFB0B8C1),
                  ),
                ),
              ),
            ),
          )),

          // ── Notification list ─────────────────────────────────────────
          Expanded(
            child: Obx(() => ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              itemCount: _c.notifications.length,
              itemBuilder: (_, index) =>
                  _buildNotificationCard(_c.notifications[index]),
            )),
          ),
        ],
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
        onTap: () => _c.markAsRead(notification.id),
        child: Container(
          margin: EdgeInsets.only(bottom: 10.h),
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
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
                  color: _getIconBg(notification.icon),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getIconData(notification.icon),
                  color: _getIconColor(notification.icon),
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
                            notification.title,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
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

                    SizedBox(height: 5.h),

                    // Description
                    Text(
                      notification.description,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF667085),
                        height: 1.5,
                      ),
                    ),

                    SizedBox(height: 8.h),

                    // Time
                    Text(
                      notification.time,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFFB0B8C1),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Icon helpers — maps each type to icon + color + bg
  // ─────────────────────────────────────────────────────────────────────────
  IconData _getIconData(NotificationIcon type) {
    switch (type) {
      case NotificationIcon.warning:
        return Icons.error_outline;
      case NotificationIcon.event:
        return Icons.calendar_today_outlined;
      case NotificationIcon.confirmed:
        return Icons.check_circle_outline;
      case NotificationIcon.reminder:
        return Icons.access_time_outlined;
      case NotificationIcon.bell:
        return Icons.notifications_outlined;
    }
  }

  Color _getIconColor(NotificationIcon type) {
    switch (type) {
      case NotificationIcon.warning:
        return const Color(0xFFE03131);
      case NotificationIcon.event:
        return const Color(0xFF0094DA);
      case NotificationIcon.confirmed:
        return const Color(0xFF34A853);
      case NotificationIcon.reminder:
        return const Color(0xFFF5A623);
      case NotificationIcon.bell:
        return const Color(0xFF667085);
    }
  }

  Color _getIconBg(NotificationIcon type) {
    switch (type) {
      case NotificationIcon.warning:
        return const Color(0xFFFFF1F0);
      case NotificationIcon.event:
        return const Color(0xFFE8F4FD);
      case NotificationIcon.confirmed:
        return const Color(0xFFE8F8EE);
      case NotificationIcon.reminder:
        return const Color(0xFFFFF8EC);
      case NotificationIcon.bell:
        return const Color(0xFFF2F4F7);
    }
  }
}