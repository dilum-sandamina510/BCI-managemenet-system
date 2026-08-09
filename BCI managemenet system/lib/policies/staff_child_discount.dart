import '../core/interfaces/discount_policy.dart';

class StaffChildDiscount implements DiscountPolicy {
  @override
  String get name => 'Staff Child Discount';

  @override
  String get description => '15% demonstration discount for children of university staff.';

  @override
  double discountFor(double fee) => fee * 0.15;
}
