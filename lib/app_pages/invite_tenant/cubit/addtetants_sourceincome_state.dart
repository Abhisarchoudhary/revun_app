import 'package:rypm_app/app_pages/personal_information/cubit/personal_information_state.dart'
    show ErrorMessage;

enum AddTetantSourceOfIncomeType {
  employed("Employed"),
  selfEmployed('Self Employed'),
  governmentAssistance('Government Assistance'),
  studentNoIncome('Student - No Income'),
  studentSupported('Student - Supported by OSAP');

  final String label;
  const AddTetantSourceOfIncomeType(this.label);
}

class AddTetantSourceOfIncomeState {
  final List<String>? occupationList;
  final List<String>? serviceProviderList;
  final List<String>? governmentProgramList;

  final List<AddTetantSourceOfIncomeData>? sourceOfIncomeList;

  AddTetantSourceOfIncomeType? sourceOfIncomeType;

  final String? currentRole;
  final String? occupation;
  final DateTime? startDate;
  final String? monthlyIncome;

  final ErrorMessage? sourceOfIncomeError;
  final ErrorMessage? occupationError;
  final ErrorMessage? monthlyIncomeError;
  final ErrorMessage? startDateError;
  final ErrorMessage? currentRoleError;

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

  AddTetantSourceOfIncomeState({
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
  });

  AddTetantSourceOfIncomeState copyWith({
    ErrorMessage? sourceOfIncomeError,
    ErrorMessage? occupationError,
    ErrorMessage? monthlyIncomeError,
    ErrorMessage? startDateError,
    ErrorMessage? currentRoleError,
    ErrorMessage? serviceProviderError,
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
    AddTetantSourceOfIncomeType? sourceOfIncomeType,
    bool? isEmailValid,
    List<AddTetantSourceOfIncomeData>? sourceOfIncomeList,
  }) {
    return AddTetantSourceOfIncomeState(
      sourceOfIncomeError: sourceOfIncomeError,
      occupationError: occupationError,
      monthlyIncomeError: monthlyIncomeError,
      startDateError: startDateError,
      currentRoleError: currentRoleError,
      serviceProviderError: serviceProviderError,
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
    );
  }
}

class AddTetantSourceOfIncomeData {
  final AddTetantSourceOfIncomeType sourceOfIncomeType;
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

  AddTetantSourceOfIncomeData({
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
