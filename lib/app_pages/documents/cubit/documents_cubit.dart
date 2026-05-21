import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/app_pages/documents/documents_view.dart';
import 'package:revun/app_pages/documents/pages/government/government_camera_view.dart';
import 'package:revun/app_pages/documents/pages/income_verification/income_newPage.dart';
import 'package:revun/app_pages/documents/pages/document_capture/document_camera_view.dart';
import 'package:revun/app_pages/documents/pages/document_capture/document_capture_config.dart';
import 'package:revun/app_pages/documents/pages/pay_stubs/pay_stubs_info_dialog.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/packages/src/show_capture.dart';

import '../../../api/api_service/account_details.dart';
import '../../../api/base_service.dart';
import '../../account_details/cubit/account_details_cubit.dart';
import '../pages/bank_statements/bank_info_statement_dialog.dart';
import '../pages/income_verification/income_info_verification_dialog.dart';
import '../pages/vehicle/vehicle_info_dialog.dart';
import 'dart:io';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class DocumentsCubit extends Cubit<DocumentsState> {
  DocumentsCubit() : super(DocumentsState());
  final BaseService _apiService = BaseService();

  void init() {
    // Initialization logic if needed
    emit(
      DocumentsState(
        governmentIds: GovernmentIds(),
        payStubsDocsList: [
          PayStubsDocs(title: "Revun", id: 1),
          PayStubsDocs(title: "TD Bank", id: 2),
        ],
        vehicleDocsList: [
          VehicleDocs(make: "Honda civic", numberPlate: "ABCX 123", id: 1),
          VehicleDocs(make: "BMW X5", numberPlate: "123 M8H", id: 2),
        ],
        incomeVerificationList: [
          IncomeVerification(id: 1, title: "Revun"),
          IncomeVerification(id: 2, title: "TD Bank"),
        ],
        bankStatementsList: [
          BankStatements(id: 1, title: "Last 30 days"),
          BankStatements(id: 2, title: "Last 60 days"),
          BankStatements(id: 3, title: "Last 90 days"),
        ],
        directDepositForm: DirectDepositForm(
          id: 1,
          title: "Direct Deposit Form",
        ),
      ),
    );
  }

  /// Reset the country and ID selection state
  void resetState() {
    emit(
      state.copyWith(
        selectedCountry: '',
        selectedCountryFlag: '',
        selectedIdCardIndex: -1,
        immigrationSelectedCountry: '',
        immigrationSelectedCountryFlag: '',
        immigrationSelectedIdCardIndex: -1,
      ),
    );
  }

  /// Update country selection
  void updateCountrySelection(String country, String selectedCountryFlag) {
    // Auto-select first ID type (Driver's License) when Canada is selected
    final int prefillIndex = country == "Canada" ? 0 : -1;

    emit(
      state.copyWith(
        selectedCountry: country,
        selectedCountryFlag: selectedCountryFlag,
        selectedIdCardIndex: prefillIndex,
      ),
    );
  }

  /// Update selected ID card index
  void updateCarSelectedIndex(int index) {
    emit(state.copyWith(selectedIdCardIndex: index));
  }

  /// Update immigration country selection
  void updateImmigrationCountrySelection(
    String country,
    String selectedCountryFlag,
  ) {
    emit(
      state.copyWith(
        immigrationSelectedCountry: country,
        immigrationSelectedCountryFlag: selectedCountryFlag,
      ),
    );
  }

  /// Update immigration selected ID card index
  void updateImmigrationSelectedIdCardIndex(int index) {
    emit(state.copyWith(immigrationSelectedIdCardIndex: index));
  }

  /// Handle ID verification capture
  Future<void> idVerification() async {
    File? idCapture = await showCapture(
      context: NavigationService.context,
      title: "Scan ID",
      isFrontSide: true,
    );
    if (idCapture != null) {
      // Handle the captured image - you may want to navigate to upload view
      // or handle it according to your app's flow
    }
  }

  // Add this method to your DocumentsCubit class

  // Add this method to your DocumentsCubit class

  Future<void> loadDocumentsFromAPI(BuildContext context) async {
    try {
      // Fetch account information from API
      await context.read<AccountDetailsCubit>().fetchAccountInformation();

      // Get the account data
      final accountData = context.read<AccountDetailsCubit>().getAccountData();

      print("--------documents---${accountData?.documents}");

      if (accountData?.documents != null &&
          accountData!.documents!.isNotEmpty) {
        final documents = accountData.documents!;

        // Create maps to store document URLs by type
        Map<String, String> governmentIdUrls = {};
        Map<String, String> payStubsUrls = {};
        Map<String, String> vehicleUrls = {};
        Map<String, String> incomeVerificationUrls = {};
        Map<String, String> bankStatementUrls = {};
        Map<String, String> immigrationUrls = {};

        // Parse documents from API and organize by type
        for (var doc in documents) {
          // Documents come as Map<String, dynamic> from API
          final docMap = doc is Map<String, dynamic> ? doc : doc.toJson();
          final type = docMap['type'] as String?;
          final subType = docMap['sub_type'] as String?;
          final url = docMap['url'] as String?;

          if (type == null || url == null) continue;

          switch (type) {
            case 'Government_id':
              if (subType != null) governmentIdUrls[subType] = url;
              break;
            case 'Pay_Stubs':
              if (subType != null) payStubsUrls[subType] = url;
              break;
            case 'Vehicle_Documents':
              if (subType != null) vehicleUrls[subType] = url;
              break;
            case 'Income_Verification':
              if (subType != null) incomeVerificationUrls[subType] = url;
              break;
            case 'Bank_Statements':
              if (subType != null) bankStatementUrls[subType] = url;
              break;
            case 'Immigration':
              if (subType != null) immigrationUrls[subType] = url;
              break;
          }
        }

        // Update Government IDs
        GovernmentIds? updatedGovernmentIds = state.governmentIds;
        if (governmentIdUrls.isNotEmpty) {
          updatedGovernmentIds = GovernmentIds(
            canadianIdFront: governmentIdUrls['canadian_id_front'],
            canadianIdBack: governmentIdUrls['canadian_id_back'],
            secondaryIdFront: governmentIdUrls['secondary_id_front'],
            secondaryIdBack: governmentIdUrls['secondary_id_back'],
          );
        }

        // Update Pay Stubs
        List<PayStubsDocs> updatedPayStubs = state.payStubsDocsList ?? [];
        if (payStubsUrls.isNotEmpty) {
          // Update Royal York pay stubs
          int royalYorkIndex = updatedPayStubs.indexWhere(
            (doc) => doc.title?.contains('Royal York') == true,
          );
          if (royalYorkIndex != -1) {
            updatedPayStubs[royalYorkIndex] = updatedPayStubs[royalYorkIndex]
                .copyWith(
                  payStubs1:
                      payStubsUrls['royal_york_pay_stub_1'] != null
                          ? NullableValue<String>(
                            payStubsUrls['royal_york_pay_stub_1'],
                          )
                          : null,
                  payStubs2:
                      payStubsUrls['royal_york_pay_stub_2'] != null
                          ? NullableValue<String>(
                            payStubsUrls['royal_york_pay_stub_2'],
                          )
                          : null,
                  payStubs3:
                      payStubsUrls['royal_york_pay_stub_3'] != null
                          ? NullableValue<String>(
                            payStubsUrls['royal_york_pay_stub_3'],
                          )
                          : null,
                );
          }

          // Update TD Bank pay stubs
          int tdBankIndex = updatedPayStubs.indexWhere(
            (doc) => doc.title?.contains('TD Bank') == true,
          );
          if (tdBankIndex != -1) {
            updatedPayStubs[tdBankIndex] = updatedPayStubs[tdBankIndex]
                .copyWith(
                  payStubs1:
                      payStubsUrls['td_bank_pay_stub_1'] != null
                          ? NullableValue<String>(
                            payStubsUrls['td_bank_pay_stub_1'],
                          )
                          : null,
                  payStubs2:
                      payStubsUrls['td_bank_pay_stub_2'] != null
                          ? NullableValue<String>(
                            payStubsUrls['td_bank_pay_stub_2'],
                          )
                          : null,
                  payStubs3:
                      payStubsUrls['td_bank_pay_stub_3'] != null
                          ? NullableValue<String>(
                            payStubsUrls['td_bank_pay_stub_3'],
                          )
                          : null,
                );
          }
        }

        // Update Vehicle Documents
        List<VehicleDocs> updatedVehicleDocs = state.vehicleDocsList ?? [];
        if (vehicleUrls.isNotEmpty) {
          // Update Honda civic
          int hondaIndex = updatedVehicleDocs.indexWhere(
            (doc) => doc.make?.toLowerCase().contains('honda') == true,
          );
          if (hondaIndex != -1 &&
              vehicleUrls.containsKey('vehicle_honda_abcx_123')) {
            updatedVehicleDocs[hondaIndex] = updatedVehicleDocs[hondaIndex]
                .copyWith(
                  vehicleDoc: NullableValue<String>(
                    vehicleUrls['vehicle_honda_abcx_123'],
                  ),
                );
          }

          // Update BMW X5
          int bmwIndex = updatedVehicleDocs.indexWhere(
            (doc) => doc.make?.toLowerCase().contains('bmw') == true,
          );
          if (bmwIndex != -1 &&
              vehicleUrls.containsKey('vehicle_bmw_123_m8h')) {
            updatedVehicleDocs[bmwIndex] = updatedVehicleDocs[bmwIndex]
                .copyWith(
                  vehicleDoc: NullableValue<String>(
                    vehicleUrls['vehicle_bmw_123_m8h'],
                  ),
                );
          }
        }

        // Update Income Verification
        List<IncomeVerification> updatedIncomeVerification =
            state.incomeVerificationList ?? [];
        if (incomeVerificationUrls.isNotEmpty) {
          // Update Royal York income verification - check both possible sub_types
          int royalYorkIndex = updatedIncomeVerification.indexWhere(
            (doc) => doc.title?.contains('Royal York') == true,
          );
          if (royalYorkIndex != -1) {
            String? url =
                incomeVerificationUrls['income_letter_royal_york'] ??
                incomeVerificationUrls['royal_york'];
            if (url != null) {
              updatedIncomeVerification[royalYorkIndex] =
                  updatedIncomeVerification[royalYorkIndex].copyWith(
                    incomeVerificatitonDoc: NullableValue<String>(url),
                  );
            }
          }

          // Update TD Bank income verification - check both possible sub_types
          int tdBankIndex = updatedIncomeVerification.indexWhere(
            (doc) => doc.title?.contains('TD Bank') == true,
          );
          if (tdBankIndex != -1) {
            String? url =
                incomeVerificationUrls['income_letter_td_bank'] ??
                incomeVerificationUrls['td_bank'];
            if (url != null) {
              updatedIncomeVerification[tdBankIndex] =
                  updatedIncomeVerification[tdBankIndex].copyWith(
                    incomeVerificatitonDoc: NullableValue<String>(url),
                  );
            }
          }
        }

        // Update Bank Statements
        List<BankStatements> updatedBankStatements =
            state.bankStatementsList ?? [];
        if (bankStatementUrls.isNotEmpty) {
          // Update 30 days statement
          int thirtyDaysIndex = updatedBankStatements.indexWhere(
            (doc) => doc.title?.contains('30') == true,
          );
          if (thirtyDaysIndex != -1 &&
              bankStatementUrls.containsKey('bank_statement_last_30_days')) {
            updatedBankStatements[thirtyDaysIndex] =
                updatedBankStatements[thirtyDaysIndex].copyWith(
                  bankStatementDoc: NullableValue<String>(
                    bankStatementUrls['bank_statement_last_30_days'],
                  ),
                );
          }

          // Update 60 days statement
          int sixtyDaysIndex = updatedBankStatements.indexWhere(
            (doc) => doc.title?.contains('60') == true,
          );
          if (sixtyDaysIndex != -1 &&
              bankStatementUrls.containsKey('bank_statement_last_60_days')) {
            updatedBankStatements[sixtyDaysIndex] =
                updatedBankStatements[sixtyDaysIndex].copyWith(
                  bankStatementDoc: NullableValue<String>(
                    bankStatementUrls['bank_statement_last_60_days'],
                  ),
                );
          }

          // Update 90 days statement
          int ninetyDaysIndex = updatedBankStatements.indexWhere(
            (doc) => doc.title?.contains('90') == true,
          );
          if (ninetyDaysIndex != -1 &&
              bankStatementUrls.containsKey('bank_statement_last_90_days')) {
            updatedBankStatements[ninetyDaysIndex] =
                updatedBankStatements[ninetyDaysIndex].copyWith(
                  bankStatementDoc: NullableValue<String>(
                    bankStatementUrls['bank_statement_last_90_days'],
                  ),
                );
          }
        }

        // Update Immigration document
        ImmigrationDocument? updatedImmigrationDocument =
            state.immigrationDocument;
        final immigrationUrl = immigrationUrls['immigration_document'];
        if (immigrationUrl != null) {
          updatedImmigrationDocument =
              (state.immigrationDocument ?? ImmigrationDocument(id: 1))
                  .copyWith(
                    immigrationDoc: NullableValue<String>(immigrationUrl),
                  );
        }

        // Emit the updated state
        emit(
          state.copyWith(
            governmentIds: updatedGovernmentIds,
            payStubsDocsList: updatedPayStubs,
            vehicleDocsList: updatedVehicleDocs,
            incomeVerificationList: updatedIncomeVerification,
            bankStatementsList: updatedBankStatements,
            immigrationDocument: updatedImmigrationDocument,
          ),
        );

        print('Documents loaded from API successfully');
      }
    } catch (e) {
      print('Error loading documents from API: $e');
    }
  }

  Future<bool> uploadSingleDocument({
    required BuildContext context,
    required String filePath,
    required String type,
    required String subType,
    bool showDialog = true,
  }) async {
    try {
      if (showDialog) {
        _showLoadingDialog(context);
      }

      // Compress image if needed
      String uploadPath = filePath;
      File file = File(filePath);
      int fileSize = await file.length();

      if (fileSize > 2 * 1024 * 1024) {
        print('File is large, compressing...');
        try {
          uploadPath = await _compressImage(filePath);
        } catch (e) {
          print('Compression failed, using original: $e');
        }
      }

      // Upload the document
      final response = await AccountDetailsService.uploadGovernmentDocuments(
        filePath: uploadPath,
        type: type,
        subType: subType,
      );

      // Clean up compressed file if created
      if (uploadPath != filePath) {
        try {
          await File(uploadPath).delete();
        } catch (e) {
          print('Could not delete temp file: $e');
        }
      }

      if (showDialog) {
        Navigator.pop(context); // Close loading
      }

      if (response != null && response['data'] != null) {
        print('✅ Document uploaded successfully: $subType');
        context.read<AccountDetailsCubit>().fetchAccountInformation();
        return true;
      } else {
        print('❌ Failed to upload: $subType');
        return false;
      }
    } catch (e) {
      if (showDialog) {
        Navigator.pop(context);
      }
      print('Upload error: $e');
      return false;
    }
  }

  void _showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Center(
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: CircularProgressIndicator(),
            ),
          ),
    );
  }

  void _showSuccessDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Success'),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  // Navigate back to documents list or home
                  Navigator.pop(context);
                  Navigator.pop(context);
                  // Navigate back to documents list or home
                  Navigator.pop(context);
                },
                child: Text('OK'),
              ),
            ],
          ),
    );
  }

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Error'),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('OK'),
              ),
            ],
          ),
    );
  }

  void openGovernmentIDsDialog(BuildContext context) {
    // showDialog(
    //   context: context,
    //   builder: (context) {
    //     return GovernmentIdsDialog(context);
    //   },
    // );
  }

  void openIDInfo(
    BuildContext context, {
    required GovernmentDocumentType documentType,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        if (documentType == GovernmentDocumentType.canadianId) {
          return CanadianIDInfoDialog();
        } else if (documentType == GovernmentDocumentType.secondaryId) {
          return SecondaryIDInfoDialog();
        }
        return CanadianIDInfoDialog();
      },
    );
  }

  void onClickCanadianID(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return const GovernmentIdCameraView(
            documentSide: DocumentSide.front,
            documentType: GovernmentDocumentType.canadianId,
          );
        },
      ),
    );
  }

  void onClickSecondaryID(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return const GovernmentIdCameraView(
            documentSide: DocumentSide.front,
            documentType: GovernmentDocumentType.secondaryId,
          );
        },
      ),
    );
  }

  void setGovernmentId(
    String path,
    DocumentSide side, {
    required GovernmentDocumentType documentType,
  }) {
    if (state.governmentIds == null) {
      emit(state.copyWith(governmentIds: GovernmentIds()));
    }
    if (documentType == GovernmentDocumentType.canadianId) {
      debugPrint(
        'Setting Canadian ID ${side == DocumentSide.front ? 'Front' : 'Back'}: $path',
      );
      emit(
        state.copyWith(
          governmentIds: state.governmentIds?.copyWith(
            canadianIdFront:
                side == DocumentSide.front ? NullableValue<String>(path) : null,
            canadianIdBack:
                side == DocumentSide.back ? NullableValue<String>(path) : null,
          ),
        ),
      );
      debugPrint(
        'Canadian ID Front set successfully ${state.governmentIds?.canadianIdFront}',
      );
    } else if (documentType == GovernmentDocumentType.secondaryId) {
      debugPrint(
        'Setting Secondary ID ${side == DocumentSide.front ? 'Front' : 'Back'}: $path',
      );
      emit(
        state.copyWith(
          governmentIds: state.governmentIds?.copyWith(
            secondaryIdFront:
                side == DocumentSide.front ? NullableValue<String>(path) : null,
            secondaryIdBack:
                side == DocumentSide.back ? NullableValue<String>(path) : null,
          ),
        ),
      );
      debugPrint(
        'Secondary ID Front set successfully ${state.governmentIds?.secondaryIdFront}',
      );
    }
  }

  Future<bool> deleteDocumentFromAPI({
    required BuildContext context,
    required String type,
    required String subType,
  }) async {
    try {
      // Prepare delete request data - only type and subType
      final Map<String, dynamic> requestData = {
        'type': type,
        'sub_type': subType,
      };

      log('Deleting document: $requestData');

      // Call your API service - adjust endpoint as needed
      final response = await _apiService.delete(
        '/account-information/documents',
        data: requestData,
      );

      log('✅ Document deleted successfully from API ${response!['data']}');

      if (response != null && response['success'] == true) {
        log('✅ Document deleted successfully from API');

        return true;
      } else {
        log('❌ Failed to delete document from API');
        return false;
      }
    } catch (e) {
      log('Error deleting document from API: $e');
      return false;
    }
  }

  Future<void> deleteGovernmentId(
    BuildContext context,
    DocumentSide side, {
    required GovernmentDocumentType documentType,
  }) async {
    if (state.governmentIds == null) {
      emit(state.copyWith(governmentIds: GovernmentIds()));
    }
    try {
      String subType;

      if (documentType == GovernmentDocumentType.canadianId) {
        subType =
            side == DocumentSide.front
                ? 'canadian_id_front'
                : 'canadian_id_back';
      } else {
        subType =
            side == DocumentSide.front
                ? 'secondary_id_front'
                : 'secondary_id_back';
      }

      // Show loading
      // _showLoadingDialog(context);

      // Delete from API
      final success = await deleteDocumentFromAPI(
        context: context,
        type: 'Government_id',
        subType: subType,
      );
      // Close loading
      // Navigator.pop(context);

      print("object");
      if (success) {
        print("object2");
        if (documentType == GovernmentDocumentType.canadianId) {
          print("object---");
          debugPrint('Deleting Canadian ID: $side');
          if (side == DocumentSide.front) {
            emit(
              state.copyWith(
                governmentIds: state.governmentIds?.copyWith(
                  canadianIdFront:
                      side == DocumentSide.front
                          ? NullableValue<String>(null)
                          : null, // Don't change this field
                  canadianIdBack:
                      side == DocumentSide.back
                          ? NullableValue<String>(null)
                          : null, // Don't change this field
                ),
              ),
            );
          } else {
            if (side == DocumentSide.front) {
              emit(
                state.copyWith(
                  governmentIds: state.governmentIds?.copyWith(
                    canadianIdFront:
                        side == DocumentSide.front
                            ? NullableValue<String>(null)
                            : null, // Don't change this field
                    // Don't change this field
                  ),
                ),
              );
            } else {
              emit(
                state.copyWith(
                  governmentIds: state.governmentIds?.copyWith(
                    // Don't change this field
                    canadianIdBack:
                        side == DocumentSide.back
                            ? NullableValue<String>(null)
                            : null, // Don't change this field
                  ),
                ),
              );
            }
          }
          debugPrint('Canadian ID deleted successfully');
        } else if (documentType == GovernmentDocumentType.secondaryId) {
          debugPrint('Deleting Secondary ID: $side');

          emit(
            state.copyWith(
              governmentIds: state.governmentIds?.copyWith(
                secondaryIdFront:
                    side == DocumentSide.front
                        ? NullableValue<String>(null)
                        : null, // Don't change this field
                secondaryIdBack:
                    side == DocumentSide.back
                        ? NullableValue<String>(null)
                        : null, // Don't change this field
              ),
            ),
          );
          debugPrint('Secondary ID deleted successfully');
        }
        var fetchAccountInformation =
            context.read<AccountDetailsCubit>().fetchAccountInformation();
      } else {
        _showErrorDialog(
          context,
          'Failed to delete document. Please try again.',
        );
      }
    } catch (e) {
      Navigator.pop(context); // Close loading if still open
      log('Error deleting government ID: $e');
      _showErrorDialog(
        context,
        'An error occurred while deleting the document.',
      );
    }
  }

  // Add/Update these delete methods in your DocumentsCubit class:

  // 2. Delete Pay Stubs with API
  Future<void> deletePayStubs(
    BuildContext context,
    PayStubsDocs payStubsDocs, {
    required int index,
  }) async {
    if (state.payStubsDocsList == null) {
      emit(state.copyWith(payStubsDocsList: []));
    }

    try {
      String subType;
      String companyPrefix = '';

      if (payStubsDocs.title?.contains('Royal York') == true) {
        companyPrefix = 'royal_york';
      } else if (payStubsDocs.title?.contains('TD Bank') == true) {
        companyPrefix = 'td_bank';
      }

      subType = '${companyPrefix}_pay_stub_${index + 1}';

      // Delete from API
      final success = await deleteDocumentFromAPI(
        context: context,
        type: 'Pay_Stubs',
        subType: subType,
      );

      if (success) {
        // Update local state
        final updatedPayStubsDocs =
            state.payStubsDocsList!
                .map(
                  (doc) =>
                      doc.id == payStubsDocs.id
                          ? doc.copyWith(
                            id: payStubsDocs.id,
                            payStubs1:
                                index == 0 ? NullableValue<String>(null) : null,
                            payStubs2:
                                index == 1 ? NullableValue<String>(null) : null,
                            payStubs3:
                                index == 2 ? NullableValue<String>(null) : null,
                          )
                          : doc,
                )
                .toList();
        emit(state.copyWith(payStubsDocsList: updatedPayStubsDocs));

        // Refresh account information
        await context.read<AccountDetailsCubit>().fetchAccountInformation();

        debugPrint('Pay stub deleted successfully');
      } else {
        _showErrorDialog(
          context,
          'Failed to delete pay stub. Please try again.',
        );
      }
    } catch (e) {
      log('Error deleting pay stub: $e');
      _showErrorDialog(
        context,
        'An error occurred while deleting the pay stub.',
      );
    }
  }

  // 3. Delete Vehicle Document with API
  Future<void> deleteVehicleDocs(
    BuildContext context,
    VehicleDocs vehicleDocs,
  ) async {
    if (state.vehicleDocsList == null) {
      emit(state.copyWith(vehicleDocsList: []));
    }

    try {
      String subType;

      if (vehicleDocs.make?.toLowerCase().contains('honda') == true) {
        subType = 'vehicle_honda_abcx_123';
      } else if (vehicleDocs.make?.toLowerCase().contains('bmw') == true) {
        subType = 'vehicle_bmw_123_m8h';
      } else {
        // Generate subType from make and number plate
        String make =
            vehicleDocs.make?.toLowerCase().replaceAll(' ', '_') ?? '';
        String plate =
            vehicleDocs.numberPlate?.toLowerCase().replaceAll(' ', '_') ?? '';
        subType = 'vehicle_${make}_$plate';
      }

      final success = await deleteDocumentFromAPI(
        context: context,
        type: 'Vehicle_Documents',
        subType: subType,
      );

      if (success) {
        // Update local state
        final updatedVehicleDocs =
            state.vehicleDocsList!
                .map(
                  (doc) =>
                      doc.id == vehicleDocs.id
                          ? doc.copyWith(
                            id: vehicleDocs.id,
                            vehicleDoc: NullableValue<String>(null),
                          )
                          : doc,
                )
                .toList();
        emit(state.copyWith(vehicleDocsList: updatedVehicleDocs));

        // Refresh account information
        await context.read<AccountDetailsCubit>().fetchAccountInformation();

        debugPrint('Vehicle document deleted successfully');
      } else {
        _showErrorDialog(
          context,
          'Failed to delete vehicle document. Please try again.',
        );
      }
    } catch (e) {
      log('Error deleting vehicle document: $e');
      _showErrorDialog(
        context,
        'An error occurred while deleting the document.',
      );
    }
  }

  // 4. Delete Income Verification with API
  Future<void> deleteIncomeVerification(
    BuildContext context,
    IncomeVerification incomeVerification,
  ) async {
    if (state.incomeVerificationList == null) {
      emit(state.copyWith(incomeVerificationList: []));
    }

    try {
      String subType;

      if (incomeVerification.title?.contains('Royal York') == true) {
        subType = 'income_letter_royal_york';
      } else if (incomeVerification.title?.contains('TD Bank') == true) {
        subType = 'income_letter_td_bank';
      } else {
        // Generate subType from title
        String title =
            incomeVerification.title?.toLowerCase().replaceAll(' ', '_') ?? '';
        subType = 'income_letter_$title';
      }

      final success = await deleteDocumentFromAPI(
        context: context,
        type: 'Income_Verification',
        subType: subType,
      );

      if (success) {
        // Update local state
        final updatedIncomeVerification =
            state.incomeVerificationList!
                .map(
                  (doc) =>
                      doc.id == incomeVerification.id
                          ? doc.copyWith(
                            id: incomeVerification.id,
                            incomeVerificatitonDoc: NullableValue<String>(null),
                          )
                          : doc,
                )
                .toList();
        emit(state.copyWith(incomeVerificationList: updatedIncomeVerification));

        // Refresh account information
        await context.read<AccountDetailsCubit>().fetchAccountInformation();

        debugPrint('Income verification deleted successfully');
      } else {
        _showErrorDialog(
          context,
          'Failed to delete income verification. Please try again.',
        );
      }
    } catch (e) {
      log('Error deleting income verification: $e');
      _showErrorDialog(
        context,
        'An error occurred while deleting the document.',
      );
    }
  }

  // 5. Delete Bank Statement with API
  Future<void> deleteBankStatements(
    BuildContext context,
    BankStatements bankStatements,
  ) async {
    if (state.bankStatementsList == null) {
      emit(state.copyWith(bankStatementsList: []));
    }

    try {
      String subType;

      if (bankStatements.title?.contains('30') == true) {
        subType = 'bank_statement_last_30_days';
      } else if (bankStatements.title?.contains('60') == true) {
        subType = 'bank_statement_last_60_days';
      } else if (bankStatements.title?.contains('90') == true) {
        subType = 'bank_statement_last_90_days';
      } else {
        // Default fallback
        subType = 'bank_statement_unknown';
      }

      final success = await deleteDocumentFromAPI(
        context: context,
        type: 'Bank_Statements',
        subType: subType,
      );

      if (success) {
        // Update local state
        final updatedBankStatements =
            state.bankStatementsList!
                .map(
                  (doc) =>
                      doc.id == bankStatements.id
                          ? doc.copyWith(
                            id: bankStatements.id,
                            bankStatementDoc: NullableValue<String>(null),
                          )
                          : doc,
                )
                .toList();
        emit(state.copyWith(bankStatementsList: updatedBankStatements));

        // Refresh account information
        await context.read<AccountDetailsCubit>().fetchAccountInformation();

        debugPrint('Bank statement deleted successfully');
      } else {
        _showErrorDialog(
          context,
          'Failed to delete bank statement. Please try again.',
        );
      }
    } catch (e) {
      log('Error deleting bank statement: $e');
      _showErrorDialog(
        context,
        'An error occurred while deleting the document.',
      );
    }
  }

  // Update the old delete methods to call the new API-integrated ones:

  // void deletePayStubs(PayStubsDocs payStubsDocs, {required int index}) {
  //   // This method now should call the API version
  //   // You can either deprecate this or make it call deletePayStubsWithAPI
  //   print('Warning: Use deletePayStubsWithAPI for API integration');
  //
  //   if (state.payStubsDocsList == null) {
  //     emit(state.copyWith(payStubsDocsList: []));
  //   }
  //   final updatedPayStubsDocs = state.payStubsDocsList!
  //       .map((doc) => doc.id == payStubsDocs.id
  //       ? doc.copyWith(
  //     id: payStubsDocs.id,
  //     payStubs1: index == 0 ? NullableValue<String>(null) : null,
  //     payStubs2: index == 1 ? NullableValue<String>(null) : null,
  //     payStubs3: index == 2 ? NullableValue<String>(null) : null,
  //   )
  //       : doc)
  //       .toList();
  //   emit(state.copyWith(payStubsDocsList: updatedPayStubsDocs));
  // }
  //
  // void deleteVehicleDocs(VehicleDocs vehicleDocs) {
  //   // This method now should call the API version
  //   print('Warning: Use deleteVehicleDocsWithAPI for API integration');
  //
  //   if (state.vehicleDocsList == null) {
  //     emit(state.copyWith(vehicleDocsList: []));
  //   }
  //   final updatedVehicleDocs = state.vehicleDocsList!
  //       .map((doc) => doc.id == vehicleDocs.id
  //       ? doc.copyWith(
  //     id: vehicleDocs.id,
  //     vehicleDoc: NullableValue<String>(null),
  //   )
  //       : doc)
  //       .toList();
  //   emit(state.copyWith(vehicleDocsList: updatedVehicleDocs));
  // }
  //
  // void deleteIncomeVerification(IncomeVerification incomeVerification) {
  //   // This method now should call the API version
  //   print('Warning: Use deleteIncomeVerificationWithAPI for API integration');
  //
  //   if (state.incomeVerificationList == null) {
  //     emit(state.copyWith(incomeVerificationList: []));
  //   }
  //   final updatedIncomeVerification = state.incomeVerificationList!
  //       .map((doc) => doc.id == incomeVerification.id
  //       ? doc.copyWith(
  //     id: incomeVerification.id,
  //     incomeVerificatitonDoc: NullableValue<String>(null),
  //   )
  //       : doc)
  //       .toList();
  //   emit(state.copyWith(incomeVerificationList: updatedIncomeVerification));
  // }
  //
  // void deleteBankStatements(BankStatements bankStatements) {
  //   // This method now should call the API version
  //   print('Warning: Use deleteBankStatementsWithAPI for API integration');
  //
  //   if (state.bankStatementsList == null) {
  //     emit(state.copyWith(bankStatementsList: []));
  //   }
  //   final updatedBankStatements = state.bankStatementsList!
  //       .map((doc) => doc.id == bankStatements.id
  //       ? doc.copyWith(
  //     id: bankStatements.id,
  //     bankStatementDoc: NullableValue<String>(null),
  //   )
  //       : doc)
  //       .toList();
  //   emit(state.copyWith(bankStatementsList: updatedBankStatements));
  // }

  void setPayStubsDocs(String path, int id, int index) {
    if (state.payStubsDocsList == null) {
      emit(state.copyWith(payStubsDocsList: []));
    }
    final updatedPayStubsDocs =
        state.payStubsDocsList!
            .map(
              (doc) =>
                  doc.id == id
                      ? doc.copyWith(
                        id: id,
                        payStubs1:
                            index == 0 ? NullableValue<String>(path) : null,
                        payStubs2:
                            index == 1 ? NullableValue<String>(path) : null,
                        payStubs3:
                            index == 2 ? NullableValue<String>(path) : null,
                      )
                      : doc,
            )
            .toList();
    emit(state.copyWith(payStubsDocsList: updatedPayStubsDocs));
  }

  void openPayStubsDialog(BuildContext context) {
    // showDialog(
    //   context: context,
    //   builder: (context) {
    //     return PayStubsDialog();
    //   },
    // );
  }

  void openPayStubsInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return PayStubsInfoDialog();
      },
    );
  }

  void openPayStubsCameraView(
    BuildContext context,
    PayStubsDocs payStubsDocs,
    int index,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return DocumentCameraView(
            config: DocumentCaptureConfig.payStub(payStubsDocs, index),
          );
        },
      ),
    );
  }

  void onOkayClickOfPayStubsPreview(BuildContext context) {
    Navigator.popUntil(
      context,
      (route) => route.settings.name == AppRoutes.documentsView,
    );
    // openPayStubsDialog(context);
  }

  // void deletePayStubs(PayStubsDocs payStubsDocs, {required int index}) {
  //   if (state.payStubsDocsList == null) {
  //     emit(state.copyWith(payStubsDocsList: []));
  //   }
  //   final updatedPayStubsDocs =
  //       state.payStubsDocsList!
  //           .map(
  //             (doc) =>
  //                 doc.id == payStubsDocs.id
  //                     ? doc.copyWith(
  //                       id: payStubsDocs.id,
  //                       payStubs1:
  //                           index == 0 ? NullableValue<String>(null) : null,
  //                       payStubs2:
  //                           index == 1 ? NullableValue<String>(null) : null,
  //                       payStubs3:
  //                           index == 2 ? NullableValue<String>(null) : null,
  //                     )
  //                     : doc,
  //           )
  //           .toList();
  //   emit(state.copyWith(payStubsDocsList: updatedPayStubsDocs));
  // }

  void openPayStubsPreviewPage(BuildContext context) {
    NavigationService.navigateTo(AppRoutes.payStubsPreviewPageView);
  }

  void openVehicleIDsDialog(BuildContext context) {
    // showDialog(
    //   context: context,
    //   builder: (context) {
    //     return VehicleIdsDialog();
    //   },
    // );
  }

  void openInfoVehicleIDsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return VehicleInfoDialog();
      },
    );
  }

  void onClickVehicleDocUploadIcon(
    BuildContext context,
    VehicleDocs vehicleDoc,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return DocumentCameraView(
            config: DocumentCaptureConfig.vehicle(vehicleDoc),
          );
        },
      ),
    );
  }

  void setVehicleDocs(String path, int id) {
    if (state.vehicleDocsList == null) {
      emit(state.copyWith(vehicleDocsList: []));
    }
    final updatedVehicleDocs =
        state.vehicleDocsList!
            .map(
              (doc) =>
                  doc.id == id
                      ? doc.copyWith(
                        id: id,
                        vehicleDoc: NullableValue<String>(path),
                      )
                      : doc,
            )
            .toList();
    emit(state.copyWith(vehicleDocsList: updatedVehicleDocs));
  }

  void onOkayClickOfVehiclePreview(BuildContext context) {
    Navigator.popUntil(
      context,
      (route) => route.settings.name == AppRoutes.documentsView,
    );
    // openVehicleIDsDialog(context);
  }

  // void deleteVehicleDocs(VehicleDocs vehicleDocs) {
  //   if (state.vehicleDocsList == null) {
  //     emit(state.copyWith(vehicleDocsList: []));
  //   }
  //   // set null for the vehicleDoc field of the specific VehicleDocs
  //   final updatedVehicleDocs =
  //       state.vehicleDocsList!
  //           .map(
  //             (doc) =>
  //                 doc.id == vehicleDocs.id
  //                     ? doc.copyWith(
  //                       id: vehicleDocs.id,
  //                       vehicleDoc: NullableValue<String>(null),
  //                     )
  //                     : doc,
  //           )
  //           .toList();
  //
  //   // Emit the updated state with the modified vehicleDocsList
  //   emit(state.copyWith(vehicleDocsList: updatedVehicleDocs));
  // }

  void openVehiclePreviewPage(BuildContext context) {
    NavigationService.navigateTo(AppRoutes.vehiclePreviewPageView);
  }

  void setIncomeVerification(String path, int id) {
    if (state.incomeVerificationList == null) {
      emit(state.copyWith(incomeVerificationList: []));
    }
    final updatedIncomeVerification =
        state.incomeVerificationList!
            .map(
              (doc) =>
                  doc.id == id
                      ? doc.copyWith(
                        id: id,
                        incomeVerificatitonDoc: NullableValue<String>(path),
                      )
                      : doc,
            )
            .toList();
    emit(state.copyWith(incomeVerificationList: updatedIncomeVerification));
  }

  // void deleteIncomeVerification(IncomeVerification incomeVerification) {
  //   if (state.incomeVerificationList == null) {
  //     emit(state.copyWith(incomeVerificationList: []));
  //   }
  //   // set null for the incomeVerificationDoc field of the specific IncomeVerification
  //   final updatedIncomeVerification =
  //       state.incomeVerificationList!
  //           .map(
  //             (doc) =>
  //                 doc.id == incomeVerification.id
  //                     ? doc.copyWith(
  //                       id: incomeVerification.id,
  //                       incomeVerificatitonDoc: NullableValue<String>(null),
  //                     )
  //                     : doc,
  //           )
  //           .toList();
  //
  //   // Emit the updated state with the modified incomeVerificationList
  //   emit(state.copyWith(incomeVerificationList: updatedIncomeVerification));
  // }

  void onOkayClickOfIncomeVerificationDocPreview(BuildContext context) {
    Navigator.popUntil(
      context,
      (route) => route.settings.name == AppRoutes.documentsView,
    );
    // openIncomeVerificationDialog(context);
  }

  // Add this method to your DocumentsCubit class:
  // Parallel upload version - use this if sequential is too slow

  // Compress image to reduce file size
  Future<String> _compressImage(String imagePath) async {
    File? originalFile;
    try {
      originalFile = File(imagePath);
      final Directory tempDir = await getTemporaryDirectory();
      final String targetPath = path.join(
        tempDir.path,
        'compressed_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      // Check if file exists and size
      if (!await originalFile.exists()) {
        throw Exception('File does not exist');
      }

      int originalSize = await originalFile.length();
      print(
        'Original size: ${(originalSize / (1024 * 1024)).toStringAsFixed(2)} MB',
      );

      // If file is already small, don't compress
      if (originalSize < 1 * 1024 * 1024) {
        // Less than 1MB
        print('File already optimized, skipping compression');
        return imagePath;
      }

      // Progressive compression based on file size
      int quality = 85;
      int maxWidth = 1920;
      int maxHeight = 1920;

      if (originalSize > 10 * 1024 * 1024) {
        // > 10MB
        quality = 60;
        maxWidth = 1280;
        maxHeight = 1280;
      } else if (originalSize > 5 * 1024 * 1024) {
        // > 5MB
        quality = 70;
        maxWidth = 1600;
        maxHeight = 1600;
      }

      // Compress with optimized settings
      final XFile? result = await FlutterImageCompress.compressAndGetFile(
        imagePath,
        targetPath,
        quality: quality,
        minWidth: maxWidth,
        minHeight: maxHeight,
        keepExif: false,
        autoCorrectionAngle: true,
        format: CompressFormat.jpeg, // Force JPEG for better compression
      );

      if (result != null) {
        // Verify compressed file size
        File compressedFile = File(result.path);
        int compressedSize = await compressedFile.length();
        print(
          'Compressed to: ${(compressedSize / (1024 * 1024)).toStringAsFixed(2)} MB',
        );

        // If compression didn't help much, return original
        if (compressedSize >= originalSize * 0.9) {
          await compressedFile.delete();
          return imagePath;
        }

        return result.path;
      } else {
        throw Exception('Compression failed');
      }
    } catch (e) {
      print('Compression error: $e');
      return imagePath; // Return original on error
    }
  }

  // Alternative: Compress at the time of capture/selection
  Future<void> compressIncomeDocumentAtCapture(
    String originalPath,
    int docId,
  ) async {
    try {
      // Compress immediately after capture
      String compressedPath = await _compressImage(originalPath);

      // Delete original large file
      try {
        await File(originalPath).delete();
      } catch (e) {
        print('Could not delete original: $e');
      }

      // Save compressed path to state
      setIncomeVerification(compressedPath, docId);
    } catch (e) {
      print('Compression failed, using original: $e');
      setIncomeVerification(originalPath, docId);
    }
  }

  void openIncomeVerificationDialog(BuildContext context) {
    // showDialog(
    //   context: context,
    //   builder: (context) {
    //     return IncomeVerificationDialog();
    //   },
    // );
  }

  void openIncomeInfoVerificationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return IncomeInfoVerificationDialog();
      },
    );
  }

  void openIncomeVerificationPreviewPage(BuildContext context) {
    NavigationService.navigateTo(AppRoutes.incomeVerificationPreviewPageView);
  }

  void onClickIncomeVerificationDocUploadIcon(
    BuildContext context,
    IncomeVerification incomeVerification,
  ) {
    // Implement your upload logic here
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return DocumentCameraView(
            config: DocumentCaptureConfig.incomeVerification(
              incomeVerification,
            ),
          );
        },
      ),
    );
  }

  void openBankStatementsDialog(BuildContext context) {
    // showDialog(
    //   context: context,
    //   builder: (context) {
    //     return BankStatementsDialog();
    //   },
    // );
  }

  void openBankinfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return BankInfoStatementDialog();
      },
    );
  }

  void openBankStatementsPreviewPage(BuildContext context) {
    NavigationService.navigateTo(AppRoutes.bankStatementsPreviewPageView);
  }

  void onClickBankStatementDocUploadIcon(
    BuildContext context,
    BankStatements bankStatements,
  ) {
    // Implement your upload logic here
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return DocumentCameraView(
            config: DocumentCaptureConfig.bankStatement(bankStatements),
          );
        },
      ),
    );
  }

  void onClickDirectDepositFormUploadIcon(
    BuildContext context,
    DirectDepositForm directDepositForm,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return DocumentCameraView(
            config: DocumentCaptureConfig.directDepositForm(directDepositForm),
          );
        },
      ),
    );
  }

  void setDirectDepositForm(String path, int id) {
    final updatedDirectDepositForm =
        state.directDepositForm?.copyWith(
          id: id,
          directDepositFormDoc: NullableValue<String>(path),
        ) ??
        DirectDepositForm(id: id, directDepositFormDoc: path);
    emit(state.copyWith(directDepositForm: updatedDirectDepositForm));
  }

  void onClickImmigrationDocumentUploadIcon(
    BuildContext context,
    ImmigrationDocument immigrationDocument,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return DocumentCameraView(
            config: DocumentCaptureConfig.immigration(immigrationDocument),
          );
        },
      ),
    );
  }

  void setImmigrationDocument(String path, int id) {
    final updatedImmigrationDocument =
        state.immigrationDocument?.copyWith(
          id: id,
          immigrationDoc: NullableValue<String>(path),
        ) ??
        ImmigrationDocument(id: id, immigrationDoc: path);
    emit(state.copyWith(immigrationDocument: updatedImmigrationDocument));
  }

  void setBankStatements(String path, int id) {
    if (state.bankStatementsList == null) {
      emit(state.copyWith(bankStatementsList: []));
    }
    final updatedBankStatements =
        state.bankStatementsList!
            .map(
              (doc) =>
                  doc.id == id
                      ? doc.copyWith(
                        id: id,
                        bankStatementDoc: NullableValue<String>(path),
                      )
                      : doc,
            )
            .toList();
    emit(state.copyWith(bankStatementsList: updatedBankStatements));
  }

  // void deleteBankStatements(BankStatements bankStatements) {
  //   if (state.bankStatementsList == null) {
  //     emit(state.copyWith(bankStatementsList: []));
  //   }
  //   // set null for the bankStatementDoc field of the specific BankStatements
  //   final updatedBankStatements =
  //       state.bankStatementsList!
  //           .map(
  //             (doc) =>
  //                 doc.id == bankStatements.id
  //                     ? doc.copyWith(
  //                       id: bankStatements.id,
  //                       bankStatementDoc: NullableValue<String>(null),
  //                     )
  //                     : doc,
  //           )
  //           .toList();
  //
  //   // Emit the updated state with the modified bankStatementsList
  //   emit(state.copyWith(bankStatementsList: updatedBankStatements));
  // }

  void onOkayClickOfBankStatementsPreview(BuildContext context) {
    Navigator.popUntil(
      context,
      (route) => route.settings.name == AppRoutes.documentsView,
    );
    // openBankStatementsDialog(context);
  }
}
