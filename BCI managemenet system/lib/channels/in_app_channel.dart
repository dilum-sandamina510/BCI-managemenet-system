import 'package:flutter/material.dart';
import '../core/interfaces/notification_channel.dart';
import '../models/delivery_result.dart';

class InAppChannel implements NotificationChannel {
  @override
  String get name => 'In-App Notification';

  @override
  IconData get icon => Icons.notifications_active_rounded;

  @override
  DeliveryResult send(String recipient, String message) {
    return DeliveryResult(
      success: true,
      message: 'In-app pop-up notification created for $recipient: "$message"',
      timestamp: DateTime.now(),
    );
  }
}
