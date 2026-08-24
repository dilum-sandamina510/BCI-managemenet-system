import '../core/interfaces/notification_channel.dart';
import '../channels/email_channel.dart';
import '../channels/sms_channel.dart';
import '../channels/in_app_channel.dart';
import '../channels/whatsapp_channel.dart';
import '../models/delivery_result.dart';
import '../services/notification_service.dart';

/// Controller handling business logic and channel coordination for Notifications in MVC.
class NotificationController {
  final NotificationService notificationService;

  NotificationController({required this.notificationService});

  /// Map of available channels.
  Map<String, NotificationChannel> getAvailableChannels() {
    return {
      'Email': EmailChannel(),
      'SMS': SmsChannel(),
      'In-App': InAppChannel(),
      'WhatsApp': WhatsAppChannel(),
    };
  }

  /// Dispatches single notification via selected channel.
  DeliveryResult sendNotification({
    required NotificationChannel channel,
    required String recipient,
    required String message,
  }) {
    return notificationService.notify(channel, recipient, message);
  }

  /// Dispatches notification by channel name lookup.
  DeliveryResult sendNotificationByName({
    required String channelName,
    required String recipient,
    required String message,
  }) {
    final channels = getAvailableChannels();
    final channel = channels[channelName] ?? EmailChannel();
    return notificationService.notify(channel, recipient, message);
  }
}
