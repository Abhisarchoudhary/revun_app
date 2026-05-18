import 'package:revun/app_pages/wallet/request_funds/models/request_recipient.dart';

enum FundRequestStatus { unfinished, received, unpaid, sent }

enum FundRequestDirection { outgoing, incoming }

class FundRequestItem {
  final String id;
  final RequestRecipient counterparty;
  final double amount;
  final String? reason;
  final DateTime timestamp;
  final FundRequestStatus status;
  final FundRequestDirection direction;

  const FundRequestItem({
    required this.id,
    required this.counterparty,
    required this.amount,
    required this.timestamp,
    required this.status,
    required this.direction,
    this.reason,
  });
}
