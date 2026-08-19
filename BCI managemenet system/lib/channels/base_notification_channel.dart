import '../core/interfaces/notification_channel.dart';
import '../models/delivery_result.dart';

/// Base notification channel to eliminate duplicate DeliveryResult formatting logic (DRY).
abstract class BaseNotificationChannel implements NotificationChannel {
  DeliveryResult buildSuccessResult(String messageText) {
    return DeliveryResult(
      success: true,
      message: messageText,
      timestamp: DateTime.now(),
    );
  }
}
