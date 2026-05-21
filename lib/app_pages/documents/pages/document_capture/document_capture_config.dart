import 'package:revun/app_pages/documents/cubit/documents_cubit.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';

/// Carries everything the shared document-capture screens
/// ([DocumentCameraView], [DocumentImageEditorView], [DocumentPdfPreviewView])
/// need to serve one specific document type — immigration, income
/// verification, etc. Adding a new document type means adding a factory
/// here, not copying the three screens again.
class DocumentCaptureConfig {
  const DocumentCaptureConfig({
    required this.title,
    required this.uploadType,
    required this.subType,
    required this.successMessage,
    required this.saveToState,
  });

  /// Title shown in the camera / editor / preview app bars.
  final String title;

  /// `uploadSingleDocument` document type, e.g. 'Immigration'.
  final String uploadType;

  /// `uploadSingleDocument` sub-type, e.g. 'immigration_document'.
  final String subType;

  /// Toast / snackbar text shown after a successful upload.
  final String successMessage;

  /// Persists the uploaded file path into [DocumentsCubit] state so the
  /// detail page renders the uploaded document.
  final void Function(DocumentsCubit cubit, String filePath) saveToState;

  /// Config for an immigration document upload.
  factory DocumentCaptureConfig.immigration(ImmigrationDocument document) {
    return DocumentCaptureConfig(
      title: 'Immigration',
      uploadType: 'Immigration',
      subType: 'immigration_document',
      successMessage: 'Immigration document uploaded successfully!',
      saveToState:
          (cubit, filePath) =>
              cubit.setImmigrationDocument(filePath, document.id),
    );
  }

  /// Config for an income verification letter upload. The sub-type mirrors
  /// the original per-employer logic (Royal York / TD Bank / fallback).
  factory DocumentCaptureConfig.incomeVerification(
    IncomeVerification incomeVerification,
  ) {
    final String lowerTitle = incomeVerification.title?.toLowerCase() ?? '';
    final String subType;
    if (lowerTitle.contains('royal york')) {
      subType = 'income_letter_royal_york';
    } else if (lowerTitle.contains('td bank')) {
      subType = 'income_letter_td_bank';
    } else {
      subType = 'income_letter_${incomeVerification.id}';
    }
    return DocumentCaptureConfig(
      title: 'Income Verification Letter',
      uploadType: 'Income_Verification',
      subType: subType,
      successMessage: 'Income verification document uploaded successfully!',
      saveToState:
          (cubit, filePath) =>
              cubit.setIncomeVerification(filePath, incomeVerification.id),
    );
  }

  /// Config for a pay stub upload. A [PayStubsDocs] holds up to three stub
  /// slots; [index] (0-based) selects which slot the file is saved into.
  /// The sub-type mirrors the original per-employer logic.
  factory DocumentCaptureConfig.payStub(
    PayStubsDocs payStubsDocs,
    int index,
  ) {
    final String lowerTitle = payStubsDocs.title?.toLowerCase() ?? '';
    final String subType;
    // Sub-type uses a 1-based stub number.
    if (lowerTitle.contains('royal york')) {
      subType = 'royal_york_pay_stub_${index + 1}';
    } else if (lowerTitle.contains('td bank')) {
      subType = 'td_bank_pay_stub_${index + 1}';
    } else {
      subType = 'pay_stub_${payStubsDocs.id}_${index + 1}';
    }
    return DocumentCaptureConfig(
      title: 'Pay Stubs',
      uploadType: 'Pay_Stubs',
      subType: subType,
      successMessage: 'Pay stub uploaded successfully!',
      saveToState:
          (cubit, filePath) =>
              cubit.setPayStubsDocs(filePath, payStubsDocs.id, index),
    );
  }

  /// Config for a vehicle ownership document upload. The sub-type mirrors the
  /// original per-make logic (Honda / BMW / fallback).
  factory DocumentCaptureConfig.vehicle(VehicleDocs vehicleDocs) {
    final String make = vehicleDocs.make ?? '';
    final String plate = vehicleDocs.numberPlate ?? '';
    final String makeFormatted = make.toLowerCase().replaceAll(' ', '_');
    final String plateFormatted = plate.toLowerCase().replaceAll(' ', '_');
    final String subType;
    if (makeFormatted.contains('honda')) {
      subType = 'vehicle_honda_$plateFormatted';
    } else if (makeFormatted.contains('bmw')) {
      subType = 'vehicle_bmw_$plateFormatted';
    } else {
      subType = 'vehicle_${vehicleDocs.id}_$makeFormatted';
    }
    return DocumentCaptureConfig(
      title: make.isNotEmpty ? '$make - $plate' : 'Vehicle Documents',
      uploadType: 'Vehicle_Documents',
      subType: subType,
      successMessage: 'Vehicle ownership document uploaded successfully!',
      saveToState:
          (cubit, filePath) => cubit.setVehicleDocs(filePath, vehicleDocs.id),
    );
  }

  /// Config for a bank statement upload. The sub-type mirrors the original
  /// per-period logic (last 30 / 60 / 90 days / fallback).
  factory DocumentCaptureConfig.bankStatement(BankStatements bankStatements) {
    final String title = bankStatements.title ?? '';
    final String subType;
    if (title.contains('30')) {
      subType = 'bank_statement_last_30_days';
    } else if (title.contains('60')) {
      subType = 'bank_statement_last_60_days';
    } else if (title.contains('90')) {
      subType = 'bank_statement_last_90_days';
    } else {
      subType = 'bank_statement_${bankStatements.id}';
    }
    return DocumentCaptureConfig(
      title: 'Bank Statements',
      uploadType: 'Bank_Statements',
      subType: subType,
      successMessage: 'Bank statement uploaded successfully!',
      saveToState:
          (cubit, filePath) =>
              cubit.setBankStatements(filePath, bankStatements.id),
    );
  }

  /// Config for a direct deposit form upload.
  factory DocumentCaptureConfig.directDepositForm(
    DirectDepositForm directDepositForm,
  ) {
    return DocumentCaptureConfig(
      title: 'Direct Deposit Form',
      uploadType: 'Direct_Deposit_Form',
      subType: 'direct_deposit_form',
      successMessage: 'Direct deposit form uploaded successfully!',
      saveToState:
          (cubit, filePath) =>
              cubit.setDirectDepositForm(filePath, directDepositForm.id),
    );
  }
}
