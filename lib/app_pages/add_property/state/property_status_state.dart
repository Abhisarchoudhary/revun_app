part of '../add_property_state.dart';

class PropertyStatusData {
  final PropertyStatus? selectedPropertyStatus;
  final OccupantType? selectedOccupantType;
  final NoticePeriod? selectedNoticePeriod;
  final String? tenantFirstName;
  final String? tenantLastName;
  final String? tenantEmail;
  final PhoneNumber? tenantPhoneNumber;

  PropertyStatusData({
    this.selectedPropertyStatus,
    this.selectedOccupantType,
    this.selectedNoticePeriod,
    this.tenantFirstName,
    this.tenantLastName,
    this.tenantEmail,
    this.tenantPhoneNumber,
  });

  PropertyStatusData copyWith({
    NullableValue<PropertyStatus>? selectedPropertyStatus,
    NullableValue<OccupantType>? selectedOccupantType,
    NullableValue<NoticePeriod>? selectedNoticePeriod,
    String? tenantFirstName,
    String? tenantLastName,
    String? tenantEmail,
    PhoneNumber? tenantPhoneNumber,
  }) {
    return PropertyStatusData(
      selectedPropertyStatus:
          selectedPropertyStatus != null
              ? selectedPropertyStatus.value
              : this.selectedPropertyStatus,
      selectedOccupantType:
          selectedOccupantType != null
              ? selectedOccupantType.value
              : this.selectedOccupantType,
      selectedNoticePeriod:
          selectedNoticePeriod != null
              ? selectedNoticePeriod.value
              : this.selectedNoticePeriod,
      tenantFirstName: tenantFirstName ?? this.tenantFirstName,
      tenantLastName: tenantLastName ?? this.tenantLastName,
      tenantEmail: tenantEmail ?? this.tenantEmail,
      tenantPhoneNumber: tenantPhoneNumber ?? this.tenantPhoneNumber,
    );
  }
}
