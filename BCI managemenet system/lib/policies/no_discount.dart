import '../core/interfaces/discount_policy.dart';

class NoDiscount implements DiscountPolicy {
  @override
  String get name => 'No Discount';

  @override
  String get description => 'Standard programme fee without discounts.';

  @override
  double discountFor(double fee) => 0.0;
}
