class ReferencesState {
  final String? firstName;
  final String? surname;
  final String? email;
  final String? phoneNumber;
  final String? phoneCountryCode;
  final String? relationship;
  final String? timeKnown;
  final String? phoneError;
  final bool isPhoneValid;
  final bool isEmailValid;
  final bool showFirstNameError;
  final bool showSurnameError;
  final bool showEmailError;
  final bool showPhoneError;
  final bool showRelationshipError;
  final bool isLoading; // ✅ Added

  ReferencesState({
    this.firstName,
    this.surname,
    this.email,
    this.phoneNumber,
    this.phoneCountryCode,
    this.relationship,
    this.timeKnown,
    this.phoneError,
    this.isPhoneValid = false,
    this.isEmailValid = false,
    this.showFirstNameError = false,
    this.showSurnameError = false,
    this.showEmailError = false,
    this.showPhoneError = false,
    this.showRelationshipError = false,
    this.isLoading = false, // ✅ Default
  });

  factory ReferencesState.initial() {
    return ReferencesState(
      isLoading: false,
    );
  }

  ReferencesState copyWith({
    String? firstName,
    String? surname,
    String? email,
    String? phoneNumber,
    String? phoneCountryCode,
    String? relationship,
    String? timeKnown,
    String? phoneError,
    bool? isPhoneValid,
    bool? isEmailValid,
    bool? showFirstNameError,
    bool? showSurnameError,
    bool? showEmailError,
    bool? showPhoneError,
    bool? showRelationshipError,
    bool? isLoading,
  }) {
    return ReferencesState(
      firstName: firstName ?? this.firstName,
      surname: surname ?? this.surname,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      phoneCountryCode: phoneCountryCode ?? this.phoneCountryCode,
      relationship: relationship ?? this.relationship,
      timeKnown: timeKnown ?? this.timeKnown,
      phoneError: phoneError ?? this.phoneError,
      isPhoneValid: isPhoneValid ?? this.isPhoneValid,
      isEmailValid: isEmailValid ?? this.isEmailValid,
      showFirstNameError: showFirstNameError ?? this.showFirstNameError,
      showSurnameError: showSurnameError ?? this.showSurnameError,
      showEmailError: showEmailError ?? this.showEmailError,
      showPhoneError: showPhoneError ?? this.showPhoneError,
      showRelationshipError: showRelationshipError ?? this.showRelationshipError,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  String toString() {
    return 'ReferencesState(firstName: $firstName, surname: $surname, email: $email, '
        'phone: $phoneCountryCode $phoneNumber, relationship: $relationship, '
        'isPhoneValid: $isPhoneValid, phoneError: $phoneError, '
        'isEmailValid: $isEmailValid, isLoading: $isLoading)';
  }
}
