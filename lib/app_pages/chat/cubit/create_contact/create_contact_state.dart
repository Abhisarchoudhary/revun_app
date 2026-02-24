class CreateContactState {
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String phoneCountryCode;
  final bool isPhoneValid;
  final String? phoneError;
  final bool syncToPhone;
  final bool isLoading;

  const CreateContactState({
    this.firstName = '',
    this.lastName = '',
    this.phoneNumber = '',
    this.phoneCountryCode = '+1',
    this.isPhoneValid = false,
    this.phoneError,
    this.syncToPhone = true,
    this.isLoading = false,
  });

  bool get isFormValid =>
      firstName.trim().isNotEmpty &&
      lastName.trim().isNotEmpty &&
      phoneNumber.trim().isNotEmpty &&
      isPhoneValid;

  CreateContactState copyWith({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? phoneCountryCode,
    bool? isPhoneValid,
    String? phoneError,
    bool? syncToPhone,
    bool? isLoading,
  }) {
    return CreateContactState(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      phoneCountryCode: phoneCountryCode ?? this.phoneCountryCode,
      isPhoneValid: isPhoneValid ?? this.isPhoneValid,
      phoneError: phoneError ?? this.phoneError,
      syncToPhone: syncToPhone ?? this.syncToPhone,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
