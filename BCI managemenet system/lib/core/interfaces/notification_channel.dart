import 'package:flutter/material.dart';
import '../../models/delivery_result.dart';

/// Abstraction for Liskov Substitution Principle (LSP) Demonstration
/// Subtypes can be substituted for the base abstraction without breaking behavior.
abstract class NotificationChannel {
  String get name;
  IconData get icon;
  DeliveryResult send(String recipient, String message);
}
