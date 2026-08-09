import 'package:flutter/material.dart';
import '../core/interfaces/notification_channel.dart';
import '../models/delivery_result.dart';

class WhatsAppChannel implements NotificationChannel {
  @override
  String get name => 'WhatsApp';

  @override
  IconData get icon => Icons.chat_bubble_rounded;

  @override
  DeliveryResult send(String recipient, String message) {
    return DeliveryResult(
      success: true,
      message: 'WhatsApp business message delivered to $recipient: "$message"',
      timestamp: DateTime.now(),
    );
  }
}
