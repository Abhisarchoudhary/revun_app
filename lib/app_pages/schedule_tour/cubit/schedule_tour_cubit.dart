import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/api/api_service/account_details.dart';
import 'package:revun/api/api_service/property_services.dart';
import 'package:revun/api/api_service/tour_and_task_services.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/documents/cubit/documents_state.dart';
import 'package:revun/app_pages/personal_information/cubit/personal_information_state.dart';
import 'package:revun/app_pages/schedule_tour/cubit/schedule_tour_state.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/models/tour_and_task/create_tour_model.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/models/tour_and_task/tour_slots.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/constants.dart'
    show
        occupationList,
        token,
        staticPropertyID,
        sourceOfIncomeOptions,
        showCustomDatePicker;
import 'package:revun/utils/navigation.dart';

List<String> creditScoreList = [
  "New To Canada",
  "350 - 399",
  "400 - 449",
  "450 - 499",
  "500 - 549",
  "550 - 599",
  "600 - 649",
  "650 - 699",
  "700 - 749",
  "750 - 799",
  "800+",
];
//
// List<String> sourceOfIncome = [
//   "Employed",
//   "Self-Employed",
//   "Government Assistance",
//   "Student- No Income",
//   "Student- Supported by parents or osap",
// ];

class ScheduleTourCubit extends Cubit<ScheduleTourState> {
  ScheduleTourCubit() : super(ScheduleTourState());

  void init(String propertyId) async {
    // Reuse the move-in date saved on a previous visit, if any.
    final String? savedMoveIn = PreferencesManager.getString(
      PreferencesKeys.preferredMoveInDate,
    );
    final DateTime? savedMoveInDate =
        savedMoveIn != null ? DateTime.tryParse(savedMoveIn) : null;
    emit(
      ScheduleTourState(
        propertyId: propertyId,
        stepOfBooking: 1,
        selectedTourType: null,
        selectedDate: null,
        selectedTimeSlot: null,
        preferredMoveInDate: savedMoveInDate,
        availableCreditScores: creditScoreList,
        availableOccupations: occupationList,
        availableSourcesOfIncome: sourceOfIncomeOptions,
      ),
    );
    PropertyServices.getPropertyDetails(propertyId: propertyId).then((value) {
      emit(state.copyWith(propertyDetails: value));
    });
    TourAndTaskServices.fetchUserData().then((value) {
      emit(state.copyWith(tourUserDataResponse: value));
    });
  }

  bool get isFormValid {
    final s = state;
    return (s.selectedCreditScore != null &&
            s.monthlyIncome != null &&
            s.monthlyIncome!.isNotEmpty &&
            s.preferredMoveInDate != null) &&
        ((s.selectedSourceOfIncome != null &&
                s.selectedSourceOfIncome == "Employed" &&
                s.selectedOccupation != null &&
                s.selectedOccupation!.isNotEmpty) ||
            (s.selectedSourceOfIncome != null &&
                s.selectedSourceOfIncome != "Employed" &&
                (s.selectedOccupation == null ||
                    s.selectedOccupation!.isEmpty)));
  }

  void startLoading() {
    emit(state.copyWith(isLoading: true));
  }

  void stopLoading() {
    emit(state.copyWith(isLoading: false));
  }

  void setError(String message) {
    emit(state.copyWith(errorMessage: message));
  }

  void selectTourType(TourType tourType) {
    emit(state.copyWith(selectedTourType: tourType));
  }

  Future<void> continueToNextStep1() async {
    if (state.stepOfBooking == 1) emit(state.copyWith(isLoading: true));
    if (state.propertyId != null &&
        state.propertyId!.isNotEmpty &&
        state.tourSlotsResponse == null) {
      await TourAndTaskServices.fetchTourSlots(state.propertyId!).then((value) {
        if (value != null) {
          emit(state.copyWith(tourSlotsResponse: value));
        }
      });
    }
    await Future.delayed(const Duration(seconds: 3));
    if (state.stepOfBooking == 1) emit(state.copyWith(isLoading: false));
    if (state.stepOfBooking >= 4) {
      emit(state.copyWith(stepOfBooking: 1));
      return;
    }
    emit(state.copyWith(stepOfBooking: state.stepOfBooking + 1));
  }

  void updateSelectedDate(DateTime date) {
    emit(
      state.copyWith(selectedDate: date, selectedTimeSlot: NullableValue(null)),
    );
  }

