import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:rypm_app/app_pages/account_details/cubit/account_details_cubit.dart';
import 'package:rypm_app/app_pages/account_details/cubit/account_details_state.dart'
    show AccountDetailsState;
import 'package:rypm_app/app_pages/personal_information/personal_information_view.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/app_loader.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/keyboard_toolbar.dart';
import 'package:rypm_app/common_widget/loading_indicator.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/svg_icon.dart';

import '../cubit/roommate_profile_cubit.dart';
import '../cubit/roommate_profile_state.dart';
import 'confirmation_dialog.dart';
import '../../../api/api_service/account_details.dart';
import '../../../models/account_details/personal_information_step1_model.dart';

// Gender list from personal information
List<String> genderList = ['Male', 'Female', 'Other'];

class RoommateProfilePage extends StatefulWidget {
  const RoommateProfilePage({super.key});

  @override
  State<RoommateProfilePage> createState() => _RoommateProfilePageState();
}

class _RoommateProfilePageState extends State<RoommateProfilePage> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _middleNameController = TextEditingController();
  final TextEditingController _surnameController = TextEditingController();
  final TextEditingController _dateOfBirthController = TextEditingController();

  // Focus nodes for keyboard navigation
  final FocusNode _firstNameFocusNode = FocusNode();
  final FocusNode _middleNameFocusNode = FocusNode();
  final FocusNode _surnameFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  // Flag to track if auto-fill has been done
  bool _hasAutoFilled = false;

  // Flag to track if saving personal information
  bool _isSavingPersonalInfo = false;

  initState() {
    super.initState();
    getData();
    _firstNameFocusNode.addListener(_updateKeyboardVisibility);
    _middleNameFocusNode.addListener(_updateKeyboardVisibility);
    _surnameFocusNode.addListener(_updateKeyboardVisibility);
  }

  void _updateKeyboardVisibility() {
    final hasFocus =
        _firstNameFocusNode.hasFocus ||
        _middleNameFocusNode.hasFocus ||
        _surnameFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  Future<void> getData() async {
    await context.read<AccountDetailsCubit>().fetchAccountInformation();
    // Auto-fill after data is loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _autoFillFromApiData();
    });
  }

  Future<void> _savePersonalInformation() async {
    try {
      setState(() {
        _isSavingPersonalInfo = true;
      });

      final roommateState = context.read<RoommateProfileCubit>().state;

      // Calculate age from date of birth
      int? age;
      if (roommateState.dateOfBirth != null) {
        final now = DateTime.now();
        final birthDate = roommateState.dateOfBirth!;
        age = now.year - birthDate.year;
        if (now.month < birthDate.month ||
            (now.month == birthDate.month && now.day < birthDate.day)) {
          age--;
        }
      }

      // Create the data object
      final data = PersonalInformationData(
        firstName: roommateState.firstName,
        middleName: roommateState.middleName,
        surName: roommateState.surname,
        age: age,
      );

      // Create the main model
      final model = PersonalInformationStep1Model(
        type: "PERSONAL_INFORMATION",
        data: data,
      );

      // Call the API service
      final response = await AccountDetailsService.getAccountDetails(model);
      if (response != null && response.success == true) {
        // context.read<AccountDetailsCubit>().fetchAccountInformation();
      } else {
        print(
          'Failed to save roommate personal information: ${response?.message}',
        );
      }
    } catch (e) {
      print('Error saving roommate personal information: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving personal information: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSavingPersonalInfo = false;
        });
      }
    }
  }

  void _autoFillFromApiData() {
    final accountState = context.read<AccountDetailsCubit>().state;
    if (accountState.accountData?.personalInformation != null &&
        !_hasAutoFilled) {
      final personalInfo = accountState.accountData!.personalInformation!;

      // Auto-fill first name
      if (personalInfo.firstName != null &&
          personalInfo.firstName!.isNotEmpty) {
        _firstNameController.text = personalInfo.firstName!;
        context.read<RoommateProfileCubit>().updateFirstName(
          personalInfo.firstName!,
        );
      }

      // Auto-fill middle name
      if (personalInfo.middleName != null &&
          personalInfo.middleName!.isNotEmpty) {
        _middleNameController.text = personalInfo.middleName!;
        context.read<RoommateProfileCubit>().updateMiddleName(
          personalInfo.middleName!,
        );
      }

      // Auto-fill surname
      if (personalInfo.surName != null && personalInfo.surName!.isNotEmpty) {
        _surnameController.text = personalInfo.surName!;
        context.read<RoommateProfileCubit>().updateSurname(
          personalInfo.surName!,
        );
      }

      // Auto-fill gender
      if (personalInfo.gender != null && personalInfo.gender!.isNotEmpty) {
        context.read<RoommateProfileCubit>().updateGender(personalInfo.gender!);
      }

      // Mark as auto-filled to prevent multiple fills
      _hasAutoFilled = true;

      // Force UI update
      setState(() {});
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _middleNameController.dispose();
    _surnameController.dispose();
    _dateOfBirthController.dispose();

    // Dispose focus nodes
    _firstNameFocusNode.removeListener(_updateKeyboardVisibility);
    _middleNameFocusNode.removeListener(_updateKeyboardVisibility);
    _surnameFocusNode.removeListener(_updateKeyboardVisibility);
    _firstNameFocusNode.dispose();
    _middleNameFocusNode.dispose();
    _surnameFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Roommate profile"),

      // 👇 Button को bottomNavigationBar में डालें
      bottomNavigationBar: BlocConsumer<
        RoommateProfileCubit,
        RoommateProfileState
      >(
        listener: (context, state) {},
        builder: (context, state) {
          final cubit = context.read<RoommateProfileCubit>();
          final isValid = cubit.isFormValid;

          if (_isKeyboardVisible) {
            return KeyboardToolbar(
              focusNodes: [
                _firstNameFocusNode,
                _middleNameFocusNode,
                _surnameFocusNode,
              ],
            );
          }

          return Padding(
            padding: EdgeInsets.all(16.w),
            child: AppCommonButton(
              width: double.infinity,
              text: '', // Empty text since we're using child
              onPressed:
                  isValid && !_isSavingPersonalInfo
                      ? () async {
                        await _savePersonalInformation();
                        if (mounted && !_isSavingPersonalInfo) {
                          cubit.showConfirmationDialog();
                        }
                      }
                      : () {}, // Disable button when form is not valid or saving
              borderColor:
                  isValid
                      ? AppColors.primaryColor
                      : AppColors.lightGrayBorderColor,
              backgroundColor:
                  isValid
                      ? AppColors.primaryColor
                      : AppColors.lightGrayBorderColor,
              child:
                  _isSavingPersonalInfo
                      ? LoadingIndicator()
                      : Text(
                        'Save & Next',
                        style: AppTextStyleSU.semiBold18(
                          AppColors.textWhiteColor,
                        ),
                      ),
            ),
          );
        },
      ),

      // 👇 Confirmation dialog overlay
      body: BlocBuilder<AccountDetailsCubit, AccountDetailsState>(
        builder: (context, accountState) {
          print('Current state - isLoading: ${accountState.isLoading}');
          print(
            'Current state - personalInfoProgress: ${accountState.personalInfoProgress}',
          );
          print('Current state - accountData: ${accountState.accountData}');
          print(
            'Current state - personalInformation: ${accountState.accountData?.personalInformation}',
          );
          print('Has auto-filled: $_hasAutoFilled');

          if (accountState.isLoading) {
            return Center(child: AppLoader());
          }

          return BlocConsumer<RoommateProfileCubit, RoommateProfileState>(
            listener: (context, roommateState) {
              // Update date controller when state changes
              if (roommateState.dateOfBirth != null) {
                final date = roommateState.dateOfBirth!;
                _dateOfBirthController.text =
                    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
              }

              if (roommateState.showConfirmationDialog) {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (BuildContext dialogContext) {
                    return ConfirmationDialog(
                      firstName: roommateState.firstName,
                      middleName: roommateState.middleName,
                      surname: roommateState.surname,
                      gender: roommateState.gender ?? '',
                      age: context.read<RoommateProfileCubit>().age,
                      onEdit: () {
                        Navigator.of(dialogContext).pop();
                        context.read<RoommateProfileCubit>().editDetails();
                      },
                      onConfirm: () {
                        Navigator.of(dialogContext).pop();
                        context.read<RoommateProfileCubit>().confirmDetails();
                        // Navigate to source of income page
                        NavigationService.navigateTo(
                          AppRoutes.creditReportWidget,
                          arguments: {"isRoommate": true},
                        );
                        // Navigator.of(
                        //   context,
                        // ).pushNamed(AppRoutes.roommateSourceOfIncomeView);
                      },
                      onClose: () {
                        Navigator.of(dialogContext).pop();
                        context
                            .read<RoommateProfileCubit>()
                            .hideConfirmationDialog();
                      },
                    );
                  },
                );
              }
            },
            builder: (context, roommateState) {
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    24.verticalSpace,

                    // Legal name section
                    _buildSectionTitle("Legal name"),
                    12.verticalSpace,

                    MyAccountTextField(
                      controller: _firstNameController,
                      labelText: "First name (as per ID)",
                      labelTextSize: 14.sp,
                      focusNode: _firstNameFocusNode,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      onSubmitted: (value) {
                        if (value.isNotEmpty) {
                          _middleNameFocusNode.requestFocus();
                        }
                      },
                      onChanged: (value) {
                        context.read<RoommateProfileCubit>().updateFirstName(
                          value,
                        );
                      },
                    ),

                    16.verticalSpace,

                    MyAccountTextField(
                      controller: _middleNameController,
                      labelText: "Middle name on ID",
                      labelTextSize: 14.sp,
                      focusNode: _middleNameFocusNode,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,

                      onSubmitted: (value) {
                        if (value.isNotEmpty) {
                          _surnameFocusNode.requestFocus();
                        }
                      },
                      onChanged: (value) {
                        context.read<RoommateProfileCubit>().updateMiddleName(
                          value,
                        );
                      },
                    ),

                    16.verticalSpace,

                    MyAccountTextField(
                      controller: _surnameController,
                      labelText: "Surname (as per ID)",
                      labelTextSize: 14.sp,
                      focusNode: _surnameFocusNode,
                      textInputAction: TextInputAction.done,
                      textCapitalization: TextCapitalization.words,
                      // Slightly darker blue
                      onSubmitted: (value) {
                        // Move focus away from the last field
                        _surnameFocusNode.unfocus();
                      },
                      onChanged: (value) {
                        context.read<RoommateProfileCubit>().updateSurname(
                          value,
                        );
                      },
                    ),

                    4.verticalSpace,

                    Text(
                      "Make sure this matches the name on your government - issued ID",
                      style: AppTextStyleSU.regular12(
                        AppColors.lightText,
                      ).copyWith(fontStyle: FontStyle.italic),
                    ),

                    24.verticalSpace,

                    // Gender section
                    _buildSectionTitle("Gender"),
                    12.verticalSpace,

                    _buildGenderDropdown(roommateState),

                    24.verticalSpace,

                    // Age section
                    _buildSectionTitle("Age"),
                    12.verticalSpace,

                    _buildDateOfBirthField(roommateState),

                    100.verticalSpace, // Just for spacing
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: AppTextStyleSU.semiBold18(AppColors.primaryText));
  }

  String _getDetailedAge(DateTime birthDate) {
    final now = DateTime.now();
    int years = now.year - birthDate.year;
    int months = now.month - birthDate.month;
    int days = now.day - birthDate.day;

    if (days < 0) {
      months--;
      days += DateTime(now.year, now.month, 0).day;
    }
    if (months < 0) {
      years--;
      months += 12;
    }

    String ageText = '$years yrs.';

    return ageText;
  }

  Widget _buildGenderDropdown(RoommateProfileState state) {
    final hasValue = state.gender != null && state.gender!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Select your gender",
          style: AppTextStyleSU.regular14(AppColors.lightText),
        ),
        8.verticalSpace,
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color:
                  hasValue
                      ? AppColors.lightText
                      : AppColors.backButtonBorderColor,
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: DropdownButtonFormField2<String>(
            isExpanded: true,
            style: AppTextStyleSU.regular16(AppColors.primaryText),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
            ),
            hint: Text(
              'Select',
              style: AppTextStyleSU.regular16(AppColors.lightText),
            ),
            value: state.gender,
            items:
                genderList.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(
                      value,
                      style: AppTextStyleSU.regular14(AppColors.primaryText),
                    ),
                  );
                }).toList(),
            validator: (value) {
              if (value == null) {
                return 'Please select gender.';
              }
              return null;
            },
            onChanged: (String? newValue) {
              context.read<RoommateProfileCubit>().updateGender(newValue);
            },
            buttonStyleData: const ButtonStyleData(
              padding: EdgeInsets.only(right: 8),
            ),
            iconStyleData: const IconStyleData(
              icon: Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.primaryColor,
              ),
              iconSize: 24,
            ),
            dropdownStyleData: DropdownStyleData(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: Colors.white,
              ),
              elevation: 4,
              offset: const Offset(0, 0),
            ),
            menuItemStyleData: const MenuItemStyleData(
              padding: EdgeInsets.symmetric(horizontal: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateOfBirthField(RoommateProfileState state) {
    final hasValue = state.dateOfBirth != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Enter your DOB",
          style: AppTextStyleSU.regular14(AppColors.lightText),
        ),
        8.verticalSpace,
        GestureDetector(
          onTap: () async {
            final DateTime now = DateTime.now();
            final DateTime eighteenYearsAgo = DateTime(
              now.year - 18,
              now.month,
              now.day,
            );
            final DateTime initialDate = state.dateOfBirth ?? eighteenYearsAgo;
            final cubit = context.read<RoommateProfileCubit>();
            final DateTime? picked = await showDatePicker(
              context: context,
              initialDate: initialDate,
              firstDate: DateTime(1924), // 100 years ago
              lastDate: DateTime.now(), // Today
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: ColorScheme.light(
                      primary: AppColors.primaryColor,
                      onPrimary: AppColors.textWhiteColor,
                      onSurface: AppColors.primaryText,
                    ),
                    textButtonTheme: TextButtonThemeData(
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryColor,
                      ),
                    ),
                  ),
                  child: child!,
                );
              },
            );
            if (picked != null) {
              if (mounted) {
                // Check if age is at least 18 years
                final now = DateTime.now();
                int age = now.year - picked.year;
                if (now.month < picked.month ||
                    (now.month == picked.month && now.day < picked.day)) {
                  age--;
                }

                if (age < 18) {
                  _dateOfBirthController.clear();
                  // Show snackbar for age less than 18
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Age must be at least 18 years old',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                  return; // Don't update the date
                }

                cubit.updateDateOfBirth(picked);
                setState(() {
                  _dateOfBirthController.text =
                      '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                });
              }
            }
          },
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color:
                    hasValue
                        ? AppColors.lightText
                        : AppColors.backButtonBorderColor,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              child: Row(
                children: [
                  SvgIcon(
                    assetPath: ImagePath.calenderIcon,
                    width: 15.w,
                    height: 16.h,
                  ),
                  12.horizontalSpace,
                  Expanded(
                    child: Text(
                      state.dateOfBirth != null
                          ? '${state.dateOfBirth!.day.toString().padLeft(2, '0')}/${state.dateOfBirth!.month.toString().padLeft(2, '0')}/${state.dateOfBirth!.year}'
                          : 'Choose date',
                      style: AppTextStyleSU.regular14(
                        state.dateOfBirth != null
                            ? AppColors.primaryText
                            : AppColors.lightText,
                      ),
                    ),
                  ),
                  if (hasValue)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.fieldBorderColor,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        _getDetailedAge(state.dateOfBirth!),
                        style: AppTextStyleSU.regular14(AppColors.lightText),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
