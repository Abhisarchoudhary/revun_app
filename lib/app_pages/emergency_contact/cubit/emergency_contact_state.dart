class EmergencyContactState {
  final String? firstName;
  final String? surname;
  final String? email;
  final String? phoneNumber;
  final String? phoneCountryCode;
  final String? relationship;
  final String? phoneError;
  final bool isPhoneValid;
  final bool isEmailValid;
  final bool isLoading; // ✅ Added

  EmergencyContactState({
    this.firstName,
    this.surname,
    this.email,
    this.phoneNumber,
    this.phoneCountryCode,
    this.relationship,
    this.phoneError,
    this.isPhoneValid = false,
    this.isEmailValid = false,
    this.isLoading = false, // ✅ Default false
  });

  factory EmergencyContactState.initial() {
    return EmergencyContactState(isLoading: false);
  }

  EmergencyContactState copyWith({
    String? firstName,
    String? surname,
    String? email,
    String? phoneNumber,
    String? phoneCountryCode,
    String? relationship,
    String? phoneError,
    bool? isPhoneValid,
    bool? isEmailValid,
    bool? isLoading, // ✅ Added
  }) {
    return EmergencyContactState(
      firstName: firstName ?? this.firstName,
      surname: surname ?? this.surname,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      phoneCountryCode: phoneCountryCode ?? this.phoneCountryCode,
      relationship: relationship ?? this.relationship,
      phoneError: phoneError ?? this.phoneError,
      isPhoneValid: isPhoneValid ?? this.isPhoneValid,
      isEmailValid: isEmailValid ?? this.isEmailValid,
      isLoading: isLoading ?? this.isLoading, // ✅ Keep existing
    );
  }

  @override
  String toString() {
    return 'EmergencyContactState(firstName: $firstName, surname: $surname, email: $email, '
        'phone: $phoneCountryCode $phoneNumber, relationship: $relationship, '
        'isPhoneValid: $isPhoneValid, phoneError: $phoneError, '
        'isEmailValid: $isEmailValid, isLoading: $isLoading)';
  }
}
