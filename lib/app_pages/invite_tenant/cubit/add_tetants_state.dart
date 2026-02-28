import '../../personal_information/cubit/personal_information_state.dart';

class TenantInformationState {

  final bool isLoading;
  final String? selectedGender;
  final List<String>? genderList;
  final ErrorMessage? genderError;
  final String? selectedMaritalStatus;
  final List<String>? maritalStatusList;
  final ErrorMessage? maritalStatusError;
  final String? selectedCreditScore;
  final List<String>? creditScoreList;

  final ErrorMessage? creditScoreError;


  TenantInformationState({

    this.isLoading = false,
    this.selectedGender,
    this.selectedMaritalStatus,
    this.selectedCreditScore,
    this.genderError,
    this.maritalStatusError,
    this.creditScoreError,
    this.genderList,
    this.maritalStatusList,
    this.creditScoreList,

  });

  TenantInformationState copyWith({
    String? countryCode,
    String? phone,
    String? email,
    String? firstName,
    String? middleName,
    String? surname,
    ErrorMessage? phoneError,
    ErrorMessage? emailError,
    ErrorMessage? firstNameError,
    ErrorMessage? middleNameError,
    ErrorMessage? surnameError,
    bool? isLoading,
    String? selectedGender,
    String? selectedMaritalStatus,
    String? selectedCreditScore,
    ErrorMessage? genderError,
    ErrorMessage? maritalStatusError,
    ErrorMessage? creditScoreError,
    List<String>? genderList,
    List<String>? maritalStatusList,
    List<String>? creditScoreList,
    List<String>? governmentIdList,
    String? governmentIdName,
    ErrorMessage? governmentIdNameError,
    String? governmentId,
    ErrorMessage? governmentIdError,
    String? socialInsuranceNumber,
    ErrorMessage? socialInsuranceNumberError,
  }) {
    return TenantInformationState(

      isLoading: isLoading ?? this.isLoading,
      genderError: genderError,
      maritalStatusError: maritalStatusError,
      creditScoreError: creditScoreError,
      selectedGender: selectedGender ?? this.selectedGender,
      selectedMaritalStatus: selectedMaritalStatus ?? this.selectedMaritalStatus,
      selectedCreditScore: selectedCreditScore ?? this.selectedCreditScore,
      genderList: genderList ?? this.genderList,
      maritalStatusList: maritalStatusList ?? this.maritalStatusList,
     creditScoreList: creditScoreList ?? this.creditScoreList,
    );
  }
}