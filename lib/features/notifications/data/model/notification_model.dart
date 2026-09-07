import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotificationModel {
  final String id;
  final String type;
  final String title;
  final String message;
  final String receiver;
  final String referenceId;
  final String role;
  final int v;
  final RxBool isRead;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String timeAgo;

  NotificationModel({
    required this.id,
    this.type = '',
    this.title = '',
    required this.message,
    this.receiver = '',
    this.referenceId = '',
    this.role = '',
    this.v = 0,
    bool isRead = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.timeAgo = '',
  })  : isRead = isRead.obs,
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // Backward compatibility helpers
  String get linkId => referenceId;
  String get description => message;
  String get time => timeAgo.isNotEmpty
      ? timeAgo
      : createdAt.toLocal().toString().split('.').first;

  // Icon mapping helpers
  IconData get iconData {
    switch (type.toLowerCase()) {
      case 'coupon_created':
      case 'coupon':
      case 'offer':
        return Icons.local_offer_outlined;
      case 'receipt_created':
      case 'receipt':
        return Icons.receipt_long_outlined;
      case 'warning':
      case 'alert':
        return Icons.error_outline;
      case 'event':
        return Icons.calendar_today_outlined;
      case 'confirmed':
      case 'payment_confirmed':
      case 'payment':
        return Icons.check_circle_outline;
      case 'reminder':
        return Icons.access_time_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }

  Color get iconColor {
    switch (type.toLowerCase()) {
      case 'coupon_created':
      case 'coupon':
      case 'offer':
        return const Color(0xFF0094DA);
      case 'receipt_created':
      case 'receipt':
        return const Color(0xFF0094DA);
      case 'warning':
      case 'alert':
        return const Color(0xFFE03131);
      case 'event':
        return const Color(0xFF0094DA);
      case 'confirmed':
      case 'payment_confirmed':
      case 'payment':
        return const Color(0xFF34A853);
      case 'reminder':
        return const Color(0xFFF5A623);
      default:
        return const Color(0xFF667085);
    }
  }

  Color get iconBg {
    switch (type.toLowerCase()) {
      case 'coupon_created':
      case 'coupon':
      case 'offer':
        return const Color(0xFFE8F4FD);
      case 'receipt_created':
      case 'receipt':
        return const Color(0xFFE8F4FD);
      case 'warning':
      case 'alert':
        return const Color(0xFFFFF1F0);
      case 'event':
        return const Color(0xFFE8F4FD);
      case 'confirmed':
      case 'payment_confirmed':
      case 'payment':
        return const Color(0xFFE8F8EE);
      case 'reminder':
        return const Color(0xFFFFF8EC);
      default:
        return const Color(0xFFF2F4F7);
    }
  }

  factory NotificationModel.fromJson(Map<String, dynamic>? json) {
    return NotificationModel(
      id: (json?['_id'] ?? json?['id'] ?? '').toString(),
      type: (json?['type'] ?? '').toString(),
      title: (json?['title'] ?? '').toString(),
      message: (json?['message'] ?? json?['description'] ?? '').toString(),
      receiver: (json?['receiver'] ?? '').toString(),
      referenceId: (json?['referenceId'] ?? json?['linkId'] ?? '').toString(),
      role: (json?['role'] ?? '').toString(),
      v: json?['__v'] is int ? json!['__v'] : 0,
      isRead: json?['isRead'] == true,
      createdAt: DateTime.tryParse(json?['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(json?['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
      timeAgo: (json?['timeAgo'] ?? '').toString(),
    );
  }
}
