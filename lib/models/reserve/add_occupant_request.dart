/// Request body for `POST /api/v2/my-stays/add-occupant`.
class AddOccupantRequest {
  final String? occupantId;
  final String? tenantId;
  final String type;

  const AddOccupantRequest({
    this.occupantId,
    this.tenantId,
    this.type = 'MY_STAYS',
  });

  Map<String, dynamic> toJson() => {
    "occupant_id": occupantId,
    "tenant_id": tenantId,
    "type": type,
  };
}
