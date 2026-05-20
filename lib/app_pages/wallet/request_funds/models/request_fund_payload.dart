enum RequestFundStatus {
  pending,
  accepted,
  declined,
  cancelled,
  paid,
  repaid,
  inProcess,
}

class RequestFundPayload {
  final double amount;
  final String? reason;
  final RequestFundStatus status;
  final DateTime postedAt;
  final String recipientName;
  final String? recipientAvatarUrl;
  final DateTime? repayBy;
  final DateTime? declinedAt;
  final double? repaidAmount;
  final String? referenceId;
  final String? requestedByName;
  final String? requestedByAvatarUrl;
  final bool autoPay;

  const RequestFundPayload({
    required this.amount,
    required this.reason,
    required this.status,
    required this.postedAt,
    required this.recipientName,
    this.recipientAvatarUrl,
    this.repayBy,
    this.declinedAt,
    this.repaidAmount,
    this.referenceId,
    this.requestedByName,
    this.requestedByAvatarUrl,
    this.autoPay = false,
  });

  RequestFundPayload copyWith({
    double? amount,
    String? reason,
    RequestFundStatus? status,
    DateTime? postedAt,
    String? recipientName,
    String? recipientAvatarUrl,
    DateTime? repayBy,
    DateTime? declinedAt,
    double? repaidAmount,
    String? referenceId,
    String? requestedByName,
    String? requestedByAvatarUrl,
    bool? autoPay,
  }) {
    return RequestFundPayload(
      amount: amount ?? this.amount,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      postedAt: postedAt ?? this.postedAt,
      recipientName: recipientName ?? this.recipientName,
      recipientAvatarUrl: recipientAvatarUrl ?? this.recipientAvatarUrl,
      repayBy: repayBy ?? this.repayBy,
      declinedAt: declinedAt ?? this.declinedAt,
      repaidAmount: repaidAmount ?? this.repaidAmount,
      referenceId: referenceId ?? this.referenceId,
      requestedByName: requestedByName ?? this.requestedByName,
      requestedByAvatarUrl: requestedByAvatarUrl ?? this.requestedByAvatarUrl,
      autoPay: autoPay ?? this.autoPay,
    );
  }
}
