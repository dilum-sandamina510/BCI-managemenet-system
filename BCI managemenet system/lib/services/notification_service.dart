import '../core/interfaces/notification_channel.dart';
import '../models/delivery_result.dart';

/// High-level module demonstrating Dependency Inversion Principle (DIP) and Liskov Substitution Principle (LSP).
/// It depends ONLY on the NotificationChannel abstraction, allowing any valid channel subtype to be passed in.
class NotificationService {
  DeliveryResult notify(
    NotificationChannel channel,
    String recipient,
    String message,
  ) {
    final cleanRecipient = recipient.trim();
    final cleanMessage = message.trim();

    if (cleanRecipient.isEmpty || cleanMessage.isEmpty) {
      return DeliveryResult(
        success: false,
        message: 'Recipient and message cannot be empty.',
        timestamp: DateTime.now(),
      );
    }

    return channel.send(cleanRecipient, cleanMessage);
  }
}
