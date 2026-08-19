import 'package:flutter/material.dart';
import '../models/delivery_result.dart';
import 'base_notification_channel.dart';

class SmsChannel extends BaseNotificationChannel {
  @override
  String get name => 'SMS';

  @override
  IconData get icon => Icons.textsms_rounded;

  @override
  DeliveryResult send(String recipient, String message) {
    return buildSuccessResult('SMS simulation dispatched to $recipient: "$message"');
  }
}
