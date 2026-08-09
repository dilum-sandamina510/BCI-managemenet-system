import 'package:flutter/material.dart';
import '../core/interfaces/notification_channel.dart';
import '../models/delivery_result.dart';

class EmailChannel implements NotificationChannel {
  @override
  String get name => 'Email';

  @override
  IconData get icon => Icons.email_rounded;

  @override
  DeliveryResult send(String recipient, String message) {
    return DeliveryResult(
      success: true,
      message: 'Email simulation sent successfully to $recipient: "$message"',
      timestamp: DateTime.now(),
    );
  }
}
