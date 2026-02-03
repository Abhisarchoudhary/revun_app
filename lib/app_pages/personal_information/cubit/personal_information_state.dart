class PersonalInformationState {
  final String? countryCode;
  final String? phone;
  final String? email;
  final String? firstName;
  final String? middleName;
  final String? surname;
  final ErrorMessage? phoneError;
  final ErrorMessage? emailError;
  final ErrorMessage? firstNameError;
  final ErrorMessage? middleNameError;
  final ErrorMessage? surnameError;
  final bool showEmailError;
  final bool showPhoneError;
  final bool isLoading; // Add loading state

  final String? selectedGender;
  final List<String>? genderList;
  final ErrorMessage? genderError;
  final String? selectedMaritalStatus;
  final List<String>? maritalStatusList;
  final ErrorMessage? maritalStatusError;
  final String? selectedCreditScore;
  final List<String>? creditScoreList;
  final List<String>? governmentIdList;
  final ErrorMessage? creditScoreError;
  final String? governmentIdName;
  final ErrorMessage? governmentIdNameError;
  final String? governmentId;
  final ErrorMessage? governmentIdError;
  final String? socialInsuranceNumber;
  final ErrorMessage? socialInsuranceNumberError;
  final DateTime? dateOfBirth;

  PersonalInformationState({
    this.countryCode,
    this.phone,
    this.email,
    this.firstName,
    this.middleName,
    this.surname,
    this.phoneError,
    this.emailError,
    this.firstNameError,
    this.middleNameError,
    this.surnameError,
    this.showEmailError = false,
    this.showPhoneError = false,
    this.isLoading = false, // Default to false

    this.selectedGender,
    this.selectedMaritalStatus,
    this.selectedCreditScore,
    this.genderError,
    this.maritalStatusError,
    this.creditScoreError,
    this.genderList,
    this.maritalStatusList,
    this.creditScoreList,
    this.governmentIdList,
    this.governmentIdName,
    this.governmentIdNameError,
    this.governmentId,
    this.governmentIdError,
    this.socialInsuranceNumber,
    this.socialInsuranceNumberError,
    this.dateOfBirth,
  });

  PersonalInformationState copyWith({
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
    bool? showEmailError,
    bool? showPhoneError,
    bool? isLoading, // Add isLoading to copyWith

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
    DateTime? dateOfBirth,
  }) {
    return PersonalInformationState(
      countryCode: countryCode ?? this.countryCode,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      surname: surname ?? this.surname,
      phoneError: phoneError,
      emailError: emailError,
      firstNameError: firstNameError,
      middleNameError: middleNameError,
      surnameError: surnameError,
      showEmailError: showEmailError ?? this.showEmailError,
      showPhoneError: showPhoneError ?? this.showPhoneError,
      isLoading: isLoading ?? this.isLoading, // Copy isLoading

      genderError: genderError,
      maritalStatusError: maritalStatusError,
      creditScoreError: creditScoreError,
      governmentIdNameError: governmentIdNameError,
      governmentIdError: governmentIdError,
      socialInsuranceNumberError: socialInsuranceNumberError,

      selectedGender: selectedGender ?? this.selectedGender,
      selectedMaritalStatus:
          selectedMaritalStatus ?? this.selectedMaritalStatus,
      selectedCreditScore: selectedCreditScore ?? this.selectedCreditScore,
      genderList: genderList ?? this.genderList,
      maritalStatusList: maritalStatusList ?? this.maritalStatusList,
      governmentIdList: governmentIdList ?? this.governmentIdList,
      creditScoreList: creditScoreList ?? this.creditScoreList,
      governmentIdName: governmentIdName ?? this.governmentIdName,
      governmentId: governmentId ?? this.governmentId,
      socialInsuranceNumber:
          socialInsuranceNumber ?? this.socialInsuranceNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    );
  }
}

class ErrorMessage {
  final bool isError;
  final String message;

  ErrorMessage(this.isError, this.message);
}
