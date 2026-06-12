import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:revun/app_pages/account_details/cubit/account_details_cubit.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

import '../../../../api/api_service/account_details.dart';
import '../../../../common_widget/show_app_message.dart';
import '../../../../models/account_details/account_information_model.dart';
import '../../../../models/account_details/bank_details_model.dart';
import 'bank_details_state.dart';

class BankDetailsCubit extends Cubit<BankDetailsState> {
  BankDetailsCubit() : super(BankDetailsState.initial());

  void init() {
    emit(BankDetailsState.initial());
  }

  // In your BankDetailsCubit, update autoFillBankData:

  void autoFillBankData(BankDetails? bankData) {
    if (bankData == null) return;

    final newAccountHolderName = bankData.accountHolderName ?? '';
    final newBankName = bankData.bankName ?? '';
    final newInstitutionNumber = bankData.institutionNumber ?? '';
    final newTransitNumber = bankData.transitNumber ?? '';
    final newAccountNumber = bankData.accountNumber ?? '';
    final newDepositSlip = bankData.directDepositForm ?? '';

    emit(
      state.copyWith(
        accountHolderName: newAccountHolderName,
        bankName: newBankName,
        institutionNumber: newInstitutionNumber,
        transitNumber: newTransitNumber,
        accountNumber: newAccountNumber,
        depositSlipBase64: newDepositSlip,
        isFormValid: _validateForm(
          accountHolderName: newAccountHolderName,
          bankName: newBankName,
          institutionNumber: newInstitutionNumber,
          transitNumber: newTransitNumber,
          accountNumber: newAccountNumber,
          depositSlipBase64: newDepositSlip,
        ),
      ),
    );
  }
  // In BankDetailsCubit, update each method to clear errors when data is entered:

  void updateAccountHolderName(String value) {
    emit(
      state.copyWith(
        accountHolderName: value,
        hasAccountHolderNameError: value.isEmpty, // Show error if empty
        isFormValid: _validateForm(
          accountHolderName: value,
          bankName: state.bankName,
          institutionNumber: state.institutionNumber,
          transitNumber: state.transitNumber,
          accountNumber: state.accountNumber,
          depositSlipBase64: state.depositSlipBase64,
        ),
      ),
    );
  }

  void updateDirectDepositForm(File file) {
    updateDepositSlip(file);
  }

  void clearDirectDepositForm() {
    print("start delete");
    emit(
      state.copyWith(
        depositSlipBase64: "",
        hasDepositSlipError: true,

        isFormValid: _validateForm(
          accountHolderName: state.accountHolderName,
          bankName: state.bankName,
          institutionNumber: state.institutionNumber,
          transitNumber: state.transitNumber,
          accountNumber: state.accountNumber,
          depositSlipBase64: null,
        ),
      ),
    );
  }

  void updateBankName(String value) {
    emit(
      state.copyWith(
        bankName: value,
        hasBankNameError: value.isEmpty, // Show error if empty
        isFormValid: _validateForm(
          accountHolderName: state.accountHolderName,
          bankName: value,
          institutionNumber: state.institutionNumber,
          transitNumber: state.transitNumber,
          accountNumber: state.accountNumber,
          depositSlipBase64: state.depositSlipBase64,
        ),
      ),
    );
  }

  void updateInstitutionNumber(String value) {
    emit(
      state.copyWith(
        institutionNumber: value,
        hasInstitutionNumberError:
            value.isEmpty ||
            value.length < 3, // Show error if empty or less than 3 digits
        isFormValid: _validateForm(
          accountHolderName: state.accountHolderName,
          bankName: state.bankName,
          institutionNumber: value,
          transitNumber: state.transitNumber,
          accountNumber: state.accountNumber,
          depositSlipBase64: state.depositSlipBase64,
        ),
      ),
    );
  }

