class LeaveNoticeRequest {
  final String tenantId;
  final String propertyId;
  final String? ownerId;
  final String? address;
  final String? aptUnit;
  final String? streetAddress;
  final String? city;
  final String? province;
  final String? postalCode;
  final String? country;
  final String moveOutDate;
  final String reasonForLeaving;
  final String? writeReason;
  final String? landLordName;
  final String noticeType; // "N8" or "N11"
  final bool isN8FormSigned;
  final bool isN11FormSigned;

  const LeaveNoticeRequest({
    required this.tenantId,
    required this.propertyId,
    this.ownerId,
    this.address,
    this.aptUnit,
    this.streetAddress,
    this.city,
    this.province,
    this.postalCode,
    this.country,
    required this.moveOutDate,
    required this.reasonForLeaving,
    this.writeReason,
    this.landLordName,
    required this.noticeType,
    required this.isN8FormSigned,
    required this.isN11FormSigned,
  });

  Map<String, dynamic> toJson() => {
        'tenant_id': tenantId,
        'property_id': propertyId,
        if (ownerId != null) 'owner_id': ownerId,
        if (address != null) 'address': address,
        if (aptUnit != null) 'apt_unit': aptUnit,
        if (streetAddress != null) 'street_address': streetAddress,
        if (city != null) 'city': city,
        if (province != null) 'province': province,
        if (postalCode != null) 'postal_code': postalCode,
        if (country != null) 'country': country,
        'move_out_date': moveOutDate,
        'reason_for_leaving': reasonForLeaving,
        if (writeReason != null && writeReason!.isNotEmpty)
          'write_reason': writeReason,
        if (landLordName != null) 'land_lord_name': landLordName,
        'notice_type': noticeType,
        'is_n8_form_signed': isN8FormSigned,
        'is_n11_form_signed': isN11FormSigned,
      };
}
