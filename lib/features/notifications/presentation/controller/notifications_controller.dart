import 'package:get/get.dart';

enum NotificationIcon { warning, event, confirmed, reminder, bell }

class NotificationModel {
  final String id;
  final String title;
  final String description;
  final String time;
  final NotificationIcon icon;
  final RxBool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.description,
    required this.time,
    required this.icon,
    bool isRead = false,
  }) : isRead = isRead.obs;
}

class NotificationController extends GetxController {
  final RxList<NotificationModel> notifications = <NotificationModel>[
    NotificationModel(
      id: '1',
      title: 'Payment Deadline Approaching',
      description: 'Support for Banda Family payment is due in 5 days. Please complete your contribution of MWK 50.00.',
      time: '2 hours ago',
      icon: NotificationIcon.warning,
      isRead: false,
    ),
    NotificationModel(
      id: '2',
      title: 'New Event Created',
      description: 'Medical Fundraiser - Tembo has been created. Your contribution: MWK 30.00. Deadline: April 20, 2026.',
      time: '1 day ago',
      icon: NotificationIcon.event,
      isRead: false,
    ),
    NotificationModel(
      id: '3',
      title: 'Payment Confirmed',
      description: 'Your payment of MWK 50.00 for Chirwa Legal Support has been received and confirmed.',
      time: '4 days ago',
      icon: NotificationIcon.confirmed,
      isRead: true,
    ),
    NotificationModel(
      id: '4',
      title: 'Membership Renewal Reminder',
      description: 'Your monthly membership fee of MWK 25.00 is due on April 28, 2026.',
      time: '5 days ago',
      icon: NotificationIcon.reminder,
      isRead: true,
    ),
    NotificationModel(
      id: '5',
      title: 'Community Update',
      description: 'Thank you for your continued support. Together we make a difference in our community.',
      time: '1 week ago',
      icon: NotificationIcon.bell,
      isRead: true,
    ),
  ].obs;

  int get unreadCount =>
      notifications.where((n) => !n.isRead.value).length;

  void markAllAsRead() {
    for (final n in notifications) {
      n.isRead.value = true;
    }
  }

  void markAsRead(String id) {
    final n = notifications.firstWhereOrNull((n) => n.id == id);
    if (n != null) n.isRead.value = true;
  }
}