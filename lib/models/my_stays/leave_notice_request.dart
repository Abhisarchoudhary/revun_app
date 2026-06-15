/// Body for the leave-notice upsert (`POST /my-stays/leave-notices`).
///
/// [tenantStayId] is the key field — the backend derives `property_id` /
/// `owner_id` from it. [status] is frontend-controlled (PENDING / COUNTERED /
/// ACCEPTED / DECLINED). For accept/decline, only [tenantStayId] + [status] are
/// required; for a counter-back, also send [moveOutDate] + status COUNTERED.
class LeaveNoticeRequest {
  final String tenantStayId;
  final String? tenantId;
  final String? propertyId;
  final String? ownerId;
  final String? address;
  final String? aptUnit;
  final String? streetAddress;
  final String? city;
  final String? province;
  final String? postalCode;
  final String? country;
  final String moveOutDate;
  final String? legalTerminationDate;
  final String reasonForLeaving;
  final String? writeReason;
  final String? landLordName;
  final String noticeType; // "N9" or "N11"
  final String status; // PENDING | COUNTERED | ACCEPTED | DECLINED
  final bool isN9FormSigned;
  final bool isN11FormSigned;

  const LeaveNoticeRequest({
    required this.tenantStayId,
    this.tenantId,
    this.propertyId,
    this.ownerId,
    this.address,
    this.aptUnit,
    this.streetAddress,
    this.city,
    this.province,
    this.postalCode,
    this.country,
    required this.moveOutDate,
    this.legalTerminationDate,
    required this.reasonForLeaving,
    this.writeReason,
    this.landLordName,
    required this.noticeType,
    this.status = 'PENDING',
    required this.isN9FormSigned,
    required this.isN11FormSigned,
  });

  Map<String, dynamic> toJson() => {
        'tenant_stay_id': tenantStayId,
        if (tenantId != null) 'tenant_id': tenantId,
        if (propertyId != null) 'property_id': propertyId,
        if (ownerId != null) 'owner_id': ownerId,
        if (address != null) 'address': address,
        if (aptUnit != null) 'apt_unit': aptUnit,
        if (streetAddress != null) 'street_address': streetAddress,
        if (city != null) 'city': city,
        if (province != null) 'province': province,
        if (postalCode != null) 'postal_code': postalCode,
        if (country != null) 'country': country,
        'move_out_date': moveOutDate,
        if (legalTerminationDate != null && legalTerminationDate!.isNotEmpty)
          'legal_termination_date': legalTerminationDate,
        'reason_for_leaving': reasonForLeaving,
        if (writeReason != null && writeReason!.isNotEmpty)
          'write_reason': writeReason,
        if (landLordName != null) 'land_lord_name': landLordName,
        'notice_type': noticeType,
        'status': status,
        'is_n9_form_signed': isN9FormSigned,
        'is_n11_form_signed': isN11FormSigned,
      };
}