  void updateTransitNumber(String value) {
    emit(
      state.copyWith(
        transitNumber: value,
        hasTransitNumberError:
            value.isEmpty ||
            value.length < 5, // Show error if empty or less than 5 digits
        isFormValid: _validateForm(
          accountHolderName: state.accountHolderName,
          bankName: state.bankName,
          institutionNumber: state.institutionNumber,
          transitNumber: value,
          accountNumber: state.accountNumber,
          depositSlipBase64: state.depositSlipBase64,
        ),
      ),
    );
  }

  void updateAccountNumber(String value) {
    emit(
      state.copyWith(
        accountNumber: value,
        hasAccountNumberError: value.isEmpty || value.length < 7,
        isFormValid: _validateForm(
          accountHolderName: state.accountHolderName,
          bankName: state.bankName,
          institutionNumber: state.institutionNumber,
          transitNumber: state.transitNumber,
          accountNumber: value,
          depositSlipBase64: state.depositSlipBase64,
        ),
      ),
    );
  }

  Future<void> updateDepositSlip(File file) async {
    final base64Image = base64Encode(await file.readAsBytes());
    emit(
      state.copyWith(
        depositSlipBase64: base64Image,
        hasDepositSlipError: false, // Clear error when file is added
        isFormValid: _validateForm(
          accountHolderName: state.accountHolderName,
          bankName: state.bankName,
          institutionNumber: state.institutionNumber,
          transitNumber: state.transitNumber,
          accountNumber: state.accountNumber,
          depositSlipBase64: base64Image,
        ),
      ),
    );
  }

  // Method to clear deposit slip when user removes image
  void clearDepositSlip() {
    emit(
      state.copyWith(
        depositSlipBase64: null,
        hasDepositSlipError: true, // Show error when file is removed
        isFormValid: _validateForm(
          accountHolderName: state.accountHolderName,
          bankName: state.bankName,
          institutionNumber: state.institutionNumber,
          transitNumber: state.transitNumber,
          accountNumber: state.accountNumber,
          depositSlipBase64: null,
        ),
      ),
    );
  }

  // Add a method to validate all fields (for showing errors on submit)
  void validateAllFields() {
    emit(
      state.copyWith(
        hasAccountHolderNameError: state.accountHolderName?.isEmpty ?? true,
        hasBankNameError: state.bankName?.isEmpty ?? true,
        hasInstitutionNumberError:
            (state.institutionNumber?.isEmpty ?? true) ||
            (state.institutionNumber?.length ?? 0) < 3,
        hasTransitNumberError:
            (state.transitNumber?.isEmpty ?? true) ||
            (state.transitNumber?.length ?? 0) < 5,
        hasAccountNumberError:
            (state.accountNumber?.isEmpty ?? true) ||
            (state.accountNumber?.length ?? 0) < 7,
        hasDepositSlipError: state.depositSlipBase64?.isEmpty ?? true,
      ),
    );
  }

  void updateBranchAddress(String value) {
    emit(
      state.copyWith(
        // branchAddress: value,
        isFormValid: _validateForm(
          accountHolderName: state.accountHolderName,
          bankName: state.bankName,
          institutionNumber: state.institutionNumber,
          transitNumber: state.transitNumber,
          accountNumber: state.accountNumber,
          // branchAddress: value,
          depositSlipBase64: state.depositSlipBase64,
        ),
      ),
    );
  }

  Future<void> updateDepositSlip2(File file) async {
    final base64Image = base64Encode(await file.readAsBytes());
    emit(
      state.copyWith(
        depositSlipBase64: base64Image,
        isFormValid: _validateForm(
          accountHolderName: state.accountHolderName,
          bankName: state.bankName,
          institutionNumber: state.institutionNumber,
          transitNumber: state.transitNumber,
          accountNumber: state.accountNumber,
          depositSlipBase64: base64Image,
        ),
      ),
    );
  }

  // ---------------- Validation ---------------- //

