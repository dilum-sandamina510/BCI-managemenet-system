import 'package:flutter/material.dart';
import '../models/delivery_result.dart';
import 'base_notification_channel.dart';

class EmailChannel extends BaseNotificationChannel {
  @override
  String get name => 'Email';

  @override
  IconData get icon => Icons.email_rounded;

  @override
  DeliveryResult send(String recipient, String message) {
    return buildSuccessResult('Email simulation sent successfully to $recipient: "$message"');
  }
}