  // True when a previously saved move-in date can be reused as-is (present and
  // not in the past), so the move-in date page can be skipped this time.
  bool get shouldSkipMoveInDatePage {
    final saved = state.preferredMoveInDate;
    if (saved == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return !saved.isBefore(today);
  }

  /// Advances from the calendar step. Returns `true` when the move-in date page
  /// should be skipped (a usable saved date exists) so the caller can proceed
  /// past it directly; in that case the step is NOT advanced here.
  Future<bool> continueToNextStep2(BuildContext context) async {
    if (token == null) {
      bool? result = await NavigationService.navigateTo(
        AppRoutes.loginView,
        arguments: {"isFromScheduleTour": true},
      );
      if (result == false) {
        return false;
      } else {
        showDialog(
          context: context,
          builder:
              (context) => Center(
                child: CircularProgressIndicator(
                  color: AppColors.textWhiteColor,
                ),
              ),
        );
        await context.read<AuthCubit>().getMeData();
        Navigator.of(context).pop();
      }
    }

    // final authState = context.read<AuthCubit>().state;
    // print("email ==> ${authState.userData?.email}");
    // if (authState.userData?.email == null ||
    //     authState.userData?.email?.isEmpty == true) {
    //   bool? result = await NavigationService.navigateTo(
    //     AppRoutes.signUpView,
    //     arguments: {"isFromScheduleTour": true},
    //   );
    //   if (result == false) {
    //     return;
    //   } else {
    //     showDialog(
    //       context: context,
    //       builder:
    //           (context) => Center(
    //             child: CircularProgressIndicator(
    //               color: AppColors.textWhiteColor,
    //             ),
    //           ),
    //     );
    //     await context.read<AuthCubit>().getMeData();
    //     Navigator.of(context).pop();
    //   }
    // }
    // A usable saved move-in date means we don't render the move-in page; signal
    // the caller to proceed past it without advancing to that step.
    if (shouldSkipMoveInDatePage) {
      return true;
    }
    emit(state.copyWith(stepOfBooking: state.stepOfBooking + 1));
    return false;
  }

  void validateAndShowError() {
    final s = state;
    ErrorMessage? creditScoreError;
    ErrorMessage? occupationError;
    ErrorMessage? monthlyIncomeError;
    ErrorMessage? moveInDateError;
    ErrorMessage? sourceOfIncomeError;
    if (s.selectedCreditScore == null) {
      creditScoreError = ErrorMessage(true, "Please select a credit score.");
    } else {
      creditScoreError = null;
    }
    if (s.selectedOccupation == null || s.selectedOccupation!.isEmpty) {
      occupationError = ErrorMessage(true, "Please select an occupation.");
    } else {
      occupationError = null;
    }
    if (s.monthlyIncome == null || s.monthlyIncome!.isEmpty) {
      monthlyIncomeError = ErrorMessage(
        true,
        "Please enter your monthly income.",
      );
    } else {
      monthlyIncomeError = null;
    }
    if (s.preferredMoveInDate == null) {
      moveInDateError = ErrorMessage(true, "Please select a move-in date.");
    } else {
      moveInDateError = null;
    }
    if (s.selectedSourceOfIncome == null) {
      sourceOfIncomeError = ErrorMessage(
        true,
        "Please select a source of income.",
      );
    } else {
      sourceOfIncomeError = null;
    }
    emit(
      state.copyWith(
        creditScoreError: creditScoreError,
        occupationError: occupationError,
        monthlyIncomeError: monthlyIncomeError,
        moveInDateError: moveInDateError,
        sourceOfIncomeError: sourceOfIncomeError,
      ),
    );
  }

  void continueToNextStep3(bool useThreeStep) {
    if (useThreeStep) {
      emit(state.copyWith(stepOfBooking: state.stepOfBooking + 2));
    } else {
      emit(state.copyWith(stepOfBooking: state.stepOfBooking + 1));
    }
  }

  void continueToStep4() {
    emit(state.copyWith(stepOfBooking: 4));
  }

  Future<void> continueToNextStep4(
    BuildContext context,
    bool useThreeStep, {
    String? tourId,
  }) async {
    showDialog(
      context: context,
      builder:
          (buildContext) => Center(
            child: CircularProgressIndicator(color: AppColors.textWhiteColor),
          ),
    );

    UpdatedTourResponse? response;

    if (useThreeStep == false) {
      final request = CreateTourRequest(
        propertyId: state.propertyId!,
        moveInDate: state.preferredMoveInDate?.toUtc(),
        date: state.selectedTimeSlot?.toUtc(),
        typeOfTour:
            state.selectedTourType == TourType.inPerson
                ? "in_person"
                : "virtual",
        agentId: state.agentId,
        creditScore: state.selectedCreditScore ?? "700 - 749",
        occupation: state.selectedOccupation,
        // monthlyIncome: 5000,
        monthlyIncome:
            state.monthlyIncome == null
                ? 5000
                : int.parse(
                  state.monthlyIncome!.replaceAll("\$", "").replaceAll(",", ""),
                ),
        sourceOfIncome: state.selectedSourceOfIncome,
      );
      print("request: ${request.toJson()}");
      response = await TourAndTaskServices.createTour(request);
    } else {
      if (tourId == null || tourId.isEmpty) {
        Navigator.of(context).pop();
        return;
      }
      response = await TourAndTaskServices.rescheduleTour(
        tourId,
        state.selectedTimeSlot!,
      );
    }
    emit(state.copyWith(createTourResponse: response));
    //TODO: add response to your tour screen's tour and task list

    // Flag the properties screen to show the "Schedule More Tours" banner
    // exactly once the next time it is opened.
    await PreferencesManager.setBool(
      PreferencesKeys.showSimilarListingsBanner,
      true,
    );

    Navigator.of(context).pop();

    if (response?.success != true) {
      return;
    }
    emit(state.copyWith(justCheckLoading: true));
  }

  void closeJustCheckLoading() {
    emit(state.copyWith(justCheckLoading: false));
  }

  previousStep() {
    if (state.stepOfBooking <= 1) {
      emit(state.copyWith(stepOfBooking: 1));
      return;
    }
    int target = state.stepOfBooking - 1;
    // The move-in page (step 3) was skipped forward when a usable saved date
    // exists, so going back from step 4 should skip it too.
    if (target == 3 && shouldSkipMoveInDatePage) {
      target = 2;
    }
    emit(state.copyWith(stepOfBooking: target));
  }

  void selectTimeSlot(AvailableTimeSlot? availableTimeSlot) {
    if (availableTimeSlot == null) {
      emit(state.copyWith(selectedTimeSlot: null));
      return;
    }
    emit(
      state.copyWith(
        selectedTimeSlot: NullableValue(availableTimeSlot.slotDatetime),
        agentId: availableTimeSlot.assignedAgentId,
      ),
    );
  }

  void selectCreditScore(String? value) {
    if (value == null || value.isEmpty) {
      emit(state.copyWith(selectedCreditScore: ""));
      return;
    }
    emit(state.copyWith(selectedCreditScore: value));
  }

  void selectOccupation(String? value) {
    if (value == null || value.isEmpty) {
      emit(state.copyWith(selectedOccupation: null));
      return;
    }
    emit(state.copyWith(selectedOccupation: value));
  }

  void updateMonthlyIncome(String? value) {
    if (value == null || value.isEmpty) {
      emit(state.copyWith(monthlyIncome: null));
      return;
    }
    emit(state.copyWith(monthlyIncome: value));
  }

  void selectPreferredMoveInDate(BuildContext context) {
    showCustomDatePicker(
      context: context,
      initialDate: DateTime(DateTime.now().year, DateTime.now().month + 1, 1),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 3330)),
    ) /*showDatePicker(
      context: context,
      initialDate: state.preferredMoveInDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: AppColors.primaryColor,
            colorScheme: ColorScheme.light(primary: AppColors.primaryColor),
            buttonTheme: ButtonThemeData(textTheme: ButtonTextTheme.primary),
          ),
          child: child!,
        );
      },
    )*/ .then((selectedDate) {
      if (selectedDate != null) {
        // Persist locally so it prefills on the next visit until changed.
        PreferencesManager.setString(
          PreferencesKeys.preferredMoveInDate,
          selectedDate.toIso8601String(),
        );
        emit(state.copyWith(preferredMoveInDate: selectedDate));
      }
    });
  }

  void selectSourceOfIncome(String? value) {
    if (value == null || value.isEmpty) {
      emit(state.copyWith(selectedSourceOfIncome: null));
      return;
    }
    emit(
      state.copyWith(selectedSourceOfIncome: value, selectedOccupation: null),
    );
  }

  Future<void> fetchSimilarProperties(String? propertyIds) async {
    final response = await PropertyServices.fetchSimilarProperties(
      propertyId: propertyIds ?? staticPropertyID!,
    );
    if (response != null) {
      emit(state.copyWith(similarPropertiesResponse: response));
    }
  }

  void yourDetailsInit() {
    final state = this.state;
    if (state.tourUserDataResponse?.data?.creditScore != null) {
      if (state.availableCreditScores!.contains(
        state.tourUserDataResponse!.data!.creditScore!,
      )) {
        selectCreditScore("700 - 749");
        // selectCreditScore(state.tourUserDataResponse!.data!.creditScore!);
      }
    }
    if (state.tourUserDataResponse?.data?.sourceOfIncome != null) {
      if (state.availableSourcesOfIncome!.contains(
        state.tourUserDataResponse!.data!.sourceOfIncome!,
      )) {
        // selectSourceOfIncome(state.tourUserDataResponse!.data!.sourceOfIncome!);
        selectSourceOfIncome(null);
      }
    }
    if (state.tourUserDataResponse?.data?.occupation != null) {
      if (state.availableOccupations!.contains(
        state.tourUserDataResponse!.data!.occupation!,
      )) {
        selectOccupation(null);
        // selectOccupation(state.tourUserDataResponse!.data!.occupation!);
      }
    }
    if (state.tourUserDataResponse?.data?.monthlyIncome != null) {
      updateMonthlyIncome(
        "\$${state.tourUserDataResponse!.data!.monthlyIncome!.toString()}",
      );
    }
  }

  void updateSourceOfIncome(String? sourceOfIncome) {
    emit(state.copyWith(selectedSourceOfIncome: sourceOfIncome));
  }

  void updateOccupation(String? occupation) {
    emit(state.copyWith(selectedOccupation: occupation));
  }

  void updateServiceProvided(String? serviceProvided) {
    emit(state.copyWith(selectedServiceProvided: serviceProvided));
  }

  void updateGovernmentProgram(String? governmentProgram) {
    emit(state.copyWith(selectedGovernmentProgram: governmentProgram));
  }

  void updateSchoolName(String? schoolName) {
    if (schoolName == null || schoolName.isEmpty) {
      emit(state.copyWith(selectedSchoolName: null));
      return;
    }
    emit(state.copyWith(selectedSchoolName: schoolName));
  }

  addSourceOfIncomeMap() {
    print("state.sourceOfIncomeList ==> ${state.sourceOfIncomeList}");
    var data = {
      "source_of_income": state.selectedSourceOfIncome,
      // "employer": "Google",
      "occupation": state.selectedOccupation,
      // "position_title": "SDE II",
      "start_date": "2021-01-15",
      "monthly_income": double.parse(
        state.monthlyIncome!.replaceAll("\$", "").replaceAll(",", ""),
      ),
      // "manager_name": "Sundar Pichai",
      // "manager_phone_number": "1234567890",
      // "country_code":"+91",
      // "manager_email": "sundar@google.com",
      "government_program": state.selectedGovernmentProgram,
      "service_provided": state.selectedServiceProvided,
    };
    emit(
      state.copyWith(sourceOfIncomeList: [...state.sourceOfIncomeList, data]),
    );
  }

  void removeSourceOfIncome(int index) {
    final list = List<Map<String, dynamic>>.from(state.sourceOfIncomeList);
    list.removeAt(index);
    emit(state.copyWith(sourceOfIncomeList: list));
  }

  void updateSourceOfIncomeAt(int index, Map<String, dynamic> data) {
    final list = List<Map<String, dynamic>>.from(state.sourceOfIncomeList);
    list[index] = data;
    emit(state.copyWith(sourceOfIncomeList: list));
  }

  void loadSourceOfIncomeForEditing(int index) {
    final entry = state.sourceOfIncomeList[index];
    emit(
      state.copyWith(
        selectedSourceOfIncome: entry['source_of_income'] as String?,
        selectedOccupation: entry['occupation'] as String?,
        selectedServiceProvided: entry['service_provided'] as String?,
        selectedGovernmentProgram: entry['government_program'] as String?,
        monthlyIncome:
            entry['monthly_income'] != null
                ? '\$${entry['monthly_income']}'
                : null,
      ),
    );
  }

  callSourceOfIncomeApi() async {
    final isSuccess = await AccountDetailsService.saveSourceOfIncome(
      state.sourceOfIncomeList,
    );
    if (isSuccess != null) {
      NavigationService.goBack;
      continueToNextStep3(false);
      emit(state.copyWith(sourceOfIncomeList: []));
    }
  }
}
