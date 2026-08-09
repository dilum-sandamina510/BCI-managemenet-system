import '../core/interfaces/discount_policy.dart';

class EarlyPaymentDiscount implements DiscountPolicy {
  @override
  String get name => 'Early Payment Discount';

  @override
  String get description => '10% demonstration discount for upfront tuition settlement.';

  @override
  double discountFor(double fee) => fee * 0.10;
}
