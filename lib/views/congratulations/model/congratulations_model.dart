class Congratulation {
  final String details;
  final String route;
  final String buttonText;
  final String type;
  final num? amount;

  Congratulation({
    required this.details,
    required this.route,
    this.buttonText = '',
    required this.type,
    this.amount,
  });
}
