/// Request body for `POST /api/v2/my-stays/occupants/respond`.
///
/// Used when the logged-in user wants to accept or decline an occupant invite.
/// After responding, the adder receives a push notification and the list
/// should be refreshed.
class OccupantRespondRequest {
  final String status;
  final String tenantStayId;

  const OccupantRespondRequest({
    required this.status,
    required this.tenantStayId,
  });

  Map<String, dynamic> toJson() => {
    'status': status,
    'tenant_stay_id': tenantStayId,
  };
}
