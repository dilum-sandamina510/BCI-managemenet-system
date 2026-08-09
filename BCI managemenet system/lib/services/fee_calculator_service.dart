import '../core/interfaces/discount_policy.dart';
import '../models/fee_result.dart';

/// High-level module demonstrating Open/Closed Principle (OCP) and Dependency Inversion Principle (DIP).
/// FeeCalculatorService works with any DiscountPolicy abstraction without modifying its calculation method.
class FeeCalculatorService {
  FeeResult calculate({
    required double fee,
    required DiscountPolicy policy,
  }) {
    if (fee <= 0) {
      return FeeResult(
        originalFee: fee,
        discount: 0,
        finalFee: fee,
        policyName: policy.name,
      );
    }

    final rawDiscount = policy.discountFor(fee);
    final clampedDiscount = rawDiscount.clamp(0.0, fee).toDouble();
    final finalFee = fee - clampedDiscount;

    return FeeResult(
      originalFee: fee,
      discount: clampedDiscount,
      finalFee: finalFee,
      policyName: policy.name,
    );
  }
}
