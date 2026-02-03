part of '../add_property_state.dart';

class PropertyAssessmentData {
  final PropertyAssessmentType? selectedPropertyAssessmentType;
  final DateTime? assessmentDate;
  final AvailableTimeSlot? assessmentTime;
  final OwnerAvailableOrNot? ownerAvailableOrNot;
  final KeyLocation? keyLocation;
  final String? keyCode;
  final TourSlotsData? tourSlotsData;

  PropertyAssessmentData({
    this.selectedPropertyAssessmentType,
    this.assessmentDate,
    this.assessmentTime,
    this.ownerAvailableOrNot,
    this.keyLocation,
    this.keyCode,
    this.tourSlotsData,
  });

  PropertyAssessmentData copyWith({
    NullableValue<PropertyAssessmentType>? selectedPropertyAssessmentType,
    NullableValue<DateTime>? assessmentDate,
    NullableValue<AvailableTimeSlot>? assessmentTime,
    NullableValue<OwnerAvailableOrNot>? ownerAvailableOrNot,
    NullableValue<KeyLocation>? keyLocation,
    NullableValue<String>? keyCode,
    TourSlotsData? tourSlotsData,
  }) {
    return PropertyAssessmentData(
      selectedPropertyAssessmentType:
          selectedPropertyAssessmentType != null
              ? selectedPropertyAssessmentType.value
              : this.selectedPropertyAssessmentType,
      assessmentDate:
          assessmentDate != null ? assessmentDate.value : this.assessmentDate,
      assessmentTime:
          assessmentTime != null ? assessmentTime.value : this.assessmentTime,
      ownerAvailableOrNot:
          ownerAvailableOrNot != null
              ? ownerAvailableOrNot.value
              : this.ownerAvailableOrNot,
      keyLocation: keyLocation != null ? keyLocation.value : this.keyLocation,
      keyCode: keyCode != null ? keyCode.value : this.keyCode,
      tourSlotsData: tourSlotsData ?? this.tourSlotsData,
    );
  }
}
