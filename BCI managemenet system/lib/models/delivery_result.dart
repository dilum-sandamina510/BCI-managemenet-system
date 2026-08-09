class DeliveryResult {
  final bool success;
  final String message;
  final DateTime timestamp;

  const DeliveryResult({
    required this.success,
    required this.message,
    required this.timestamp,
  });
}
