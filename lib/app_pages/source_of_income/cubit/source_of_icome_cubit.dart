import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/app_pages/personal_information/cubit/personal_information_state.dart';
import 'package:revun/app_pages/source_of_income/cubit/source_of_income_state.dart';
import 'package:revun/app_pages/source_of_income/source_of_income_view.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/utils/constants.dart';

import '../../../api/base_service.dart';
import '../../../common_widget/app_common_bullet_dialog.dart';
import '../../../routes/app_pages.dart';
import '../../../utils/navigation.dart';
import '../../account_details/cubit/account_details_cubit.dart';

class SourceOfIncomeCubit extends Cubit<SourceOfIncomeState> {
  final BaseService _apiService = BaseService();

  SourceOfIncomeCubit() : super(SourceOfIncomeState());

  void init({bool isEditing = false}) {
    // emit(
    //   SourceOfIncomeState(
    //     occupationList: occupationList,
    //     serviceProviderList: serviceProviderList,
    //     governmentProgramList: governmentProgramsList,
    //     sourceOfIncomeType: SourceOfIncomeType.employed,
    //   ),
    // );

    // loadLatestIncomeData();
  }

  // Load latest income data from API and prefill form
  Future<void> loadLatestIncomeData() async {
    if (state.currentEditingId != null) {
      log(
        'Already editing income with ID: ${state.currentEditingId}, skipping load',
      );
      return;
    }
    try {
      log('Loading latest income data from API...');

      final response = await _apiService.get(
        '/account-information?type=SOURCE_OF_INCOME',
      );

      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data != null && data is List && data.isNotEmpty) {
          final latestIncome = data.first;
          log('Latest income data found: $latestIncome');
          _prefillFormWithApiData(latestIncome);
        } else {
          log('No income data found in API response');
        }
      } else {
        log('Failed to load income data: $response');
      }
    } catch (e) {
      log('Error loading income data: $e');
    }
  }

  // Prefill form with API data
  void _prefillFormWithApiData(Map<String, dynamic> incomeData) {
    try {
      // Map source_of_income string to enum
      SourceOfIncomeType? sourceType;
      final sourceOfIncome = incomeData['source_of_income']?.toString();
      if (sourceOfIncome != null) {
        switch (sourceOfIncome.toLowerCase()) {
          case 'employed':
            sourceType = SourceOfIncomeType.employed;
            break;
          case 'self employed':
            sourceType = SourceOfIncomeType.selfEmployed;
            break;
          case 'government assistance':
            sourceType = SourceOfIncomeType.governmentAssistance;
            break;
          case 'student - no income':
            sourceType = SourceOfIncomeType.studentNoIncome;
            break;
          case 'student - supported by parents or osap':
            sourceType = SourceOfIncomeType.studentSupported;
            break;
        }
      }

      DateTime? startDate;
      final startDateStr = incomeData['start_date']?.toString();
      if (startDateStr != null && startDateStr.isNotEmpty) {
        try {
          startDate = DateTime.parse(startDateStr);
        } catch (e) {
          log('Error parsing start date: $e');
        }
      }

      final email = incomeData['manager_email']?.toString();
      final isEmailValid =
          email != null && email.isNotEmpty ? _isValidEmail(email) : false;

      emit(
        state.copyWith(
          currentEditingId: incomeData['id']?.toString(),
          // Store the ID for updates
          sourceOfIncomeType: sourceType ?? SourceOfIncomeType.employed,
          monthlyIncome: incomeData['monthly_income']?.toString(),
          occupation: incomeData['occupation']?.toString(),
          employer: incomeData['employer']?.toString(),
          manager: incomeData['manager_name']?.toString(),
          email: email,
          isEmailValid: isEmailValid,
          phoneNumber: incomeData['manager_phone_number']?.toString(),
          countryCode: incomeData['country_code']?.toString(),
          schoolName: incomeData['school_name']?.toString(),
          startDate: startDate,
          currentRole: incomeData['position_title']?.toString(),
          serviceProvider: incomeData['service_provided']?.toString(),
          governmentProgram: incomeData['government_program']?.toString(),
        ),
      );

      log('Form prefilled with API data successfully');
    } catch (e) {
      log('Error prefilling form with API data: $e');
    }
  }

  // Save or update income data
  // Future<bool> saveIncomeData() async {
  //   try {
  //     emit(state.copyWith(isLoading: true, errorMessage: null));
  //
  //     // Create data object with proper structure
  //     // Map<String, dynamic> dataItem = {
  //     //   '_delete': 'false', // Always false for save/update operations
  //     // };
  //
  //     // Add ID if updating existing record
  //     if (state.currentEditingId != null && state.currentEditingId!.isNotEmpty) {
  //       dataItem['_id'] = state.currentEditingId;
  //     }
  //
  //     // Add income data fields
  //     dataItem['source_of_income'] = _getSourceOfIncomeString(state.sourceOfIncomeType);
  //
  //     // Add fields only if they have values
  //     if (state.employer != null && state.employer!.isNotEmpty) {
  //       dataItem['employer'] = state.employer;
  //     }
  //     if (state.manager != null && state.manager!.isNotEmpty) {
  //       dataItem['manager_name'] = state.manager;
  //     }
  //     if (state.phoneNumber != null && state.phoneNumber!.isNotEmpty) {
  //       dataItem['manager_phone_number'] = state.phoneNumber;
  //     }
  //     if (state.countryCode != null && state.countryCode!.isNotEmpty) {
  //       dataItem['country_code'] = state.countryCode;
  //     }
  //     if (state.email != null && state.email!.isNotEmpty) {
  //       dataItem['manager_email'] = state.email;
  //     }
  //     if (state.currentRole != null && state.currentRole!.isNotEmpty) {
  //       dataItem['position_title'] = state.currentRole;
  //     }
  //     if (state.occupation != null && state.occupation!.isNotEmpty) {
  //       dataItem['occupation'] = state.occupation;
  //     }
  //     if (state.startDate != null) {
  //       dataItem['start_date'] = state.startDate!.toIso8601String().split('T')[0];
  //     }
  //     if (state.monthlyIncome != null && state.monthlyIncome!.isNotEmpty) {
  //       dataItem['monthly_income'] = int.tryParse(state.monthlyIncome!) ??
  //           int.tryParse(state.monthlyIncome!.replaceAll(RegExp(r'[^\d]'), '')) ?? 0;
  //     }
  //     if (state.serviceProvider != null && state.serviceProvider!.isNotEmpty) {
  //       dataItem['service_provided'] = state.serviceProvider;
  //     }
  //     if (state.governmentProgram != null && state.governmentProgram!.isNotEmpty) {
  //       dataItem['government_program'] = state.governmentProgram;
  //     }
  //     if (state.schoolName != null && state.schoolName!.isNotEmpty) {
  //       dataItem['school_name'] = state.schoolName;
  //     }
  //
  //     final Map<String, dynamic> requestData = {
  //       'type': 'SOURCE_OF_INCOME',
  //       'data': [dataItem],
  //     };
  //
  //     log('Sending data to API: $requestData');
  //
  //     final response = await _apiService.post('/account-information', data: requestData);
  //
  //     emit(state.copyWith(isLoading: false, errorMessage: null));
  //
  //     if (response != null && response['success'] == true) {
  //       log('Income data saved successfully: $response');
  //       return true;
  //     } else {
  //       log('Failed to save income data: $response');
  //       emit(state.copyWith(errorMessage: 'Failed to save data. Please try again.'));
  //       return false;
  //     }
  //   } catch (e) {
  //     log('Error saving income data: $e');
  //     emit(state.copyWith(
  //       isLoading: false,
  //       errorMessage: 'Error saving data: ${e.toString()}',
  //     ));
  //     return false;
  //   }
  // }

  Future<bool> saveIncomeData(BuildContext context) async {
    try {
      // Set loading state
      emit(state.copyWith(isLoading: true, errorMessage: null));

      // Create the data item
      Map<String, dynamic> dataItem = {
        'source_of_income': _getSourceOfIncomeString(state.sourceOfIncomeType),
      };

      if (state.currentEditingId != null &&
          state.currentEditingId!.isNotEmpty) {
        dataItem['_id'] = state.currentEditingId;
      }
      // Add ID only if we're updating an existing record
      if (state.currentEditingId != null &&
          state.currentEditingId!.isNotEmpty) {
        dataItem['_id'] = state.currentEditingId;
      }

      // Add fields only if they have values
      if (state.employer != null && state.employer!.isNotEmpty) {
        dataItem['employer'] = state.employer;
      }
      if (state.manager != null && state.manager!.isNotEmpty) {
        dataItem['manager_name'] = state.manager;
      }
      if (state.phoneNumber != null && state.phoneNumber!.isNotEmpty) {
        dataItem['manager_phone_number'] = state.phoneNumber;
      }
      if (state.countryCode != null && state.countryCode!.isNotEmpty) {
        dataItem['country_code'] = state.countryCode;
      }
      if (state.email != null && state.email!.isNotEmpty) {
        dataItem['manager_email'] = state.email;
      }
      if (state.currentRole != null && state.currentRole!.isNotEmpty) {
        dataItem['position_title'] = state.currentRole;
      }
      if (state.occupation != null && state.occupation!.isNotEmpty) {
        dataItem['occupation'] = state.occupation;
      }
      if (state.startDate != null) {
        dataItem['start_date'] =
            state.startDate!.toIso8601String().split('T')[0];
      }
      if (state.monthlyIncome != null && state.monthlyIncome!.isNotEmpty) {
        dataItem['monthly_income'] =
            double.tryParse(state.monthlyIncome!) ??
            double.tryParse(
              state.monthlyIncome!.replaceAll(RegExp(r'[^\d.]'), ''),
            ) ??
            0.0;
      }
      if (state.serviceProvider != null && state.serviceProvider!.isNotEmpty) {
        dataItem['service_provided'] = state.serviceProvider;
      }
      if (state.governmentProgram != null &&
          state.governmentProgram!.isNotEmpty) {
        dataItem['government_program'] = state.governmentProgram;
      }
      if (state.schoolName != null && state.schoolName!.isNotEmpty) {
        dataItem['school_name'] = state.schoolName;
      }

      final Map<String, dynamic> requestData = {
        'type': 'SOURCE_OF_INCOME',
        'data': [dataItem],
      };

      log('Sending data to API: $requestData');

      final response = await _apiService.post(
        '/account-information',
        data: requestData,
      );

      // Clear loading state
      emit(state.copyWith(isLoading: false, errorMessage: null));

      if (response != null && response['success'] == true) {
        log('Income data saved successfully: $response');
        if (state.currentEditingId == null || state.currentEditingId!.isEmpty) {
          // Extract the ID from the response and store it
          final responseData = response['data'];
          if (responseData != null &&
              responseData is List &&
              responseData.isNotEmpty) {
            final savedItem = responseData.first;
            if (savedItem['id'] != null) {
              emit(
                state.copyWith(currentEditingId: savedItem['id'].toString()),
              );
            }
          }
        }
        context.read<AccountDetailsCubit>().fetchAccountInformation();

        loadAllIncomeData();
        // Clear the currentEditingId after successful save to prevent duplicate updates
        emit(state.copyWith(currentEditingId: null));

        return true;
      } else {
        log('Failed to save income data: $response');
        emit(
          state.copyWith(
            errorMessage:
                AppLocalizations.of(context).sourceFailedToSaveData,
          ),
        );
        return false;
      }
    } catch (e) {
      log('Error saving income data: $e');
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Error saving data: ${e.toString()}',
        ),
      );
      return false;
    }
  }

  // Delete selected income sources
  Future<bool> deleteSelectedIncomes(
    BuildContext context,
    List<int> selectedIndices,
  ) async {
    try {
      emit(state.copyWith(isLoading: true));
      print("----${selectedIndices}");
      final currentList = List<SourceOfIncomeData>.from(
        state.sourceOfIncomeList ?? [],
      );
      List<Map<String, dynamic>> dataToDelete = [];
      print("--2--${currentList}");
      // Create delete requests for selected items
      for (int index in selectedIndices) {
        if (index >= 0 && index < currentList.length) {
          final income = currentList[index];
          if (income.id != null && income.id!.isNotEmpty) {
            dataToDelete.add({'_id': income.id, '_delete': 'true'});
          }
        }
      }

      if (dataToDelete.isNotEmpty) {
        final Map<String, dynamic> requestData = {
          'type': 'SOURCE_OF_INCOME',
          'data': dataToDelete,
        };

        log('Deleting income sources: $requestData');

        final response = await _apiService.post(
          '/account-information',
          data: requestData,
        );

        if (response != null && response['success'] == true) {
          // Remove deleted items from local list
          // loadLatestIncomeData();
          loadAllIncomeData();
          context.read<AccountDetailsCubit>().fetchAccountInformation();

          // selectedIndices.sort((a, b) => b.compareTo(a));
          // for (int index in selectedIndices) {
          //   if (index >= 0 && index < currentList.length) {
          //     currentList.removeAt(index);
          //   }
          // }
          clearSelectedSource();
          // emit(state.copyWith(
          //   sourceOfIncomeList: currentList,
          //   isLoading: false,
          // ));

          log(
            'Deleted ${selectedIndices.length} income source(s) successfully',
          );

          return true;
        } else {
          log('Failed to delete income sources: $response');
          emit(
            state.copyWith(
              isLoading: false,
              errorMessage:
                  AppLocalizations.of(context).sourceFailedToDeleteIncomeSources,
            ),
          );
          return false;
        }
      } else {
        emit(state.copyWith(isLoading: false));
        log('No valid IDs found for deletion');
        return false;
      }
    } catch (e) {
      log('Error deleting income sources: $e');
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage:
              AppLocalizations.of(context).sourceFailedToDeleteIncomeSources,
        ),
      );
      return false;
    }
  }

  // Load all income data from API
  Future<void> loadAllIncomeData() async {
    try {
      // Use isListLoading (not isLoading) so loading the saved-income list does
      // not make the form's Next/Save button show a spinner.
      emit(state.copyWith(isListLoading: true));

      final response = await _apiService.get(
        '/account-information?type=SOURCE_OF_INCOME',
      );

      if (response != null && response['success'] == true) {
        log("response data-----${response['data']}-----");
        final data = response['data'];
        if (data != null && data is List) {
          List<SourceOfIncomeData> incomeList = [];

          for (var item in data) {
            final incomeData = _mapApiDataToIncomeData(item);
            if (incomeData != null) {
              incomeList.add(incomeData);
            }
          }

          emit(
            state.copyWith(sourceOfIncomeList: incomeList, isListLoading: false),
          );
          log('Loaded ${incomeList.length} income sources');
        } else {
          emit(state.copyWith(sourceOfIncomeList: [], isListLoading: false));
        }
      } else {
        emit(state.copyWith(sourceOfIncomeList: [], isListLoading: false));
      }
    } catch (e) {
      log('Error loading all income data: $e');
      emit(
        state.copyWith(
          isListLoading: false,
          errorMessage: 'Failed to load income data',
        ),
      );
    }
  }

  // Map API data to SourceOfIncomeData object
  SourceOfIncomeData? _mapApiDataToIncomeData(Map<String, dynamic> apiData) {
    try {
      SourceOfIncomeType? sourceType;
      final sourceOfIncome = apiData['source_of_income']?.toString();
      if (sourceOfIncome != null) {
        switch (sourceOfIncome.toLowerCase()) {
          case 'employed':
            sourceType = SourceOfIncomeType.employed;
            break;
          case 'self employed':
            sourceType = SourceOfIncomeType.selfEmployed;
            break;
          case 'government assistance':
            sourceType = SourceOfIncomeType.governmentAssistance;
            break;
          case 'student - no income':
            sourceType = SourceOfIncomeType.studentNoIncome;
            break;
          case 'student - supported by parents or osap':
            sourceType = SourceOfIncomeType.studentSupported;
            break;
        }
      }

      if (sourceType == null) return null;

      DateTime? startDate;
      final startDateStr = apiData['start_date']?.toString();
      if (startDateStr != null && startDateStr.isNotEmpty) {
        try {
          startDate = DateTime.parse(startDateStr);
        } catch (e) {
          log('Error parsing start date: $e');
        }
      }

      return SourceOfIncomeData(
        id: apiData['id']?.toString(),
        // Store the ID
        sourceOfIncomeType: sourceType,
        monthlyIncome: apiData['monthly_income']?.toString(),
        occupation: apiData['occupation']?.toString(),
        employer: apiData['employer']?.toString(),
        manager: apiData['manager_name']?.toString(),
        email: apiData['manager_email']?.toString(),
        phoneNumber: apiData['manager_phone_number']?.toString(),
        countryCode: apiData['country_code']?.toString(),
        schoolName: apiData['school_name']?.toString(),
        startDate: startDate,
        currentRole: apiData['position_title']?.toString(),
        serviceProvider: apiData['service_provided']?.toString(),
        governmentProgram: apiData['government_program']?.toString(),
      );
    } catch (e) {
      log('Error mapping API data to SourceOfIncomeData: $e');
      return null;
    }
  }

  // Edit income source - populate form with selected income data
  void editIncomeSource(SourceOfIncomeData incomeData, int index) {
    // Clear all state first to avoid conflicts
    emit(
      SourceOfIncomeState(
        occupationList: occupationList,
        serviceProviderList: serviceProviderList,
        governmentProgramList: governmentProgramsList,
        sourceOfIncomeList: state.sourceOfIncomeList,
      ),
    );

    // Then set the new editing state
    final isEmailValid =
        incomeData.email != null && incomeData.email!.isNotEmpty
            ? _isValidEmail(incomeData.email!)
            : false;

    emit(
      state.copyWith(
        currentEditingId: incomeData.id,
        // currentEditingIndex: index, // Add this to track which item is being edited
        sourceOfIncomeType: incomeData.sourceOfIncomeType,
        monthlyIncome: incomeData.monthlyIncome,
        occupation: incomeData.occupation,
        employer: incomeData.employer,
        manager: incomeData.manager,
        email: incomeData.email,
        isEmailValid: isEmailValid,
        phoneNumber: incomeData.phoneNumber,
        countryCode: incomeData.countryCode,
        schoolName: incomeData.schoolName,
        startDate: incomeData.startDate,
        currentRole: incomeData.currentRole,
        serviceProvider: incomeData.serviceProvider,
        governmentProgram: incomeData.governmentProgram,
      ),
    );
  }

  // Clear form data and reset editing state
  void clearFormData() {
    emit(
      SourceOfIncomeState(
        occupationList: occupationList,
        serviceProviderList: serviceProviderList,
        governmentProgramList: governmentProgramsList,
        sourceOfIncomeList: state.sourceOfIncomeList,
        currentEditingId: null, // Clear editing ID
      ),
    );
  }

  void clearSelectedSource() {
    emit(
      SourceOfIncomeState(
        occupationList: occupationList,
        serviceProviderList: serviceProviderList,
        governmentProgramList: governmentProgramsList,
        sourceOfIncomeList: state.sourceOfIncomeList,
        currentEditingId: null,
        // Clear editing ID
        sourceOfIncomeType: null, // Set default type
      ),
    );
  }

  // Helper method to convert SourceOfIncomeType to string
  String _getSourceOfIncomeString(SourceOfIncomeType? type) {
    switch (type) {
      case SourceOfIncomeType.employed:
        return 'Employed';
      case SourceOfIncomeType.selfEmployed:
        return 'Self Employed';
      case SourceOfIncomeType.governmentAssistance:
        return 'Government Assistance';
      case SourceOfIncomeType.studentNoIncome:
        return 'Student - No Income';
      case SourceOfIncomeType.studentSupported:
        return 'Student - Supported by parents or osap';
      default:
        return 'Employed';
    }
  }

  // Validate step 2 fields
  bool validateStep2() {
    bool isValid = true;
    Map<String, dynamic> updates = {};

    if (state.sourceOfIncomeType == null) {
      updates['sourceOfIncomeError'] = ErrorMessage(
        true,
        'Please select income type',
      );
      isValid = false;
    } else {
      updates['sourceOfIncomeError'] = null;
    }

    switch (state.sourceOfIncomeType) {
      case SourceOfIncomeType.employed:
        if (state.occupation == null || state.occupation!.isEmpty) {
          updates['occupationError'] = ErrorMessage(
            true,
            'Please select occupation',
          );
          isValid = false;
        } else {
          updates['occupationError'] = null;
        }
        if (state.monthlyIncome == null || state.monthlyIncome!.isEmpty) {
          updates['monthlyIncomeError'] = ErrorMessage(
            true,
            'Please enter monthly income',
          );
          isValid = false;
        } else {
          updates['monthlyIncomeError'] = null;
        }
        if (state.currentRole == null || state.currentRole!.isEmpty) {
          updates['currentRoleError'] = ErrorMessage(
            true,
            'Please enter current role',
          );
          isValid = false;
        } else {
          updates['currentRoleError'] = null;
        }
        if (state.startDate == null) {
          updates['startDateError'] = ErrorMessage(
            true,
            'Please select start date',
          );
          isValid = false;
        } else {
          updates['startDateError'] = null;
        }
        break;
      case SourceOfIncomeType.selfEmployed:
        if (state.monthlyIncome == null || state.monthlyIncome!.isEmpty) {
          updates['monthlyIncomeError'] = ErrorMessage(
            true,
            'Please enter monthly income',
          );
          isValid = false;
        } else {
          updates['monthlyIncomeError'] = null;
        }
        if (state.serviceProvider == null || state.serviceProvider!.isEmpty) {
          updates['serviceProviderError'] = ErrorMessage(
            true,
            'Please select service provider',
          );
          isValid = false;
        } else {
          updates['serviceProviderError'] = null;
        }
        break;
      case SourceOfIncomeType.governmentAssistance:
        if (state.monthlyIncome == null || state.monthlyIncome!.isEmpty) {
          updates['monthlyIncomeError'] = ErrorMessage(
            true,
            'Please enter monthly income',
          );
          isValid = false;
        } else {
          updates['monthlyIncomeError'] = null;
        }
        if (state.governmentProgram == null ||
            state.governmentProgram!.isEmpty) {
          // Change this line - was setting serviceProviderError incorrectly
          updates['governmentProgramError'] = ErrorMessage(
            true,
            'Please select government program',
          );
          isValid = false;
        } else {
          updates['governmentProgramError'] = null;
        }
        break;
      case SourceOfIncomeType.studentNoIncome:
      case SourceOfIncomeType.studentSupported:
        if (state.schoolName == null || state.schoolName!.isEmpty) {
          updates['currentRoleError'] = ErrorMessage(
            true,
            'Please enter school name',
          );
          isValid = false;
        } else {
          updates['currentRoleError'] = null;
        }
        if (state.sourceOfIncomeType == SourceOfIncomeType.studentSupported) {
          if (state.monthlyIncome == null || state.monthlyIncome!.isEmpty) {
            updates['monthlyIncomeError'] = ErrorMessage(
              true,
              'Please enter monthly income',
            );
            isValid = false;
          } else {
            updates['monthlyIncomeError'] = null;
          }
        }
        break;
      default:
        break;
    }

    emit(
      state.copyWith(
        sourceOfIncomeError: updates['sourceOfIncomeError'],
        occupationError: updates['occupationError'],
        monthlyIncomeError: updates['monthlyIncomeError'],
        currentRoleError: updates['currentRoleError'],
        startDateError: updates['startDateError'],
        serviceProviderError: updates['serviceProviderError'],
        governmentProgramError: updates['governmentProgramError'],
      ),
    );

    return isValid;
  }

  // Validate step 3 fields based on income type
  bool validateStep3() {
    bool isValid = true;

    switch (state.sourceOfIncomeType) {
      case SourceOfIncomeType.employed:
        if (state.employer == null || state.employer!.isEmpty) {
          isValid = false;
        }
        // Manager name is mandatory.
        if (state.manager == null || state.manager!.isEmpty) {
          isValid = false;
        }
        // At least one of manager email / phone is mandatory (not both). Any
        // provided contact must be valid.
        final hasManagerEmail = state.email != null && state.email!.isNotEmpty;
        final hasManagerPhone =
            state.phoneNumber != null && state.phoneNumber!.isNotEmpty;
        if (!hasManagerEmail && !hasManagerPhone) {
          isValid = false;
        }
        if (hasManagerEmail && state.isEmailValid != true) {
          isValid = false;
        }
        if (hasManagerPhone && state.isPhoneButtonEnabled != true) {
          isValid = false;
        }
        break;
      case SourceOfIncomeType.selfEmployed:
        if (state.serviceProvider == null || state.serviceProvider!.isEmpty) {
          isValid = false;
        }
        break;
      case SourceOfIncomeType.governmentAssistance:
        if (state.governmentProgram == null ||
            state.governmentProgram!.isEmpty) {
          isValid = false;
        }
        break;
      case SourceOfIncomeType.studentNoIncome:
      case SourceOfIncomeType.studentSupported:
        if (state.schoolName == null || state.schoolName!.isEmpty) {
          isValid = false;
        }
        break;
      default:
        break;
    }

    return isValid;
  }

  // Save income type change (for Step 1)
  Future<bool> saveIncomeTypeChange() async {
    if (state.sourceOfIncomeType == null) return false;

    try {
      emit(state.copyWith(isLoading: true, errorMessage: null));

      Map<String, dynamic> dataItem = {
        // '_delete': 'false',
        'source_of_income': _getSourceOfIncomeString(state.sourceOfIncomeType),
      };

      // Add ID if updating existing record
      if (state.currentEditingId != null &&
          state.currentEditingId!.isNotEmpty) {
        dataItem['_id'] = state.currentEditingId;
      }

      // Add additional fields based on type
      if (state.sourceOfIncomeType == SourceOfIncomeType.studentNoIncome ||
          state.sourceOfIncomeType == SourceOfIncomeType.studentSupported) {
        if (state.schoolName != null && state.schoolName!.isNotEmpty) {
          dataItem['school_name'] = state.schoolName;
        }
      }

      if (state.sourceOfIncomeType == SourceOfIncomeType.studentSupported) {
        if (state.monthlyIncome != null && state.monthlyIncome!.isNotEmpty) {
          dataItem['monthly_income'] =
              double.tryParse(state.monthlyIncome!) ??
              double.tryParse(
                state.monthlyIncome!.replaceAll(RegExp(r'[^\d.]'), ''),
              ) ??
              0.0;
        }
      }

      final Map<String, dynamic> requestData = {
        'type': 'SOURCE_OF_INCOME',
        'data': [dataItem],
      };

      log('Saving income type change: $requestData');

      final response = await _apiService.post(
        '/account-information',
        data: requestData,
      );

      emit(state.copyWith(isLoading: false, errorMessage: null));

      if (response != null && response['success'] == true) {
        log('Income type change saved successfully: $response');
        return true;
      } else {
        log('Failed to save income type change: $response');
        emit(
          state.copyWith(
            errorMessage: 'Failed to save income type. Please try again.',
          ),
        );
        return false;
      }
    } catch (e) {
      log('Error saving income type change: $e');
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Error saving income type: ${e.toString()}',
        ),
      );
      return false;
    }
  }

  // Update existing income data (alias for saveIncomeData for backward compatibility)
  Future<bool> updateIncomeData(BuildContext context) async {
    return await saveIncomeData(context);
  }

  void onPhoneChanged(
    String phoneNumber, {
    required bool isButtonEnabled,
    required String? showError,
    required String? countryCode,
  }) {
    emit(
      state.copyWith(
        phoneNumber: phoneNumber,
        phoneErrorText: showError,
        countryCode: countryCode,
        isPhoneButtonEnabled: isButtonEnabled,
      ),
    );
  }

  void selectSourceOfIncome(SourceOfIncomeType? sourceIncomeType) {
    emit(
      state.copyWith(sourceOfIncomeType: sourceIncomeType, monthlyIncome: null),
    );
  }

  void onCurrentRoleChanged(String value) {
    emit(state.copyWith(currentRole: value));
  }

  void selectOccupation(String? value) {
    emit(state.copyWith(occupation: value));
  }

  void selectServiceProvider(String? value) {
    emit(state.copyWith(serviceProvider: value));
  }

  void selectgovernmentProgram(String? value) {
    emit(state.copyWith(governmentProgram: value));
  }

  void onEmployerChanged(String? value) {
    emit(state.copyWith(employer: value));
  }

  void onNameChanged(String? value) {
    emit(state.copyWith(manager: value));
  }

  void onSchoolNameChanged(String? value) {
    emit(state.copyWith(schoolName: value));
  }

  void onCountryCodeChanged(String? value) {
    emit(state.copyWith(countryCode: value));
  }

  void onEmailChanged(String email) {
    final isValid = _isValidEmail(email);
    emit(state.copyWith(email: email, isEmailValid: isValid));
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.+]+@([\w-]+\.)+[\w-]{2,}$');
    return emailRegex.hasMatch(email);
  }

  void onStartDateChanged(DateTime? value) {
    emit(state.copyWith(startDate: value));
  }

  void onMonthlyIncomeChanged(String? value) {
    final cleaned = value?.replaceAll(RegExp(r'[^\d]'), '');
    emit(state.copyWith(monthlyIncome: cleaned));
  }

  void onNextButton1Pressed() {
    NavigationService.navigateTo(AppRoutes.sourceOfIncomeView2);
  }

  Future<void> addAdditionalButtonClicked(BuildContext context) async {
    try {
      print("Adding current pet and preparing for next...");

      emit(state.copyWith(isLoading: true));

      // Save the current pet data to API
      final success = await saveIncomeTypeChange();

      if (success) {
        print("Current pet saved successfully");
        context.read<AccountDetailsCubit>().fetchAccountInformation();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).sourceDataAddedSuccessfully,
            ),
            backgroundColor: Colors.green,
          ),
        );
        // Reload all pets from API to get the updated list
        await loadAllIncomeData();

        // Clear the form for next pet
        clearSelectedSource();

        print("Form cleared ");
      } else {
        emit(state.copyWith(isLoading: false));
        print("Failed to save current pet");
      }
    } catch (e) {
      print("Error in addCurrentPetAndPrepareNext: $e");
      emit(state.copyWith(isLoading: false));
    }
  }

  void onNextButton2Pressed() {
    if (state.sourceOfIncomeType == SourceOfIncomeType.selfEmployed) {
      return;
    }
    NavigationService.navigateTo(AppRoutes.sourceOfIncomeView3);
  }

  void onNextButton3Pressed() {
    emit(
      state.copyWith(
        sourceOfIncomeList: [
          ...state.sourceOfIncomeList ?? [],
          SourceOfIncomeData(
            sourceOfIncomeType: state.sourceOfIncomeType!,
            countryCode: state.countryCode,
            phoneNumber: state.phoneNumber,
            email: state.email,
            occupation: state.occupation,
            serviceProvider: state.serviceProvider,
            governmentProgram: state.governmentProgram,
            employer: state.employer,
            manager: state.manager,
            schoolName: state.schoolName,
            startDate: state.startDate,
            monthlyIncome: state.monthlyIncome,
            currentRole: state.currentRole,
          ),
        ],
      ),
    );
  }

  void showAdditionalIncomeDialog(
    BuildContext context, {
    int? navigate,
    bool isGotoInvite = false,
  }) {
    print("isGotoInvite ==> ${isGotoInvite}");
    showDialog(
      context: context,

      builder:
          (_) => AppCommonBulletDialog(
            title: AppLocalizations.of(context).sourceTaxBenefitsDialogTitle,

            description:
                AppLocalizations.of(context).sourceTaxBenefitsDialogDescription,

            bulletPoints: [
              AppLocalizations.of(context).sourceBenefitProvincialTerritorial,
              AppLocalizations.of(context).sourceBenefitCanadaChild,
              AppLocalizations.of(context).sourceBenefitCanadaWorkers,
              AppLocalizations.of(context).sourceBenefitClimateAction,
              AppLocalizations.of(context).sourceBenefitDisabilityTaxCredit,
              AppLocalizations.of(context).sourceBenefitEmploymentInsurance,
              AppLocalizations.of(context).sourceBenefitGstHstCredit,
              AppLocalizations.of(context).sourceBenefitOldAgeSecurity,
              AppLocalizations.of(context).sourceBenefitGuaranteedIncomeSupplement,
            ],

            addition: true,
            primaryButtonText: AppLocalizations.of(context).sourceAdditionalIncome,
            secondaryButtonText: AppLocalizations.of(context).sourceSkip,
            onPrimaryPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              if (navigate == 1) {
                Navigator.of(context).pop();
              }
              context.read<SourceOfIncomeCubit>().clearSelectedSource();
              context.read<SourceOfIncomeCubit>().selectSourceOfIncome(
                SourceOfIncomeType.governmentAssistance,
              );
              // Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => SourceOfIncomeView2(showStepIndicator: true),
                ),
              );
            },
            onSecondaryPressed: () {
              if (state.sourceOfIncomeType !=
                      SourceOfIncomeType.governmentAssistance &&
                  state.sourceOfIncomeType != SourceOfIncomeType.selfEmployed) {
                // Navigator.pop(context);
              }
              // Skip: pop back to the "My Details" page.
              Navigator.of(context).pop();
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
          ),
    );
  }

  void selectStartDate(BuildContext context) {
    showCustomDatePicker(
      context: context,
      initialDate: state.startDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      // lastDate: DateTime.now().add(const Duration(days: 365)),
    ).then((selectedDate) {
      // showDatePicker(
      //   context: context,
      //   initialDate: state.startDate ?? DateTime.now(),
      //   firstDate: DateTime(2000),
      //   lastDate: DateTime(2100),
      //   builder: (context, child) {
      //     return Theme(
      //       data: ThemeData.light().copyWith(
      //         primaryColor: AppColors.primaryColor,
      //         colorScheme: ColorScheme.light(primary: AppColors.primaryColor),
      //         buttonTheme: ButtonThemeData(textTheme: ButtonTextTheme.primary),
      //       ),
      //       child: child!,
      //     );
      //   },
      // ).then((selectedDate) {
      if (selectedDate != null) {
        emit(state.copyWith(startDate: selectedDate));
      }
    });
  }

  // Add a new income source to the list
  void addIncomeToList() {
    final currentIncome = SourceOfIncomeData(
      sourceOfIncomeType: state.sourceOfIncomeType!,
      countryCode: state.countryCode,
      phoneNumber: state.phoneNumber,
      email: state.email,
      occupation: state.occupation,
      serviceProvider: state.serviceProvider,
      governmentProgram: state.governmentProgram,
      employer: state.employer,
      manager: state.manager,
      schoolName: state.schoolName,
      startDate: state.startDate,
      monthlyIncome: state.monthlyIncome,
      currentRole: state.currentRole,
    );

    final currentList = List<SourceOfIncomeData>.from(
      state.sourceOfIncomeList ?? [],
    );
    currentList.add(currentIncome);

    emit(state.copyWith(sourceOfIncomeList: currentList));
  }
}

