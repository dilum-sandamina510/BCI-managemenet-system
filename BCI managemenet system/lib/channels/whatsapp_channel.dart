import 'package:flutter/material.dart';
import '../models/delivery_result.dart';
import 'base_notification_channel.dart';

class WhatsAppChannel extends BaseNotificationChannel {
  @override
  String get name => 'WhatsApp';

  @override
  IconData get icon => Icons.chat_bubble_rounded;

  @override
  DeliveryResult send(String recipient, String message) {
    return buildSuccessResult('WhatsApp business message delivered to $recipient: "$message"');
  }
}
