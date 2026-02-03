import 'package:rypm_app/app_pages/documents/cubit/documents_state.dart';
import 'package:rypm_app/app_pages/personal_information/cubit/personal_information_state.dart';
import 'package:rypm_app/utils/image_path.dart';

part 'enums.dart';
part 'models.dart';

class EventSchedulingState {
  final ConsultationType? selectedConsultationType;
  final MeetType? selectedMeetType;
  final InPersonEventLocationType? selectedInPersonEventLocationType;
  final List<RYPMOfficeLocation>? rypmOfficeLocations;
  final RYPMOfficeLocation? selectedRYPMOfficeLocation;
  final DateTime? selectedDateTime;
  final DateTime? selectedTimeSlot;
  final List<DateTime>? availableTimeSlots;
  final AddPropertyData? addPropertyData;

  EventSchedulingState({
    this.selectedConsultationType,
    this.selectedMeetType,
    this.selectedInPersonEventLocationType,
    this.rypmOfficeLocations,
    this.selectedRYPMOfficeLocation,
    this.selectedDateTime,
    this.selectedTimeSlot,
    this.availableTimeSlots = const [],
    this.addPropertyData,
  });

  EventSchedulingState copyWith({
    ConsultationType? selectedConsultationType,
    NullableValue<MeetType?>? selectedMeetType,
    NullableValue<InPersonEventLocationType?>?
    selectedInPersonEventLocationType,
    List<RYPMOfficeLocation>? rypmOfficeLocations,
    NullableValue<RYPMOfficeLocation?>? selectedRYPMOfficeLocation,
    NullableValue<DateTime?>? selectedDateTime,
    NullableValue<DateTime?>? selectedTimeSlot,
    List<DateTime>? availableTimeSlots,
    AddPropertyData? addPropertyData,
  }) {
    return EventSchedulingState(
      selectedConsultationType:
          selectedConsultationType ?? this.selectedConsultationType,
      selectedMeetType:
          selectedMeetType == null
              ? this.selectedMeetType
              : selectedMeetType.value,
      selectedInPersonEventLocationType:
          selectedInPersonEventLocationType == null
              ? this.selectedInPersonEventLocationType
              : selectedInPersonEventLocationType.value,
      rypmOfficeLocations: rypmOfficeLocations ?? this.rypmOfficeLocations,
      selectedRYPMOfficeLocation:
          selectedRYPMOfficeLocation == null
              ? this.selectedRYPMOfficeLocation
              : selectedRYPMOfficeLocation.value,
      selectedDateTime:
          selectedDateTime == null
              ? this.selectedDateTime
              : selectedDateTime.value,
      selectedTimeSlot:
          selectedTimeSlot == null
              ? this.selectedTimeSlot
              : selectedTimeSlot.value,
      availableTimeSlots: availableTimeSlots ?? this.availableTimeSlots,
      addPropertyData: addPropertyData ?? this.addPropertyData,
    );
  }
}

class AddPropertyData {
  final String? lat;
  final String? lng;
  final String? streetAddress;
  final String? city;
  final String? province;
  final String? postalCode;
  final String? country;
  final String? unitNumber;
  final bool? streetAddressIsDisabled;
  final bool? cityIsDisabled;
  final bool? provinceIsDisabled;
  final bool? postalCodeIsDisabled;
  final bool? countryIsDisabled;
  final bool? unitNumberIsDisabled;
  final ErrorMessage? streetAddressError;
  final ErrorMessage? cityError;
  final ErrorMessage? provinceError;
  final ErrorMessage? postalCodeError;
  final ErrorMessage? countryError;
  final ErrorMessage? locationError;
  final ErrorMessage? unitNumberError;

  AddPropertyData({
    this.lat,
    this.lng,
    this.streetAddress,
    this.city,
    this.province,
    this.postalCode,
    this.country,
    this.unitNumber,
    this.streetAddressIsDisabled = false,
    this.cityIsDisabled = false,
    this.provinceIsDisabled = false,
    this.postalCodeIsDisabled = false,
    this.countryIsDisabled = false,
    this.unitNumberIsDisabled = false,
    this.streetAddressError,
    this.cityError,
    this.provinceError,
    this.postalCodeError,
    this.countryError,
    this.unitNumberError,
    this.locationError,
  });

  AddPropertyData copyWith({
    String? lat,
    String? lng,
    String? streetAddress,
    String? city,
    String? province,
    String? postalCode,
    String? country,
    String? unitNumber,
    bool? streetAddressIsDisabled,
    bool? cityIsDisabled,
    bool? provinceIsDisabled,
    bool? postalCodeIsDisabled,
    bool? countryIsDisabled,
    bool? unitNumberIsDisabled,
    ErrorMessage? streetAddressError,
    ErrorMessage? cityError,
    ErrorMessage? provinceError,
    ErrorMessage? postalCodeError,
    ErrorMessage? countryError,
    ErrorMessage? unitNumberError,
    ErrorMessage? locationError,
  }) {
    return AddPropertyData(
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      streetAddress: streetAddress ?? this.streetAddress,
      city: city ?? this.city,
      province: province ?? this.province,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      unitNumber: unitNumber ?? this.unitNumber,
      streetAddressIsDisabled:
          streetAddressIsDisabled ?? this.streetAddressIsDisabled,
      cityIsDisabled: cityIsDisabled ?? this.cityIsDisabled,
      provinceIsDisabled: provinceIsDisabled ?? this.provinceIsDisabled,
      postalCodeIsDisabled: postalCodeIsDisabled ?? this.postalCodeIsDisabled,
      countryIsDisabled: countryIsDisabled ?? this.countryIsDisabled,
      unitNumberIsDisabled: unitNumberIsDisabled ?? this.unitNumberIsDisabled,
      streetAddressError: streetAddressError,
      cityError: cityError,
      provinceError: provinceError,
      postalCodeError: postalCodeError,
      countryError: countryError,
      unitNumberError: unitNumberError,
      locationError: locationError,
    );
  }
}
