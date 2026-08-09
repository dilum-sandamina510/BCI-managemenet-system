/// Abstraction for Open/Closed Principle (OCP) Demonstration
/// Software components are open for extension, closed for modification.
abstract class DiscountPolicy {
  String get name;
  String get description;
  double discountFor(double fee);
}
