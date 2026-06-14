import 'package:revun/app_pages/personal_information/cubit/personal_information_state.dart'
    show ErrorMessage;

enum SourceOfIncomeType {
  employed("Employed"),
  selfEmployed('Self-employed'),
  governmentAssistance('Government Assistance'),
  studentNoIncome('Student - No Income'),
  studentSupported('Student - Supported by parents or osap');

  final String label;
  const SourceOfIncomeType(this.label);
}

class SourceOfIncomeState {
  final String? currentEditingId;
  final List<String>? occupationList;
  final List<String>? serviceProviderList;
  final List<String>? governmentProgramList;

  final List<SourceOfIncomeData>? sourceOfIncomeList;

  SourceOfIncomeType? sourceOfIncomeType;

  final String? currentRole;
  final String? occupation;
  final DateTime? startDate;
  final String? monthlyIncome;

  final ErrorMessage? sourceOfIncomeError;
  final ErrorMessage? occupationError;
  final ErrorMessage? monthlyIncomeError;
  final ErrorMessage? startDateError;
  final ErrorMessage? currentRoleError;
  final ErrorMessage? governmentProgramError;
  final String? serviceProvider;
  final ErrorMessage? serviceProviderError;

  final String? governmentProgram;
  final String? employer;
  final String? manager;
  final String? countryCode;
  final String? phoneNumber;
  final String? email;
  final String? phoneErrorText;
  final String? schoolName;
  final bool? isEmailValid;

  /// True while a form step is being SUBMITTED (drives the Next/Save button
  /// spinner). Kept separate from [isListLoading] so loading the saved-income
  /// list never makes the submit button look busy.
  final bool? isLoading;

  /// True while the saved-income list is being (re)loaded from the API. Drives
  /// the list view's loader only — not the submit button.
  final bool? isListLoading;
  final String? errorMessage;
  final bool? isFirstSave;
  final bool? isPhoneButtonEnabled;
  SourceOfIncomeState({
    this.currentEditingId,
    this.sourceOfIncomeError,
    this.occupationError,
    this.monthlyIncomeError,
    this.startDateError,
    this.currentRoleError,
    this.serviceProviderError,
    this.currentRole,
    this.occupationList,
    this.governmentProgramList,
    this.serviceProviderList,
    this.governmentProgramError,
    this.monthlyIncome,
    this.occupation,
    this.governmentProgram,
    this.serviceProvider,
    this.manager,
    this.countryCode,
    this.phoneNumber,
    this.email,
    this.employer,
    this.phoneErrorText = '',
    this.startDate,
    this.schoolName = '',
    this.sourceOfIncomeType,
    this.isEmailValid = false,
    this.sourceOfIncomeList = const [],
    this.isLoading = false,
    this.isListLoading = false,
    this.errorMessage,
    this.isFirstSave = true,
    this.isPhoneButtonEnabled = false,
  });

  SourceOfIncomeState copyWith({
    String? currentEditingId,
    ErrorMessage? sourceOfIncomeError,
    ErrorMessage? occupationError,
    ErrorMessage? monthlyIncomeError,
    ErrorMessage? startDateError,
    ErrorMessage? currentRoleError,
    ErrorMessage? serviceProviderError,
    ErrorMessage? governmentProgramError,
    String? currentRole,
    List<String>? occupationList,
    List<String>? governmentProgramList,
    List<String>? serviceProviderList,
    String? monthlyIncome,
    String? occupation,
    String? governmentProgram,
    String? serviceProvider,
    String? source,
    String? manager,
    String? countryCode,
    String? phoneNumber,
    String? email,
    String? employer,
    String? phoneErrorText,
    DateTime? startDate,
    String? schoolName,
    SourceOfIncomeType? sourceOfIncomeType,
    bool? isEmailValid,
    List<SourceOfIncomeData>? sourceOfIncomeList,
    bool? isLoading,
    bool? isListLoading,
    String? errorMessage,
    bool? isFirstSave,
    bool? isPhoneButtonEnabled,
  }) {
    return SourceOfIncomeState(
      currentEditingId: currentEditingId ?? this.currentEditingId,
      sourceOfIncomeError: sourceOfIncomeError,
      occupationError: occupationError,
      monthlyIncomeError: monthlyIncomeError,
      startDateError: startDateError,
      currentRoleError: currentRoleError,
      serviceProviderError: serviceProviderError,
      governmentProgramError: governmentProgramError,
      currentRole: currentRole ?? this.currentRole,
      occupationList: occupationList ?? this.occupationList,
      governmentProgramList:
          governmentProgramList ?? this.governmentProgramList,
      serviceProviderList: serviceProviderList ?? this.serviceProviderList,
      sourceOfIncomeList: sourceOfIncomeList ?? this.sourceOfIncomeList,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      serviceProvider: serviceProvider ?? this.serviceProvider,
      occupation: occupation ?? this.occupation,
      governmentProgram: governmentProgram ?? this.governmentProgram,
      manager: manager ?? this.manager,
      countryCode: countryCode ?? this.countryCode,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      employer: employer ?? this.employer,
      phoneErrorText: phoneErrorText ?? this.phoneErrorText,
      startDate: startDate ?? this.startDate,
      sourceOfIncomeType: sourceOfIncomeType ?? this.sourceOfIncomeType,
      schoolName: schoolName ?? this.schoolName,
      isEmailValid: isEmailValid ?? this.isEmailValid,
      isLoading: isLoading ?? this.isLoading,
      isListLoading: isListLoading ?? this.isListLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      isFirstSave: isFirstSave ?? this.isFirstSave,
      isPhoneButtonEnabled: isPhoneButtonEnabled ?? this.isPhoneButtonEnabled,
    );
  }
}

class SourceOfIncomeData {
  final String? id;
  final SourceOfIncomeType sourceOfIncomeType;
  final String? currentRole;
  final String? monthlyIncome;
  final String? occupation;
  final String? serviceProvider;
  final String? governmentProgram;
  final String? employer;
  final String? manager;
  final String? countryCode;
  final String? phoneNumber;
  final String? email;
  final DateTime? startDate;
  final String? schoolName;

  SourceOfIncomeData({
    this.id,
    required this.sourceOfIncomeType,
    this.currentRole,
    this.monthlyIncome,
    this.occupation,
    this.serviceProvider,
    this.governmentProgram,
    this.employer,
    this.manager,
    this.countryCode,
    this.phoneNumber,
    this.email,
    this.startDate,
    this.schoolName,
  });

  @override
  String toString() {
    return 'SourceOfIncomeData{sourceOfIncomeType: $sourceOfIncomeType, currentRole: $currentRole, monthlyIncome: $monthlyIncome, occupation: $occupation, serviceProvider: $serviceProvider, governmentProgram: $governmentProgram, employer: $employer, manager: $manager, countryCode: $countryCode, phoneNumber: $phoneNumber, email: $email, startDate: $startDate, schoolName: $schoolName}';
  }
}
