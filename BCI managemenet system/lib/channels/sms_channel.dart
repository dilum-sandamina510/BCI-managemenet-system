import 'package:flutter/material.dart';
import '../core/interfaces/notification_channel.dart';
import '../models/delivery_result.dart';

class SmsChannel implements NotificationChannel {
  @override
  String get name => 'SMS';

  @override
  IconData get icon => Icons.textsms_rounded;

  @override
  DeliveryResult send(String recipient, String message) {
    return DeliveryResult(
      success: true,
      message: 'SMS simulation dispatched to $recipient: "$message"',
      timestamp: DateTime.now(),
    );
  }
}
