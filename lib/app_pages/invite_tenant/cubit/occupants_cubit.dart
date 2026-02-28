import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../routes/app_pages.dart';
import '../../../utils/navigation.dart';

enum RelationshipType {
  spouse("Spouse"),
  fiance("Fiancé / Fiancée"),
  partner("Partner (Live-In)"),
  parent("Parent"),
  child("Child"),
  sibling("Sibling"),
  relative("Relative (Cousin, Uncle, Aunt, Etc.)"),
  friend("Friend"),
  roommate("Roommate / Flatmate"),
  colleague("Colleague"),
  employer("Employer"),
  employee("Employee"),
  guardian("Guardian / Caretaker"),
  other("Other");

  final String label;
  const RelationshipType(this.label);
}

class OccupantsInformationState extends Equatable {
  final String? firstName;
  final String? middleName;
  final String? surname;
  final String? email;
  final String? phone;
  final String? countryCode;
  final RelationshipType? relationship;
  final DateTime? dateOfBirth;
  final String? incomeSource;
  final bool isLoading;

  final String? firstNameError;
  final String? surnameError;
  final String? emailError;
  final String? phoneError;
  final String? relationError;
  final String? ageError;
  final String? incomeError;

  const OccupantsInformationState({
    this.firstName,
    this.middleName,
    this.surname,
    this.email,
    this.phone,
    this.countryCode,
    this.relationship,
    this.dateOfBirth,
    this.incomeSource,
    this.isLoading = false,
    this.firstNameError,
    this.surnameError,
    this.emailError,
    this.phoneError,
    this.relationError,
    this.ageError,
    this.incomeError,
  });

  OccupantsInformationState copyWith({
    String? firstName,
    String? middleName,
    String? surname,
    String? email,
    String? phone,
    String? countryCode,
    RelationshipType? relationship,
    DateTime? dateOfBirth,
    String? incomeSource,
    bool? isLoading,
    String? firstNameError,
    String? surnameError,
    String? emailError,
    String? phoneError,
    String? relationError,
    String? ageError,
    String? incomeError,
  }) {
    return OccupantsInformationState(
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      surname: surname ?? this.surname,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      countryCode: countryCode ?? this.countryCode,
      relationship: relationship ?? this.relationship,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      incomeSource: incomeSource ?? this.incomeSource,
      isLoading: isLoading ?? this.isLoading,
      firstNameError: firstNameError,
      surnameError: surnameError,
      emailError: emailError,
      phoneError: phoneError,
      relationError: relationError,
      ageError: ageError,
      incomeError: incomeError,
    );
  }

  bool get isFormValid {
    final bool basicInfoValid =
        firstName?.isNotEmpty == true &&
        surname?.isNotEmpty == true &&
        relationship != null &&
        relationError == null;

    // Date of birth is always required
    if (dateOfBirth == null) {
      return false;
    }

    // If date of birth is selected, add age validation
    final bool ageValid = ageError == null;
    if (!ageValid) {
      return false;
    }

    // If user is under 18, income is not required
    final age = OccupantsInformationState._calculateAgeStatic(dateOfBirth!);
    if (age < 18) {
      return basicInfoValid && ageValid;
    } else {
      // If user is 18 or older, income is required
      return basicInfoValid &&
          ageValid &&
          incomeSource != null &&
          incomeError == null;
    }
  }

  static int _calculateAgeStatic(DateTime birthDate) {
    DateTime today = DateTime.now();
    int age = today.year - birthDate.year;

    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--; // subtract 1 if birthday hasn't happened yet this year
    }

    return age;
  }

  @override
  List<Object?> get props => [
    firstName,
    middleName,
    surname,
    email,
    phone,
    countryCode,
    relationship,
    dateOfBirth,
    incomeSource,
    isLoading,
    firstNameError,
    surnameError,
    emailError,
    phoneError,
    relationError,
    ageError,
    incomeError,
  ];
}

class OccupantsInformationCubit extends Cubit<OccupantsInformationState> {
  OccupantsInformationCubit() : super(const OccupantsInformationState());

  void onFirstNameChanged(String value) {
    emit(
      state.copyWith(
        firstName: value,
        firstNameError: value.isEmpty ? "First name is required" : null,
      ),
    );
  }

  void onMiddleNameChanged(String value) {
    emit(state.copyWith(middleName: value));
  }

  void onSurnameChanged(String value) {
    emit(
      state.copyWith(
        surname: value,
        surnameError: value.isEmpty ? "Surname is required" : null,
      ),
    );
  }

  void onEmailChanged(String value) {
    final isValid = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value);
    emit(
      state.copyWith(
        email: value,
        emailError:
            value.isEmpty
                ? "Email is required"
                : (isValid ? null : "Invalid email"),
      ),
    );
  }

  void onPhoneChanged({required String countryCode, required String phone}) {
    final digitsOnly = phone.replaceAll(RegExp(r'\D'), '');
    final isValid = digitsOnly.length >= 10;

    emit(
      state.copyWith(
        phone: phone,
        countryCode: countryCode,
        phoneError:
            phone.isEmpty
                ? "Phone is required"
                : (isValid ? null : "Invalid phone number"),
      ),
    );
  }

  void onRelationshipChanged(RelationshipType? value) {
    emit(
      state.copyWith(
        relationship: value,
        relationError: value == null ? "Please select relationship" : null,
      ),
    );
  }

  void onDateOfBirthChanged(DateTime? value) {
    // Clear income data if user becomes under 18
    String? incomeSource = state.incomeSource;
    String? incomeError = state.incomeError;

    if (value != null) {
      final age = OccupantsInformationState._calculateAgeStatic(value);
      if (age < 18) {
        incomeSource = null;
        incomeError = null;
      }
    }
    // If value is null, keep existing income data

    emit(
      state.copyWith(
        dateOfBirth: value,
        ageError: null, // No error when date is null
        incomeSource: incomeSource,
        incomeError: incomeError,
      ),
    );
  }

  void onIncomeSourceChanged(String? value) {
    emit(
      state.copyWith(
        incomeSource: value,
        incomeError: value == null ? "Please select income source" : null,
      ),
    );
  }

  void setLoading(bool loading) {
    emit(state.copyWith(isLoading: loading));
  }

  void onNextButton1Pressed(bool showStepIndicator) {
    emit(state.copyWith(isLoading: true));

    Future.delayed(const Duration(seconds: 1), () {
      emit(state.copyWith(isLoading: false));
      if (showStepIndicator) {
        // NavigationService.navigateTo(AppRoutes.inviteTenantView);
        // Navigate or handle step indicator
      }
    });
  }
}
