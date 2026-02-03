import 'package:rypm_app/app_pages/documents/cubit/documents_state.dart';
import 'package:rypm_app/app_pages/personal_information/cubit/personal_information_state.dart';
import 'package:rypm_app/models/property/similar_property_response.dart';
import 'package:rypm_app/models/property_details_model.dart';
import 'package:rypm_app/models/tour_and_task/tour_and_task.dart';
import 'package:rypm_app/models/tour_and_task/tour_slots.dart';
import 'package:rypm_app/models/tour_and_task/tour_user_details.dart';

enum TourType { virtual, inPerson }

class ScheduleTourState {

  static const _unset = Object();


  final String? propertyId;
  final PropertyDetailsModel? propertyDetails;
  final bool isLoading;
  final String errorMessage;
  final TourType? selectedTourType;
  final int stepOfBooking;
  final DateTime? selectedDate;
  final DateTime? selectedTimeSlot;
  final bool justCheckLoading;
  final String? selectedCreditScore;
  final List<String>? availableCreditScores;
  final String? selectedOccupation;
  final List<String>? availableOccupations;
  final String? selectedSourceOfIncome;
  final String? selectedServiceProvided;
  final String? selectedGovernmentProgram;
  final String? selectedSchoolName;
  final List<String>? availableSourcesOfIncome;
  final String? monthlyIncome;
  final DateTime? preferredMoveInDate;
  final ErrorMessage? monthlyIncomeError;
  final ErrorMessage? creditScoreError;
  final ErrorMessage? occupationError;
  final ErrorMessage? moveInDateError;
  final ErrorMessage? sourceOfIncomeError;
  final TourSlotsResponse? tourSlotsResponse;
  final String? agentId;
  final UpdatedTourResponse? createTourResponse;
  final SimilarPropertiesResponse? similarPropertiesResponse;
  final TourUserDataResponse? tourUserDataResponse;
  final List<Map<String, dynamic>> sourceOfIncomeList;

  ScheduleTourState({
    this.propertyId,
    this.propertyDetails,
    this.isLoading = false,
    this.errorMessage = '',
    this.selectedTourType,
    this.stepOfBooking = 1,
    this.selectedDate,
    this.selectedTimeSlot,
    this.justCheckLoading = false,
    this.selectedCreditScore,
    this.availableCreditScores,
    this.selectedOccupation,
    this.availableOccupations,
    this.monthlyIncome,
    this.preferredMoveInDate,
    this.selectedSourceOfIncome,
    this.selectedServiceProvided,
    this.selectedGovernmentProgram,
    this.selectedSchoolName,
    this.availableSourcesOfIncome,
    this.monthlyIncomeError,
    this.creditScoreError,
    this.occupationError,
    this.moveInDateError,
    this.sourceOfIncomeError,
    this.tourSlotsResponse,
    this.agentId,
    this.createTourResponse,
    this.similarPropertiesResponse,
    this.tourUserDataResponse,
    this.sourceOfIncomeList =  const [],
  });

  ScheduleTourState copyWith({
    String? propertyId,
    PropertyDetailsModel? propertyDetails,
    bool? isLoading,
    String? errorMessage,
    TourType? selectedTourType,
    int? stepOfBooking,
    DateTime? selectedDate,
    NullableValue<DateTime>? selectedTimeSlot,
    String? agentId,
    bool? justCheckLoading,
    String? selectedCreditScore,
    List<String>? availableCreditScores,
    Object? selectedOccupation = _unset,
    List<String>? availableOccupations,
    Object? monthlyIncome = _unset,
    DateTime? preferredMoveInDate,
    Object? selectedSourceOfIncome = _unset,
    Object? selectedServiceProvided = _unset,
    Object? selectedGovernmentProgram = _unset,
    Object? selectedSchoolName = _unset,
    List<String>? availableSourcesOfIncome,
    ErrorMessage? monthlyIncomeError,
    ErrorMessage? creditScoreError,
    ErrorMessage? occupationError,
    ErrorMessage? moveInDateError,
    ErrorMessage? sourceOfIncomeError,
    TourSlotsResponse? tourSlotsResponse,
    UpdatedTourResponse? createTourResponse,
    SimilarPropertiesResponse? similarPropertiesResponse,
    TourUserDataResponse? tourUserDataResponse,
    List<Map<String, dynamic>>? sourceOfIncomeList,
  }) {
    return ScheduleTourState(
      propertyId: propertyId ?? this.propertyId,
      propertyDetails: propertyDetails ?? this.propertyDetails,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      selectedTourType: selectedTourType ?? this.selectedTourType,
      stepOfBooking: stepOfBooking ?? this.stepOfBooking,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedTimeSlot:
          selectedTimeSlot != null
              ? selectedTimeSlot.value
              : this.selectedTimeSlot,
      agentId: agentId ?? this.agentId,
      justCheckLoading: justCheckLoading ?? this.justCheckLoading,
      selectedCreditScore: selectedCreditScore ?? this.selectedCreditScore,
      availableCreditScores:
          availableCreditScores ?? this.availableCreditScores,
      selectedOccupation: identical(selectedOccupation, _unset)
          ? this.selectedOccupation
          : selectedOccupation as String?,
      availableOccupations: availableOccupations ?? this.availableOccupations,
      // monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      monthlyIncome: identical(monthlyIncome, _unset)
          ? this.monthlyIncome
          : monthlyIncome as String?,
      preferredMoveInDate: preferredMoveInDate ?? this.preferredMoveInDate,
      // selectedSourceOfIncome:
      //     selectedSourceOfIncome ?? this.selectedSourceOfIncome,
      selectedSourceOfIncome: identical(selectedSourceOfIncome, _unset)
          ? this.selectedSourceOfIncome
          : selectedSourceOfIncome as String?,
      selectedServiceProvided:
          identical(selectedServiceProvided, _unset)
              ? this.selectedServiceProvided
              : selectedServiceProvided as String?,
      selectedGovernmentProgram:
          identical(selectedGovernmentProgram, _unset)
              ? this.selectedGovernmentProgram
              : selectedGovernmentProgram as String?,
      selectedSchoolName:
          identical(selectedSchoolName, _unset)
              ? this.selectedSchoolName
              : selectedSchoolName as String?,
      availableSourcesOfIncome:
          availableSourcesOfIncome ?? this.availableSourcesOfIncome,
      monthlyIncomeError: monthlyIncomeError,
      creditScoreError: creditScoreError,
      occupationError: occupationError,
      moveInDateError: moveInDateError,
      sourceOfIncomeError: sourceOfIncomeError,
      tourSlotsResponse: tourSlotsResponse ?? this.tourSlotsResponse,
      createTourResponse: createTourResponse ?? this.createTourResponse,
      similarPropertiesResponse:
          similarPropertiesResponse ?? this.similarPropertiesResponse,
      tourUserDataResponse: tourUserDataResponse ?? this.tourUserDataResponse,
      sourceOfIncomeList: sourceOfIncomeList ?? this.sourceOfIncomeList,
    );
  }
}
