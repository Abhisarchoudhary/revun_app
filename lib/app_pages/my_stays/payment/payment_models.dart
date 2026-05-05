class PayableItem {
  final String id;
  final String label;
  final double originalAmount;
  double amount;
  bool selected;

  PayableItem({
    required this.id,
    required this.label,
    required this.originalAmount,
    double? amount,
    this.selected = true,
  }) : amount = amount ?? originalAmount;
}
