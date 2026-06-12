/// A resident who lives in the unit but does NOT have a tenant account.
/// Returned inside `my-stays/details` → data.tenants[].occupants[].
class StayNonAccountOccupant {
  final String? id;
  final String? firstName;
  final String? lastName;
  final String? gender;
  final String? residenceType;
  final String? relationship;
  final String? age;
  final String? maritalStatus;

  const StayNonAccountOccupant({
    this.id,
    this.firstName,
    this.lastName,
    this.gender,
    this.residenceType,
    this.relationship,
    this.age,
    this.maritalStatus,
  });

  String get displayName {
    final first = firstName?.trim() ?? '';
    final last = lastName?.trim() ?? '';
    if (first.isEmpty && last.isEmpty) return 'Occupant';
    if (last.isEmpty) return first;
    if (first.isEmpty) return last;
    return '$first $last';
  }

  factory StayNonAccountOccupant.fromJson(Map<String, dynamic> json) =>
      StayNonAccountOccupant(
        id: json['id']?.toString(),
        firstName: json['first_name']?.toString(),
        lastName: json['last_name']?.toString(),
        gender: json['gender']?.toString(),
        residenceType: json['residence_type']?.toString(),
        relationship: json['relationship']?.toString(),
        age: json['age']?.toString(),
        maritalStatus: json['marital_status']?.toString(),
      );
}
