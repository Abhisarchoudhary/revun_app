class CanadianBank {
  final String id;
  final String name;
  final String logoAsset;

  const CanadianBank({
    required this.id,
    required this.name,
    required this.logoAsset,
  });
}

class BillPaymentPayload {
  final CanadianBank bank;
  final String referenceId;
  final DateTime paidAt;

  const BillPaymentPayload({
    required this.bank,
    required this.referenceId,
    required this.paidAt,
  });
}
