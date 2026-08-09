import 'package:flutter/material.dart';
import '../../core/interfaces/notification_channel.dart';
import '../../channels/email_channel.dart';
import '../../channels/sms_channel.dart';
import '../../channels/in_app_channel.dart';
import '../../channels/whatsapp_channel.dart';
import '../../services/notification_service.dart';
import '../../models/delivery_result.dart';
import '../../theme/app_theme.dart';

class NotificationView extends StatefulWidget {
  const NotificationView({super.key});

  @override
  State<NotificationView> createState() => _NotificationViewState();
}

class _NotificationViewState extends State<NotificationView> {
  final _recipientController = TextEditingController(text: 'sarah.j@bci.edu');
  final _messageController = TextEditingController(
    text: 'Your BCI Management System assignment practical session begins at 10:00 AM.',
  );
  final _service = NotificationService();

  final List<NotificationChannel> _channels = [
    EmailChannel(),
    SmsChannel(),
    InAppChannel(),
    WhatsAppChannel(),
  ];

  late NotificationChannel _selectedChannel = _channels.first;
  DeliveryResult? _result;

  void _send() {
    setState(() {
      _result = _service.notify(
        _selectedChannel,
        _recipientController.text,
        _messageController.text,
      );
    });
  }

  @override
  void dispose() {
    _recipientController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        // Header Banner
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.secondary, AppColors.accent],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.secondary.withValues(alpha: 0.3),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.mark_email_read_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Liskov Substitution Principle (LSP) Demo',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        Text(
                          'Student Notification Channel Dispatcher',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Core Idea: NotificationService accepts any NotificationChannel subtype (Email, SMS, In-App, WhatsApp) interchangeably. Subtypes follow the same contract without requiring type checks or throwing UnsupportedError.',
                style: TextStyle(color: Colors.white, fontSize: 12, height: 1.4),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Channel Selection Card
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select Notification Channel (Subtype)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _channels.map((channel) {
                      final isSelected = _selectedChannel.name == channel.name;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          selected: isSelected,
                          showCheckmark: false,
                          avatar: Icon(
                            channel.icon,
                            size: 18,
                            color: isSelected ? Colors.white : AppColors.primary,
                          ),
                          label: Text(channel.name),
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          onSelected: (_) {
                            setState(() {
                              _selectedChannel = channel;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _recipientController,
                  decoration: InputDecoration(
                    labelText: 'Recipient Contact / Email',
                    hintText: 'Enter student email or phone number',
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _messageController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Notification Message',
                    hintText: 'Enter message text',
                    prefixIcon: const Icon(Icons.message_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _send,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: Icon(_selectedChannel.icon),
                    label: Text('Send Notification via ${_selectedChannel.name}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Delivery Result Card
        if (_result != null)
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: (_result!.success ? AppColors.accent : AppColors.danger).withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _result!.success ? Icons.check_circle_rounded : Icons.error_rounded,
                      color: _result!.success ? AppColors.accent : AppColors.danger,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _result!.success ? 'Notification Delivered' : 'Delivery Failed',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _result!.success ? AppColors.accent : AppColors.danger,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _result!.message,
                          style: const TextStyle(fontSize: 13, height: 1.4),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Timestamp: ${_result!.timestamp.toString().split('.')[0]}',
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
