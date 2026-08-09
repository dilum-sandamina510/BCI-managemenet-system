import 'package:flutter/material.dart';
import '../../core/interfaces/discount_policy.dart';
import '../../policies/no_discount.dart';
import '../../policies/merit_discount.dart';
import '../../policies/staff_child_discount.dart';
import '../../policies/early_payment_discount.dart';
import '../../policies/sibling_discount.dart';
import '../../services/fee_calculator_service.dart';
import '../../models/fee_result.dart';
import '../../theme/app_theme.dart';

class FeeCalculatorView extends StatefulWidget {
  const FeeCalculatorView({super.key});

  @override
  State<FeeCalculatorView> createState() => _FeeCalculatorViewState();
}

class _FeeCalculatorViewState extends State<FeeCalculatorView> {
  final _feeController = TextEditingController(text: '120000');
  final _calculator = FeeCalculatorService();

  final List<DiscountPolicy> _policies = [
    NoDiscount(),
    MeritDiscount(),
    StaffChildDiscount(),
    EarlyPaymentDiscount(),
    SiblingDiscount(),
  ];

  late DiscountPolicy _selectedPolicy = _policies[1]; // Default Merit
  FeeResult? _result;
  String? _error;

  void _calculate() {
    final fee = double.tryParse(_feeController.text.trim());
    if (fee == null || fee <= 0) {
      setState(() {
        _error = 'Please enter a valid positive programme fee amount.';
        _result = null;
      });
      return;
    }

    setState(() {
      _error = null;
      _result = _calculator.calculate(fee: fee, policy: _selectedPolicy);
    });
  }

  @override
  void initState() {
    super.initState();
    _calculate();
  }

  @override
  void dispose() {
    _feeController.dispose();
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
              colors: [AppColors.primary, AppColors.secondary],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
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
                    child: const Icon(Icons.calculate_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Open/Closed Principle (OCP) Demo',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        Text(
                          'Student Fee Discount Calculator',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Core Idea: FeeCalculatorService is closed for modification but open for new discount extensions. Adding a new discount policy requires creating a new DiscountPolicy class without altering the calculation service.',
                style: TextStyle(color: Colors.white, fontSize: 12, height: 1.4),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Input Form Card
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Fee Calculation Inputs',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _feeController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Programme Fee (Rs.)',
                    hintText: 'Enter tuition amount',
                    prefixIcon: const Icon(Icons.payments_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    errorText: _error,
                  ),
                  onChanged: (_) => _calculate(),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<DiscountPolicy>(
                  value: _selectedPolicy,
                  decoration: InputDecoration(
                    labelText: 'Select Discount Policy',
                    prefixIcon: const Icon(Icons.card_membership_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: _policies
                      .map(
                        (policy) => DropdownMenuItem(
                          value: policy,
                          child: Text(policy.name),
                        ),
                      )
                      .toList(),
                  onChanged: (policy) {
                    if (policy != null) {
                      setState(() {
                        _selectedPolicy = policy;
                      });
                      _calculate();
                    }
                  },
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, size: 18, color: AppColors.secondary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _selectedPolicy.description,
                          style: const TextStyle(fontSize: 12, color: AppColors.secondary),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _calculate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.calculate_outlined),
                    label: const Text('Calculate Discount & Net Payable Fee', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Result Card
        if (_result != null)
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Fee Breakdown Summary',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _result!.policyName,
                          style: const TextStyle(
                            color: AppColors.accent,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  _buildResultRow('Original Programme Fee:', 'Rs. ${_result!.originalFee.toStringAsFixed(2)}', Colors.grey[700]!),
                  const SizedBox(height: 10),
                  _buildResultRow('Applied Discount (-):', 'Rs. ${_result!.discount.toStringAsFixed(2)}', AppColors.danger),
                  const Divider(height: 24),
                  _buildResultRow('Final Payable Fee:', 'Rs. ${_result!.finalFee.toStringAsFixed(2)}', AppColors.primary, isBold: true),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildResultRow(String title, String value, Color valueColor, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 18 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
