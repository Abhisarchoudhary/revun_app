/// Request body for `POST /api/v2/my-stays/add-occupant`.
class AddOccupantRequest {
  final String? occupantId;

  /// The logged-in tenant adding the occupant.
  final String? tenantId;
  final String? tenantStayId;
  final String type;

  const AddOccupantRequest({
    this.occupantId,
    this.tenantId,
    this.tenantStayId,
    this.type = 'MY_STAYS',
  });

  Map<String, dynamic> toJson() => {
    "occupant_id": occupantId,
    if (tenantId != null) "tenant_id": tenantId,
    if (tenantStayId != null) "tenant_stay_id": tenantStayId,
    "type": type,
  };
}