// Static data lists remain the same
List<String> serviceProviderList = [
  'Professional services (eg., Accountant Consultant, Therapist)',
  'Trade & contracting (eg., Electrician, Painter, Plumber)',
  'E-commerce (eg., Shopify, Amazon, Drop shipping)',
  'Real estate (eg., Agent, Investor property manager',
  'Marketing & media (eg., Social media manager, Content creator)',
  'Health & wellness (Eg., Personal trainer, Therapist, Esthetician)',
  'Transportation (eg., Uber, Delivery driver, Courier)',
  'Tech & IT (eg., App developer, Freelancer, IT services)',
  'Creative services (eg., Photographer, Graphics designer, Social media)',
];

List<String> governmentProgramsList = [
  'Assistive Devices Program (ADP)',
  'Canada Pension Plan',
  'Canada Child Benefit (CCB)',
  'Canada Workers Benefit (CWB)',
  'CPP Disability (CCP-D)',
  'Employment Insurance (EI)',
  'Guaranteed Income Supplement (GIS)',
  'Indigenous Services Canada Income Assistance',
  'Legal Aid Ontario Support',
  'ODSP (Ontario Disability Support Program)',
  'Old Age Security (OAS)',
  'Ontario Child Benefit (OCB)',
  'Ontario Guaranteed Annual Income System',
  'Ontario Works (OW)',
  'Parental Leave Benefit',
  'Resettlement Assistance Program (For newcomers or refugees)',
  'Social Assistance (General/Welfare)',
  'Utility Relief (LEAP Program Or Ontario Energy Support Program - OESP)',
  'Non Insured Health Benefits (NHB) Program',
  'Veterans Affairs Benefits',
];

