class FeeResult {
  final double originalFee;
  final double discount;
  final double finalFee;
  final String policyName;

  const FeeResult({
    required this.originalFee,
    required this.discount,
    required this.finalFee,
    required this.policyName,
  });
}
