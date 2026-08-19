import 'package:flutter/material.dart';
import '../models/delivery_result.dart';
import 'base_notification_channel.dart';

class InAppChannel extends BaseNotificationChannel {
  @override
  String get name => 'In-App Notification';

  @override
  IconData get icon => Icons.notifications_active_rounded;

  @override
  DeliveryResult send(String recipient, String message) {
    return buildSuccessResult('In-app pop-up notification created for $recipient: "$message"');
  }
}