  bool _validateForm({
    String? accountHolderName,
    String? bankName,
    String? institutionNumber,
    String? transitNumber,
    String? accountNumber,
    // String? branchAddress,
    String? depositSlipBase64,
  }) {
    // Only validate the 5 required fields: name, bank name, institution number, transit number, account number
    return accountHolderName?.isNotEmpty == true &&
        bankName?.isNotEmpty == true &&
        institutionNumber?.isNotEmpty == true &&
        institutionNumber!.length >= 3 &&
        transitNumber?.isNotEmpty == true &&
        transitNumber!.length >= 5 &&
        accountNumber?.isNotEmpty == true &&
        accountNumber!.length >= 7;
    // depositSlipBase64 is now optional (not mandatory)
  }

  // ---------------- Save ---------------- //

  Future<void> _saveBankDetails({
    required BuildContext context,
    required String accountName,
    required String bankName,
    required String institutionNumber,
    required String transitNumber,
    required String accountNumber,
    String? depositSlipBase64,
    File? file,
  }) async {
    final l10n = AppLocalizations.of(context);
    try {
      emit(state.copyWith(isLoading: true));

      String? directDepositFormValue;

      if (file != null) {
        final isPdf = file.path.toLowerCase().endsWith('.pdf');
        if (isPdf) {
          final bytes = await file.readAsBytes();
          final base64String = base64Encode(bytes);
          directDepositFormValue = "data:application/pdf;base64,$base64String";
        } else {
          final compressedBytes = await FlutterImageCompress.compressWithFile(
            file.path,
            quality: 25,
            minWidth: 600,
            minHeight: 600,
          );
          if (compressedBytes != null) {
            final base64String = base64Encode(compressedBytes);
            directDepositFormValue = "data:image/jpeg;base64,$base64String";
          }
        }
      } else if (depositSlipBase64 != null &&
          depositSlipBase64.startsWith("http")) {
        // Keep existing remote URL as is
        directDepositFormValue = depositSlipBase64;
      } else if (depositSlipBase64 != null) {
        // Use existing base64 data
        directDepositFormValue = depositSlipBase64;
      }

      final data = BankDetailsData(
        accountHolderName: accountName,
        bankName: bankName,
        institutionNumber: institutionNumber,
        transitNumber: transitNumber,
        accountNumber: accountNumber,
        branchAddress: "",
        directDepositForm: directDepositFormValue,
      );

      final model = BankDetailsModel(type: "BANK_DETAILS", data: data);

      log("Saving bank details: ${model.toJson()}");

      final response = await AccountDetailsService.saveBankDetails(model);

      print("data---${response['success']}----${response['data']}---");

      if (response != null && response['success'] == true) {
        context.read<AccountDetailsCubit>().fetchAccountInformation();
        log("✅ Bank details saved successfully: ${response['data']}----");
      } else {
        log("❌ Failed to save bank details: ${response?['message']}");
        // Show error message
        ShowAppMessage.showToast(
          l10n.bankDetailsSaveFailed,
          type: ToastType.error,
        );
      }
    } catch (e) {
      log("Error saving bank details: $e");
      // Show error message
      ShowAppMessage.showToast(
        l10n.bankDetailsSaveError,
        type: ToastType.error,
      );
    } finally {
      emit(state.copyWith(isLoading: false));
    }
  }

  // ---------------- Navigation ---------------- //

  void onNextButtonPressed(
    BuildContext context, {
    required String accountName,
    required String bankName,
    required String institutionNumber,
    required String transitNumber,
    required String accountNumber,
    // required String branchAddress,
    String? depositSlipBase64,
    File? file,
  }) {
    _saveBankDetails(
      context: context,
      accountName: accountName,
      bankName: bankName,
      institutionNumber: institutionNumber,
      transitNumber: transitNumber,
      accountNumber: accountNumber,
      // branchAddress: branchAddress,
      depositSlipBase64: depositSlipBase64,
      file: file,
    ).then((_) {
      Navigator.pop(context);
      // Navigator.pop(context); // close dialog first
      context.read<AccountDetailsCubit>().fetchAccountInformation();

      // NavigationService.navigateTo(AppRoutes.introductoryVideoView);
    });
  }
}
