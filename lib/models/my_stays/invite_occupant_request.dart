/// Request body for `POST /api/v2/my-stays/invite-occupant`.
///
/// Used when the person being added does NOT yet have a Revun account.
/// The backend creates a new account + linkage (status: PENDING) and sends
/// them a push notification.
class InviteOccupantRequest {
  final String firstName;
  final String lastName;
  final String? email;
  final String? mobileNumber;
  final String? countryCode;
  final String relationship;
  final String? gender;
  final String dateOfBirth;
  final bool hasSourceOfIncome;
  final num? monthlyIncome;
  final String tenantStayId;
  final String type;
  final String? leadTenantId;

  const InviteOccupantRequest({
    required this.firstName,
    required this.lastName,
    this.email,
    this.mobileNumber,
    this.countryCode,
    required this.relationship,
    this.gender,
    required this.dateOfBirth,
    required this.hasSourceOfIncome,
    this.monthlyIncome,
    required this.tenantStayId,
    this.type = 'MY_STAYS',
    this.leadTenantId,
  });

  Map<String, dynamic> toJson() => {
    'first_name': firstName,
    'last_name': lastName,
    if (email != null) 'email': email,
    if (mobileNumber != null) 'mobile_number': mobileNumber,
    if (countryCode != null) 'country_code': countryCode,
    'relationship': relationship,
    if (gender != null) 'gender': gender,
    'date_of_birth': dateOfBirth,
    'has_source_of_income': hasSourceOfIncome,
    if (monthlyIncome != null) 'monthly_income': monthlyIncome,
    'tenant_stay_id': tenantStayId,
    'type': type,
    if (leadTenantId != null) 'lead_tenant_id': leadTenantId,
  };
}
