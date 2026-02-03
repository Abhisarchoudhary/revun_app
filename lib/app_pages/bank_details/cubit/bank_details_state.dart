class BankDetailsState {
  final String? accountHolderName;
  final String? bankName;
  final String? institutionNumber;
  final String? transitNumber;
  final String? accountNumber;
  final String? branchAddress;
  final String? depositSlipBase64;
  final bool isFormValid;
  final bool isLoading;

  // Add error states for each field
  final bool hasAccountHolderNameError;
  final bool hasBankNameError;
  final bool hasInstitutionNumberError;
  final bool hasTransitNumberError;
  final bool hasAccountNumberError;
  final bool hasDepositSlipError;

  const BankDetailsState({
    this.accountHolderName,
    this.bankName,
    this.institutionNumber,
    this.transitNumber,
    this.accountNumber,
    this.branchAddress,
    this.depositSlipBase64,
    this.isFormValid = false,
    this.isLoading = false,
    this.hasAccountHolderNameError = false,
    this.hasBankNameError = false,
    this.hasInstitutionNumberError = false,
    this.hasTransitNumberError = false,
    this.hasAccountNumberError = false,
    this.hasDepositSlipError = false,
  });

  factory BankDetailsState.initial() {
    return const BankDetailsState(
      accountHolderName: '',
      bankName: '',
      institutionNumber: '',
      transitNumber: '',
      accountNumber: '',
      branchAddress: '',
      depositSlipBase64: '',
      isFormValid: false,
      isLoading: false,
      hasAccountHolderNameError: false,
      hasBankNameError: false,
      hasInstitutionNumberError: false,
      hasTransitNumberError: false,
      hasAccountNumberError: false,
      hasDepositSlipError: false,
    );
  }

  BankDetailsState copyWith({
    String? accountHolderName,
    String? bankName,
    String? institutionNumber,
    String? transitNumber,
    String? accountNumber,
    String? branchAddress,
    String? depositSlipBase64,
    bool? isFormValid,
    bool? isLoading,
    bool? hasAccountHolderNameError,
    bool? hasBankNameError,
    bool? hasInstitutionNumberError,
    bool? hasTransitNumberError,
    bool? hasAccountNumberError,
    bool? hasDepositSlipError,
  }) {
    return BankDetailsState(
      accountHolderName: accountHolderName ?? this.accountHolderName,
      bankName: bankName ?? this.bankName,
      institutionNumber: institutionNumber ?? this.institutionNumber,
      transitNumber: transitNumber ?? this.transitNumber,
      accountNumber: accountNumber ?? this.accountNumber,
      branchAddress: branchAddress ?? this.branchAddress,
      depositSlipBase64: depositSlipBase64 ?? this.depositSlipBase64,
      isFormValid: isFormValid ?? this.isFormValid,
      isLoading: isLoading ?? this.isLoading,
      hasAccountHolderNameError: hasAccountHolderNameError ?? this.hasAccountHolderNameError,
      hasBankNameError: hasBankNameError ?? this.hasBankNameError,
      hasInstitutionNumberError: hasInstitutionNumberError ?? this.hasInstitutionNumberError,
      hasTransitNumberError: hasTransitNumberError ?? this.hasTransitNumberError,
      hasAccountNumberError: hasAccountNumberError ?? this.hasAccountNumberError,
      hasDepositSlipError: hasDepositSlipError ?? this.hasDepositSlipError,
    );
  }
}