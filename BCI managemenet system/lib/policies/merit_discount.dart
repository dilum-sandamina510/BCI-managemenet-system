import '../core/interfaces/discount_policy.dart';

class MeritDiscount implements DiscountPolicy {
  @override
  String get name => 'Merit Scholarship';

  @override
  String get description => '20% demonstration scholarship for top academic achievers.';

  @override
  double discountFor(double fee) => fee * 0.20;
}