List<String> occupationList = [
  'Accountant',
  'Actor',
  'Actuary',
  'Administrative Assistant',
  'Advertising Executive',
  'Advertising Manager',
  'Aerospace Engineer',
  'Agricultural Engineer',
  'Agronomist',
  'Air Traffic Controller',
  'Aircraft Engineer',
  'Aircraft Technician',
  'Airline Pilot',
  'Alarm Installer',
  'Alchemist',
  'Analyst',
  'Animator',
  'Animal Behaviorist',
  'Animal Caretaker',
  'Animal Nutritionist',
  'Animal Technician',
  'Anthropologist',
  'App Developer',
  'Archaeologist',
  'Architect',
  'Art Curator',
  'Art Director',
  'Art Therapist',
  'Artist',
  'Assembler',
  'Athletic Trainer',
  'Attorney',
  'Auditor',
  'Author',
  'Auto Mechanic',
  'Bailiff',
  'Baker',
  'Bank Branch Manager',
  'Banker',
  'Barber',
  'Barista',
  'Barrel Maker',
  'Behavioral Therapist',
  'Biochemist',
  'Biological Technician',
  'Biologist',
  'Bioinformatics Specialist',
  'Blacksmith',
  'Blaster',
  'Blogger',
  'Bookkeeper',
  'Botanist',
  'Brand Ambassador',
  'Builder',
  'Building Inspector',
  'Business Analyst',
  'Business Development Representative',
  'Butcher',
  'Cabinet Maker',
  'Career Coach',
  'Carpenter',
  'Cardiologist',
  'Cartographer',
  'Chef',
  'Chef de Partie',
  'Chemical Engineer',
  'Chemical Technician',
  'Chemist',
  'Chiropractor',
  'Childcare Provider',
  'Chief Marketing Officer',
  'Choreographer',
  'Civil Engineer',
  'Claims Adjuster',
  'Clothing Designer',
  'Cloud Architect',
  'Coach',
  'Commercial Pilot',
  'Commercial Real Estate Agent',
  'Construction Manager',
  'Consultant',
  'Content Creator',
  'Copy Editor',
  'Copywriter',
  'Corporate Trainer',
  'Cost Accounting Specialist',
  'Costume Designer',
  'Court Reporter',
  'Courier',
  'Cryptocurrency Analyst',
  'Curator',
  'Customer Service Representative',
  'Customer Success Manager',
  'Cybersecurity Consultant',
  'Dance Instructor',
  'Data Analyst',
  'Data Entry Clerk',
  'Data Privacy Officer',
  'Data Privacy Specialist',
  'Database Administrator',
  'Debt Collection Specialist',
  'Dental Assistant',
  'Dental Hygienist',
  'Dentist',
  'Designer',
  'Dietitian',
  'Digital Content Manager',
  'Digital Marketing Specialist',
  'Director',
  'E-commerce Manager',
  'Economist',
  'Editor',
  'Electric Power Systems Engineer',
  'Electrician',
  'Emergency Medical Technician (EMT)',
  'Entertainment Lawyer',
  'Environmental Consultant',
  'Environmental Health Specialist',
  'Environmental Scientist',
  'Estate Planner',
  'Event Coordinator',
  'Event Photographer',
  'Executive Assistant',
  'Executive Coach',
  'Family Therapist',
  'Fashion Designer',
  'Fashion Merchandiser',
  'Fashion Model',
  'Fashion Stylist',
  'Federal Agent',
  'Film Director',
  'Film Editor',
  'Fine Artist',
  'Fire Inspector',
  'Firefighter',
  'Fitness Trainer',
  'Flight Attendant',
  'Florist',
  'Food Scientist',
  'Forensic Investigator',
  'Forester',
  'Freelance Writer',
  'Freight Coordinator',
  'Funeral Director',
  'Funeral Service Manager',
  'Fundraiser',
  'Genetic Counselor',
  'Geographer',
  'Geologist',
  'Graphic Designer',
  'Graphic Illustrator',
  'Growth Hacker',
  'Hair Stylist',
  'Health & Wellness Coach',
  'Health Coach',
  'Health Educator',
  'Health Inspector',
  'Historian',
  'Home Health Aide',
  'Hotel Concierge',
  'Hotel Manager',
  'Human Resources Manager',
  'Humanitarian Worker',
  'Immigration Consultant',
  'Industrial Designer',
  'Industrial Engineer',
  'Information Systems Manager',
  'Insurance Agent',
  'Insurance Broker',
  'Insurance Underwriter',
  'Interior Designer',
  'Interior Stylist',
  'Interpreter',
  'Investment Analyst',
  'IT Auditor',
  'IT Specialist',
  'Journalist',
  'Judge',
  'Laboratory Technician',
  'Landscaper',
  'Legal Advisor',
  'Legal Secretary',
  'Librarian',
  'Life Coach',
  'Logistician',
  'Logistics Coordinator',
  'Machine Learning Engineer',
  'Machine Operator',
  'Management Consultant',
  'Marine Engineer',
  'Market Research Analyst',
  'Marketing Consultant',
  'Marketing Manager',
  'Massage Therapist',
  'Mechanic',
  'Mechanical Technician',
  'Medical Assistant',
  'Medical Laboratory Technician',
  'Medical Records Technician',
  'Mental Health Advocate',
  'Mental Health Counselor',
  'Meteorologist',
  'Microbiologist',
  'Mining Engineer',
  'Mobile App Developer',
  'Mobile Developer',
  'Motion Graphics Designer',
  'Mortgage Broker',
  'Music Producer',
  'Nail Technician',
  'Nanny',
  'Network Administrator',
  'Nurse',
  'Nurse Practitioner',
  'Nutritionist',
  'Occupational Health & Safety Specialist',
  'Occupational Therapist',
  'Office Manager',
  'Operations Director',
  'Optometrist',
  'Paralegal',
  'Park Ranger',
  'Patent Agent',
  'Patent Examiner',
  'Personal Assistant',
  'Personal Shopper',
  'Pharmacist',
  'Philanthropist',
  'Phlebotomist',
  'Photojournalist',
  'Photographer',
  'Physical Therapist',
  'Physician',
  'Physicist',
  'Pilot',
  'Plumber',
  'Police Officer',
  'Political Campaign Manager',
  'Political Scientist',
  'Postman',
  'Private Investigator',
  'Process Improvement Specialist',
  'Professor',
  'Programmer',
  'Program Manager',
  'Project Manager',
  'Property Manager',
  'Psychiatrist',
  'Psychologist',
  'Public Relations Specialist',
  'Quality Assurance Analyst',
  'Quality Control Manager',
  'Radio Host',
  'Real Estate Agent',
  'Real Estate Appraiser',
  'Rehabilitation Counselor',
  'Research Coordinator',
  'Research Scientist',
  'Restaurant Manager',
  'Retail Buyer',
  'Retail Manager',
  'Retail Stocker',
  'Robotics Engineer',
  'Safety Engineer',
  'Sales Coordinator',
  'Sales Engineer',
  'Sales Executive',
  'Sales Manager',
  'School Principal',
  'Screenwriter',
  'Science Communicator',
  'Security Guard',
  'Server',
  'Ship Captain',
  'Social Media Manager',
  'Social Worker',
  'Software Architect',
  'Software Developer',
  'Software Engineer',
  'Software Tester',
  'Sound Engineer',
  'Special Education Teacher',
  'Speech Pathologist',
  'Speech-Language Pathologist',
  'Sports Manager',
  'Statistical Analyst',
  'Statistician',
  'Stockbroker',
  'Surgeon',
  'Surveyor',
  'Sustainability Consultant',
  'Systems Analyst',
  'Talent Agent',
  'Tax Advisor',
  'Teacher',
  'Technical Support Specialist',
  'Technical Trainer',
  'Technician',
  'Tech Startup Founder',
  'Telecommunication Engineer',
  'Telemarketer',
  'Television Producer',
  'Therapist',
  'Tour Guide',
  'Traffic Engineer',
  'Transit Planner',
  'Translator',
  'Transportation Planner',
  'Travel Agent',
  'Travel Consultant',
  'Truck Driver',
  'Urban Planner',
  'UX/UI Designer',
  'Veterinarian',
  'Video Game Designer',
  'Virtual Event Coordinator',
  'Voiceover Artist',
  'Waiter/Waitress',
  'Water Treatment Specialist',
  'Web Content Manager',
  'Web Designer',
  'Web Developer',
  'Web Security Consultant',
  'Webmaster',
  'Wedding Planner',
  'Wellness Coordinator',
  'Welder',
  'Wildlife Biologist',
  'Writer',
  'Youth Worker',
  'Zookeeper',
  'Zoologist',
];
