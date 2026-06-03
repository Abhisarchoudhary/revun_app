class PayableItem {
  final String id;
  final String label;
  final double originalAmount;
  double amount;
  bool selected;

  /// When false the row cannot be toggled or edited by the user — its amount is
  /// derived automatically (e.g. tax). Such items are always included.
  final bool selectable;

  PayableItem({
    required this.id,
    required this.label,
    required this.originalAmount,
    double? amount,
    this.selected = true,
    this.selectable = true,
  }) : amount = amount ?? originalAmount;
}
