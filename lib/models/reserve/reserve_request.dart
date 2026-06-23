/// Request body for `POST /api/v2/my-stays/reserve`.
class ReserveRequest {
  final String? tenantId;
  final String? propertyId;
  final String? ownerId;
  final num? monthlyRent;
  final DateTime? moveInDate;
  final num? additionalMonthlyRent;
  final String? contingencies;
  final num? depositAmount;
  final bool termsAndConditions;
  final bool offerCancellationPolicy;
  final String? additionalNotes;
  final int? noOfOccupants;
  final String? howYouAddOccupants;
  final DateTime? offerDeadline;
  final String? agentId;
  final String? stayId;

  const ReserveRequest({
    this.tenantId,
    this.propertyId,
    this.ownerId,
    this.monthlyRent,
    this.moveInDate,
    this.additionalMonthlyRent,
    this.contingencies,
    this.depositAmount,
    this.termsAndConditions = false,
    this.offerCancellationPolicy = false,
    this.additionalNotes,
    this.noOfOccupants,
    this.howYouAddOccupants,
    this.offerDeadline,
    this.agentId,
    this.stayId,
  });

  Map<String, dynamic> toJson() => {
    "tenant_id": tenantId,
    "property_id": propertyId,
    "owner_id": ownerId,
    "monthly_rent": monthlyRent,
    "move_in_date": moveInDate?.toUtc().toIso8601String(),
    "additional_monthly_rent": additionalMonthlyRent,
    "contingencies": contingencies,
    "deposit_amount": depositAmount,
    "terms_and_conditions": termsAndConditions,
    "offer_cancellation_policy": offerCancellationPolicy,
    "additional_notes": additionalNotes,
    "no_of_occupants": noOfOccupants,
    "how_you_add_occupants": howYouAddOccupants,
    "offer_deadline": offerDeadline?.toUtc().toIso8601String(),
    if (agentId != null) "agent_id": agentId,
    if (stayId != null) "stay_id": stayId,
  };

  /// Payload for `PUT /my-stays/reserve/{id}` — only the fields the endpoint
  /// accepts. Null fields are omitted so the backend keeps their existing
  /// values instead of receiving (and rejecting) nulls.
  Map<String, dynamic> toUpdateJson() => {
    if (stayId != null) "stay_id": stayId,
    if (monthlyRent != null) "monthly_rent": monthlyRent,
    if (moveInDate != null)
      "move_in_date": moveInDate!.toUtc().toIso8601String(),
    if (additionalMonthlyRent != null)
      "additional_monthly_rent": additionalMonthlyRent,
    if (additionalNotes != null) "additional_notes": additionalNotes,
    if (contingencies != null) "contingencies": contingencies,
    if (noOfOccupants != null) "no_of_occupants": noOfOccupants,
    if (depositAmount != null) "deposit_amount": depositAmount,
    "terms_and_conditions": termsAndConditions,
    if (howYouAddOccupants != null) "how_you_add_occupants": howYouAddOccupants,
    "offer_cancellation_policy": offerCancellationPolicy,
    if (offerDeadline != null)
      "offer_deadline": offerDeadline!.toUtc().toIso8601String(),
    if (agentId != null) "agent_id": agentId,
  };
}
