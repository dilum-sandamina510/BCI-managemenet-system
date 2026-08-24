import '../core/interfaces/discount_policy.dart';
import '../models/fee_result.dart';
import '../policies/early_payment_discount.dart';
import '../policies/merit_discount.dart';
import '../policies/no_discount.dart';
import '../policies/sibling_discount.dart';
import '../policies/staff_child_discount.dart';
import '../services/fee_calculator_service.dart';

/// Controller handling business logic and coordination for Fee Calculation in MVC.
class FeeCalculatorController {
  final FeeCalculatorService feeCalculatorService;

  FeeCalculatorController({required this.feeCalculatorService});

  /// Coordinates fee calculation using a DiscountPolicy instance.
  FeeResult calculateFee({
    required double baseFee,
    required DiscountPolicy policy,
  }) {
    return feeCalculatorService.calculate(fee: baseFee, policy: policy);
  }

  /// Coordinates fee calculation using a policy name.
  FeeResult calculateFeeByName({
    required double baseFee,
    required String policyName,
  }) {
    DiscountPolicy policy;
    switch (policyName) {
      case 'Merit Discount':
        policy = MeritDiscount();
        break;
      case 'Staff Child Discount':
        policy = StaffChildDiscount();
        break;
      case 'Early Payment Discount':
        policy = EarlyPaymentDiscount();
        break;
      case 'Sibling Discount':
        policy = SiblingDiscount();
        break;
      case 'No Discount':
      default:
        policy = NoDiscount();
        break;
    }

    return feeCalculatorService.calculate(fee: baseFee, policy: policy);
  }
}
