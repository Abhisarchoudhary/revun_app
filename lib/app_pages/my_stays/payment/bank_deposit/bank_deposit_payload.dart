class BankDepositPayload {
  final double amount;
  final DateTime paymentDate;
  final String referenceId;
  final String receiptPath;

  const BankDepositPayload({
    required this.amount,
    required this.paymentDate,
    required this.referenceId,
    required this.receiptPath,
  });
}
