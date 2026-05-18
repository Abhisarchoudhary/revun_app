enum RequestFundStatus { pending, accepted, declined, cancelled, paid }

class RequestFundPayload {
  final double amount;
  final String? reason;
  final RequestFundStatus status;
  final DateTime postedAt;
  final String recipientName;
  final String? recipientAvatarUrl;

  const RequestFundPayload({
    required this.amount,
    required this.reason,
    required this.status,
    required this.postedAt,
    required this.recipientName,
    this.recipientAvatarUrl,
  });

  RequestFundPayload copyWith({
    double? amount,
    String? reason,
    RequestFundStatus? status,
    DateTime? postedAt,
    String? recipientName,
    String? recipientAvatarUrl,
  }) {
    return RequestFundPayload(
      amount: amount ?? this.amount,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      postedAt: postedAt ?? this.postedAt,
      recipientName: recipientName ?? this.recipientName,
      recipientAvatarUrl: recipientAvatarUrl ?? this.recipientAvatarUrl,
    );
  }
}
