import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/api/api_service/account_details.dart';
import 'package:rypm_app/app_pages/invite_tenant/cubit/add_tetants_state.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/utils/constants.dart' as constants;
import 'package:rypm_app/utils/navigation.dart';

import '../../personal_information/cubit/personal_information_cubit.dart';
import '../../personal_information/cubit/personal_information_state.dart';

// Reuse the same lists from personal information
List<String> genderList = ['Male', 'Female', 'Other'];
List<String> maritalStatusList = [
  'Single',
  'Married',
  'Divorced',
  'Widowed',
  'Common Law',
  'Separated',
];
List<String> creditScoreList = [
  'Excellent (750+)',
  'Good (700-749)',
  'Fair (650-699)',
  'Poor (600-649)',
  'Very Poor (Below 600)',
  'No Credit History',
];
List<String> governmentIdList = [
  "Canadian Citizenship Card with photo",
  "Canadian Driver's Licence",
  "Canadian Passport",
  "Canadian Permanent Resident Card with signature",
  "Confirmation of Permanent Resident (IMM 5292)",
  "Employment Authorization/Work Permit (IMM 1442)",
  "Record of Landing (IMM 1000)",
  "Report Pursuant to the Immigration and Refugee Protection Act (IMM 1442)",
  "Secure Certificate of Indian Status Card",
  "Student Authorization/Study Permit (IMM 1442)",
  "Visitor Record (IMM 1442)",
];

class TenantInformationCubit extends Cubit<TenantInformationState> {
  TenantInformationCubit() : super(TenantInformationState());

  void init() {
    emit(
      TenantInformationState(
        genderList: genderList,
        maritalStatusList: maritalStatusList,
        creditScoreList: creditScoreList,
      ),
    );
  }

  void selectGender(String? value) {
    emit(state.copyWith(selectedGender: value));
  }

  void selectMaritalStatus(String? value) {
    emit(state.copyWith(selectedMaritalStatus: value));
  }

  void selectCreditScore(String? value) {
    emit(state.copyWith(selectedCreditScore: value));
  }

  void onGovernmentIdChanged(String value) {
    emit(state.copyWith(governmentId: value));
  }

  /// Map numeric credit score to dropdown value
  String _mapCreditScoreToDropdownValue(String creditScore) {
    try {
      int score = int.parse(creditScore);
      if (score >= 750) {
        return 'Excellent (750+)';
      } else if (score >= 700) {
        return 'Good (700-749)';
      } else if (score >= 650) {
        return 'Fair (650-699)';
      } else if (score >= 600) {
        return 'Poor (600-649)';
      } else {
        return 'Very Poor (Below 600)';
      }
    } catch (e) {
      return 'No Credit History';
    }
  }

  void onNextButton1Pressed(BuildContext context) {
    // emit(state.copyWith(isLoading: true));
    NavigationService.navigateTo(AppRoutes.AddtetantssourceOfIncomeView);

    // _saveTenantInformationStep1().then((_) {
    //   emit(state.copyWith(isLoading: false));
    //
    // });
  }

  /// Set loading state
  void setLoading(bool isLoading) {
    emit(state.copyWith(isLoading: isLoading));
  }

  void checkSecondFormValidation() {
    ErrorMessage? genderError;
    ErrorMessage? maritalStatusError;
    ErrorMessage? creditScoreError;

    if (state.selectedGender == null || state.selectedGender!.isEmpty) {
      genderError = ErrorMessage(true, "Gender is required");
    } else {
      genderError = null;
    }

    if (state.selectedMaritalStatus == null ||
        state.selectedMaritalStatus!.isEmpty) {
      maritalStatusError = ErrorMessage(true, "Marital status is required");
    } else {
      maritalStatusError = null;
    }

    if (state.selectedCreditScore == null ||
        state.selectedCreditScore!.isEmpty) {
      creditScoreError = ErrorMessage(true, "Credit score is required");
    } else {
      creditScoreError = null;
    }

    emit(
      state.copyWith(
        genderError: genderError,
        maritalStatusError: maritalStatusError,
        creditScoreError: creditScoreError,
      ),
    );
  }

  bool get isSecondFormValid {
    return state.selectedGender != null &&
        state.selectedGender!.isNotEmpty &&
        state.selectedMaritalStatus != null &&
        state.selectedMaritalStatus!.isNotEmpty;
    // Credit score is not mandatory - either credit score OR credit report is required
  }
}
