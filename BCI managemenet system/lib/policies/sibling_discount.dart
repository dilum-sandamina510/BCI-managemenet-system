import '../core/interfaces/discount_policy.dart';

class SiblingDiscount implements DiscountPolicy {
  @override
  String get name => 'Sibling Discount';

  @override
  String get description => '12% demonstration discount for concurrent sibling enrollment.';

  @override
  double discountFor(double fee) => fee * 0.12;
}
