class AddTenantPersonalInformation1State {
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
  final bool isLoading; // Add loading state


  AddTenantPersonalInformation1State({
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
    this.isLoading = false, // Default to false


  });

  AddTenantPersonalInformation1State copyWith({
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
    bool? isLoading, // Add isLoading to copyWith

  }) {
    return AddTenantPersonalInformation1State(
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
      isLoading: isLoading ?? this.isLoading, // Copy isLoading


    );
  }
}

class ErrorMessage {
  final bool isError;
  final String message;

  ErrorMessage(this.isError, this.message);
}
