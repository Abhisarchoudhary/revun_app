import 'package:rypm_app/models/account_details/account_information_model.dart';

class AccountDetailsState {
  double personalInfoProgress;
  double currentResidenceProgress;
  double sourceOfIncomeProgress;
  double referencesProgress;
  double emergencyContactProgress;
  double vehiclesProgress;
  double petsProgress;
  double documentsProgress;
  double bankDetailsProgress;
  double introVideoProgress;
  bool isLoading;
  AccountData? accountData; // Store API data for auto-fill
  String? referenceTimeKnown;
  String? emergencyTimeKnown;

  AccountDetailsState({
    this.personalInfoProgress = 0.0,
    this.currentResidenceProgress = 0.0,
    this.sourceOfIncomeProgress = 0.0,
    this.referencesProgress = 0.0,
    this.emergencyContactProgress = 0.0,
    this.vehiclesProgress = 0.0,
    this.petsProgress = 0.0,
    this.documentsProgress = 0.0,
    this.bankDetailsProgress = 0.0,
    this.introVideoProgress = 0.0,
    this.isLoading = false,
    this.accountData,
    this.referenceTimeKnown,
    this.emergencyTimeKnown,
  });

  AccountDetailsState copyWith({
    double? personalInfoProgress,
    double? currentResidenceProgress,
    double? sourceOfIncomeProgress,
    double? referencesProgress,
    double? emergencyContactProgress,
    double? vehiclesProgress,
    double? petsProgress,
    double? documentsProgress,
    double? bankDetailsProgress,
    double? introVideoProgress,
    bool? isLoading,
    AccountData? accountData,
    String? referenceTimeKnown,
    String? emergencyTimeKnown,
  }) {
    return AccountDetailsState(
      personalInfoProgress: personalInfoProgress ?? this.personalInfoProgress,
      currentResidenceProgress:
          currentResidenceProgress ?? this.currentResidenceProgress,
      sourceOfIncomeProgress:
          sourceOfIncomeProgress ?? this.sourceOfIncomeProgress,
      referencesProgress: referencesProgress ?? this.referencesProgress,
      emergencyContactProgress:
          emergencyContactProgress ?? this.emergencyContactProgress,
      vehiclesProgress: vehiclesProgress ?? this.vehiclesProgress,
      petsProgress: petsProgress ?? this.petsProgress,
      documentsProgress: documentsProgress ?? this.documentsProgress,
      bankDetailsProgress: bankDetailsProgress ?? this.bankDetailsProgress,
      introVideoProgress: introVideoProgress ?? this.introVideoProgress,
      isLoading: isLoading ?? this.isLoading,
      accountData: accountData ?? this.accountData,
      referenceTimeKnown: referenceTimeKnown ?? this.referenceTimeKnown,
      emergencyTimeKnown: emergencyTimeKnown ?? this.emergencyTimeKnown,
    );
  }
}
