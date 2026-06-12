import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/common_widget/loading_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/api/api_service/property_services.dart';
import 'package:revun/models/occupants_model.dart';
import 'package:revun/models/occupants_list_model.dart';

import '../cubit/roommate_profile_cubit.dart';
import '../cubit/roommate_profile_state.dart';

class OccupantsInformationPage extends StatefulWidget {
  final Map<String, dynamic>? arguments;

  const OccupantsInformationPage({super.key, this.arguments});

  @override
  State<OccupantsInformationPage> createState() =>
      _OccupantsInformationPageState();
}

class _OccupantsInformationPageState extends State<OccupantsInformationPage> {
  // Passed data
  OccupantData? _occupantData;
  bool _isEditMode = false;
  int? _occupantIndex;
  bool _isNewOccupant = false;

  // Text controllers
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _middleNameController = TextEditingController();
  final TextEditingController _surnameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  // Focus nodes
  final FocusNode _firstNameFocusNode = FocusNode();
  final FocusNode _middleNameFocusNode = FocusNode();
  final FocusNode _surnameFocusNode = FocusNode();
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _phoneFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  // Error states
  String? _emailError;
  String? _phoneError;

  // Local state for this page only
  String? _localRentContribution;
  String? _localRelationship;

  // Loading state
  bool _isSavingOccupants = false;

  // Phone country code
  String _countryCode = "+1"; // Default to +1

  // Phone mask formatter
  final phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(###) ###-####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  // Dropdown options
  final List<String> rentContributionOptions = [
    "Yes – This occupant will share the rent.",
    "No – This occupant is not contributing.",
  ];

  final List<String> relationshipOptions = [
    "Spouse",
    "Fiancé / Fiancée",
    "Partner (Live-in)",
    "Parent",
    "Child",
    "Sibling",
    "Relative (Cousin, Uncle, Aunt, Etc.)",
    "Friend",
    "Roommate / Flatmate",
    "Colleague",
    "Employer",
    "Employee",
    "Guardian / Caretaker",
    "Other",
  ];

  @override
  void initState() {
    super.initState();

    // Handle passed arguments
    if (widget.arguments != null) {
      _occupantData = widget.arguments!['occupantData'];
      _isEditMode = widget.arguments!['isEditMode'] ?? false;
      _occupantIndex = widget.arguments!['occupantIndex'];
      _isNewOccupant = widget.arguments!['isNewOccupant'] ?? false;

      // Debug prints
      print('Arguments received: ${widget.arguments}');
      print('Occupant data type: ${_occupantData.runtimeType}');
      print('Is edit mode: $_isEditMode');
      print('Is new occupant: $_isNewOccupant');
    }

    // Clear all local fields for new occupant
    _firstNameController.clear();
    _middleNameController.clear();
    _surnameController.clear();
    _emailController.clear();
    _phoneController.clear();

    // Clear local state
    _localRentContribution = null;
    _localRelationship = null;

    // Clear error states
    _emailError = null;
    _phoneError = null;

    // Initialize country code based on initial country
    _countryCode =
        "+1"; // This will be updated when user selects a different country

    // Pre-fill fields if we have occupant data
    if (_occupantData != null) {
      // Handle API occupant data (OccupantData object)
      if (_occupantData is OccupantData) {
        final apiOccupant = _occupantData as OccupantData;
        _firstNameController.text = apiOccupant.firstName;
        _middleNameController.text = apiOccupant.middleName;
        _surnameController.text = apiOccupant.surName;
        _emailController.text = apiOccupant.email;
        _phoneController.text = apiOccupant.phoneNumber;
        _countryCode = apiOccupant.countryCode;
        _localRentContribution =
            apiOccupant.rentContribution == "YES"
                ? "Yes – This occupant will share the rent."
                : "No – This occupant is not contributing.";
        _localRelationship = apiOccupant.relationship;
      }
      // Handle local occupant data (Map object)
      else if (_occupantData is Map<String, dynamic>) {
        final localOccupant = _occupantData as Map<String, dynamic>;
        // Only pre-fill if it's a completed occupant (not "Add details")
        if (localOccupant["isCompleted"] == true) {
          _firstNameController.text = localOccupant["firstName"] ?? "";
          _middleNameController.text = localOccupant["middleName"] ?? "";
          _surnameController.text = localOccupant["surname"] ?? "";
          _emailController.text = localOccupant["email"] ?? "";
          _phoneController.text = localOccupant["phoneNumber"] ?? "";
          _countryCode = localOccupant["countryCode"] ?? "+1";
          _localRentContribution =
              localOccupant["rentContribution"] == "YES"
                  ? "Yes – This occupant will share the rent."
                  : "No – This occupant is not contributing.";
          _localRelationship = localOccupant["relationship"] ?? "";
        }
      }
    }

    // Force UI update after pre-fill
    setState(() {});

    // Add focus listeners to clear errors when user starts typing
    _emailFocusNode.addListener(() {
      if (_emailFocusNode.hasFocus && _emailError != null) {
        _emailError = null;
        setState(() {});
      }
    });

    _firstNameFocusNode.addListener(_updateKeyboardVisibility);
    _middleNameFocusNode.addListener(_updateKeyboardVisibility);
    _surnameFocusNode.addListener(_updateKeyboardVisibility);
    _emailFocusNode.addListener(_updateKeyboardVisibility);
    _phoneFocusNode.addListener(_updateKeyboardVisibility);

    _phoneController.addListener(() {
      if (_phoneError != null) {
        _phoneError = null;
        setState(() {});
      }
    });
  }

  void _updateKeyboardVisibility() {
    final hasFocus =
        _firstNameFocusNode.hasFocus ||
        _middleNameFocusNode.hasFocus ||
        _surnameFocusNode.hasFocus ||
        _emailFocusNode.hasFocus ||
        _phoneFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _middleNameController.dispose();
    _surnameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _firstNameFocusNode.removeListener(_updateKeyboardVisibility);
    _middleNameFocusNode.removeListener(_updateKeyboardVisibility);
    _surnameFocusNode.removeListener(_updateKeyboardVisibility);
    _emailFocusNode.removeListener(_updateKeyboardVisibility);
    _phoneFocusNode.removeListener(_updateKeyboardVisibility);
    _firstNameFocusNode.dispose();
    _middleNameFocusNode.dispose();
    _surnameFocusNode.dispose();
    _emailFocusNode.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  void _validateEmail(String email) {
    if (email.isEmpty) {
      _emailError = null;
    } else if (!isValidEmail(email)) {
      _emailError = '';
    } else {
      _emailError = null;
    }
    setState(() {});
  }

  void _validatePhone(String phone) {
    if (phone.isEmpty) {
      _phoneError = null;
    } else if (!isValidPhoneNumber(phone)) {
      _phoneError = '';
    } else {
      _phoneError = null;
    }
    setState(() {});
  }

  Future<void> _saveOccupantsInformation() async {
    try {
      setState(() {
        _isSavingOccupants = true;
      });

      // Create the occupants model with the required data
      print('Sending country code: $_countryCode'); // Debug print
      final occupantsModel = OccupantsModel(
        // Form values
        firstName: _firstNameController.text,
        middleName: _middleNameController.text,
        surName: _surnameController.text,
        email:
            _emailController.text.trim().isNotEmpty
                ? _emailController.text.trim()
                : "",
        phoneNumber:
            _phoneController.text.trim().isNotEmpty
                ? _phoneController.text.replaceAll(RegExp(r'\D'), '')
                : "",
        // email: _emailController.text,
        // phoneNumber: _phoneController.text.replaceAll(
        //   RegExp(r'\D'),
        //   '',
        // ), // Remove formatting
        countryCode: _countryCode, // Dynamic country code from phone field

        rentContribution:
            _localRentContribution == "Yes – This occupant will share the rent."
                ? "YES"
                : "NO",
        relationship: _localRelationship ?? "", // From form dropdown
        // Default values for fields not collected in this form
      );

      // Call the API service
      final response = await PropertyServices.saveOccupantsInformation(
        occupantsModel,
      );

      if (response != null && response['success'] == true) {
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context).occupantsInfoSaveSuccess,
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        print('Failed to save occupants information: ${response?['message']}');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context).occupantsInfoSaveFailed,
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('Error saving occupants information: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving occupants information: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSavingOccupants = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40,
        titleText: "Occupants Information",
      ),

      body: BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                24.verticalSpace,

                // Rent Contribution Section
                _buildSectionTitle('Rent Contribution'),
                12.verticalSpace,

                _buildSectionHint(
                  'Will this occupant be contributing to the rent?',
                ),
                4.verticalSpace,
                _buildDropdownField(
                  value: _localRentContribution,
                  items: rentContributionOptions,
                  onChanged: (String? newValue) {
                    setState(() {
                      _localRentContribution = newValue;
                    });
                  },
                ),
                SizedBox(height: 24.h),

                // Relationship Section
                _buildSectionTitle('Relationship'),
                12.verticalSpace,
                _buildSectionHint(
                  'Mention your relationship with the occupant',
                ),
                4.verticalSpace,
                _buildDropdownField(
                  value: _localRelationship,
                  items: relationshipOptions,
                  onChanged: (String? newValue) {
                    setState(() {
                      _localRelationship = newValue;
                    });
                  },
                ),
                24.verticalSpace,

                // Legal Name Section
                _buildSectionTitle('Legal '),
                12.verticalSpace,
                Row(
                  children: [
                    Expanded(
                      child: MyAccountTextField(
                        controller: _firstNameController,
                        focusNode: _firstNameFocusNode,
                        labelText: 'First name (as per ID)',
                        labelTextSize: 14.sp,
                        textInputAction: TextInputAction.next,
                        onSubmitted: (value) {
                          _middleNameFocusNode.requestFocus();
                        },
                        onChanged: (value) {
                          context.read<RoommateProfileCubit>().updateFirstName(
                            value,
                          );
                          setState(() {}); // Rebuild button validation
                        },
                      ),
                    ),
                    24.horizontalSpace,
                    Expanded(
                      child: MyAccountTextField(
                        controller: _middleNameController,
                        focusNode: _middleNameFocusNode,
                        labelText: 'Middle name on ID',
                        labelTextSize: 14.sp,
                        textInputAction: TextInputAction.next,
                        onSubmitted: (value) {
                          _surnameFocusNode.requestFocus();
                        },
                        onChanged: (value) {
                          context.read<RoommateProfileCubit>().updateMiddleName(
                            value,
                          );
                          setState(() {});
                        },
                      ),
                    ),
                  ],
                ),
                12.verticalSpace,

                MyAccountTextField(
                  controller: _surnameController,
                  focusNode: _surnameFocusNode,
                  labelText: 'Surname (as per ID)',
                  labelTextSize: 14.sp,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (value) {
                    _emailFocusNode.requestFocus();
                  },
                  onChanged: (value) {
                    context.read<RoommateProfileCubit>().updateSurname(value);
                    setState(() {}); // Rebuild button validation
                  },
                ),
                4.verticalSpace,
                Text(
                  'It must match the name on the government - issued ID',
                  style: AppTextStyleSU.regular14(
                    AppColors.lightText,
                  ).copyWith(fontStyle: FontStyle.italic),
                ),
                24.verticalSpace,

                // Email Section
                _buildSectionTitle('Email'),
                12.verticalSpace,
                MyAccountTextField(
                  controller: _emailController,
                  focusNode: _emailFocusNode,
                  keyboardType: TextInputType.emailAddress,
                  hasError: _emailError != null,
                  labelWidget: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "Valid email ID ",
                          style: AppTextStyleSU.regular14(AppColors.lightText),
                        ),
                        TextSpan(
                          text: "(e.g.example@email.com)",
                          style: AppTextStyleSU.regular14(
                            AppColors.lightText,
                          ).copyWith(fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                  ),
                  onChanged: (value) {
                    context.read<RoommateProfileCubit>().updateEmail(value);
                    _validateEmail(value);
                    setState(() {}); // Rebuild button validation
                  },
                ),
                if (_emailError != null) ...[
                  SizedBox(height: 4.h),
                  Text(
                    _emailError!,
                    style: AppTextStyleSU.regular12(AppColors.errorColor),
                  ),
                ],
                24.verticalSpace,

                // Mobile Number Section
                _buildSectionTitle('Mobile number'),
                12.verticalSpace,

                RichText(
                  text: TextSpan(
                    style: AppTextStyleSU.regular12(AppColors.lightText),
                    children: [
                      TextSpan(
                        text: 'Registered mobile number ',
                        style: AppTextStyleSU.regular14(AppColors.lightText),
                      ),
                      TextSpan(
                        text: '(e.g.+1 (416) 123-4567)',
                        style: AppTextStyleSU.regular14(
                          AppColors.lightText,
                        ).copyWith(fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                ),
                4.verticalSpace,
                IntlPhoneField(
                  controller: _phoneController,
                  focusNode: _phoneFocusNode,
                  inputFormatters: [phoneMaskFormatter],
                  disableLengthCheck: true,
                  showDropdownIcon: false,
                  flagsButtonPadding: EdgeInsets.only(left: 8.w),
                  dropdownTextStyle: AppTextStyleSU.regular14(
                    AppColors.primaryText,
                  ),
                  dropdownDecoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),

                  initialCountryCode: 'CA',
                  onChanged: (phone) {
                    final rawNumber = phoneMaskFormatter.getUnmaskedText();
                    _countryCode =
                        phone.countryCode; // Capture the country code
                    print(
                      'Country code selected: ${phone.countryCode}',
                    ); // Debug print
                    context.read<RoommateProfileCubit>().updatePhoneNumber(
                      rawNumber,
                    );
                    _validatePhone(rawNumber);
                    setState(() {}); // Rebuild button validation
                  },

                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 16.h,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(
                        color:
                            _phoneError != null
                                ? AppColors.errorColor
                                : _phoneController.text.isNotEmpty
                                ? AppColors.lightText
                                : AppColors.backButtonBorderColor,
                        width: 1.5,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(
                        color:
                            _phoneError != null
                                ? AppColors.errorColor
                                : _phoneController.text.isNotEmpty
                                ? AppColors.lightText
                                : AppColors.backButtonBorderColor,
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(
                        color:
                            _phoneError != null
                                ? AppColors.errorColor
                                : _phoneController.text.isNotEmpty
                                ? AppColors.lightText
                                : AppColors.backButtonBorderColor,
                        width: 1.5,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(
                        color: AppColors.errorColor,
                        width: 1.5,
                      ),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(
                        color: AppColors.errorColor,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                if (_phoneError != null) ...[
                  SizedBox(height: 4.h),
                  Text(
                    _phoneError!,
                    style: AppTextStyleSU.regular12(AppColors.errorColor),
                  ),
                ],
                SizedBox(height: 40.h),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: _isKeyboardVisible
          ? KeyboardToolbar(
              focusNodes: [
                _firstNameFocusNode,
                _middleNameFocusNode,
                _surnameFocusNode,
                _emailFocusNode,
                _phoneFocusNode,
              ],
            )
          : Builder(
        builder: (context) {
          final isFormValid = _isFormValid(
            context.read<RoommateProfileCubit>().state,
          );

          return Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppCommonButton(
                  width: double.infinity,
                  height: 50.h,
                  text: '', // Empty text since we're using child
                  onPressed:
                      isFormValid && !_isSavingOccupants
                          ? () async {
                            if (_isEditMode) {
                              Navigator.pop(context);
                            } else {
                              await _saveOccupantsInformation();
                              if (mounted && !_isSavingOccupants) {
                                // Navigate back to previous page
                                Navigator.pop(context);
                              }
                            }
                          }
                          : () {},
                  borderColor:
                      isFormValid && !_isSavingOccupants
                          ? AppColors.primaryColor
                          : AppColors.lightGrayBorderColor,
                  backgroundColor:
                      isFormValid && !_isSavingOccupants
                          ? AppColors.primaryColor
                          : AppColors.lightGrayBorderColor,
                  child:
                      _isSavingOccupants
                          ? LoadingIndicator()
                          : Text(
                            _isEditMode ? 'Update & Next' : 'Save & Next',
                            style: AppTextStyleSU.semiBold18(
                              AppColors.textWhiteColor,
                            ),
                          ),
                ),
                SizedBox(height: 16.h),
                // Progress indicator
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: PercentageStepIndicator(
                    currentStep: 1,
                    totalSteps: 5,
                    percentageCompleted: 50,
                  ),
                ),
                // SizedBox(height: 16.h),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: AppTextStyleSU.semiBold18(AppColors.primaryText));
  }

  Widget _buildSectionHint(String hint) {
    return Text(
      hint,
      style: AppTextStyleSU.regular14(AppColors.lightText, textHeight: 20 / 14),
    );
  }

  Widget _buildDropdownField({
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField2<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(
            color:
                value != null
                    ? AppColors.lightText
                    : AppColors.backButtonBorderColor,
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(
            color:
                value != null
                    ? AppColors.lightText
                    : AppColors.backButtonBorderColor,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(
            color:
                value != null
                    ? AppColors.lightText
                    : AppColors.backButtonBorderColor,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(
            color:
                value != null
                    ? AppColors.lightText
                    : AppColors.backButtonBorderColor,
            width: 1.5,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(
            color:
                value != null
                    ? AppColors.lightText
                    : AppColors.backButtonBorderColor,
            width: 1.5,
          ),
        ),
      ),
      hint: Text(
        'Select',
        style: AppTextStyleSU.regular16(AppColors.lightText),
      ),
      selectedItemBuilder: (context) {
        return items.map((String item) {
          return _buildDropdownItem(item);
        }).toList();
      },
      items:
          items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: _buildDropdownItem(item),
            );
          }).toList(),
      onChanged: onChanged,
      buttonStyleData: const ButtonStyleData(
        padding: EdgeInsets.only(right: 8),
      ),
      iconStyleData: const IconStyleData(
        icon: Icon(Icons.keyboard_arrow_down, color: AppColors.primaryColor),
        iconSize: 24,
      ),
      dropdownStyleData: DropdownStyleData(
        maxHeight: 300.h,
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
    );
  }

  Widget _buildDropdownItem(String item) {
    if (item.contains("This occupant is not contributing")) {
      return RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: "No – ",
              style: AppTextStyleSU.regular16(AppColors.primaryText),
            ),
            TextSpan(
              text: "This occupant is not contributing.",
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(fontStyle: FontStyle.italic),
            ),
          ],
        ),
      );
    } else if (item.contains("This occupant will share the rent.")) {
      return RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: "Yes – ",
              style: AppTextStyleSU.regular16(AppColors.primaryText),
            ),
            TextSpan(
              text: "This occupant will share the rent.",
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
              ).copyWith(fontStyle: FontStyle.italic),
            ),
          ],
        ),
      );
    } else {
      return Text(item, style: AppTextStyleSU.regular16(AppColors.primaryText));
    }
  }

  bool _isFormValid(RoommateProfileState state) {
    // Basic required fields
    if (_localRentContribution == null ||
        _localRelationship == null ||
        _firstNameController.text.isEmpty ||
        _surnameController.text.isEmpty) {
      return false;
    }

    // Check for validation errors
    if (_emailError != null || _phoneError != null) {
      return false;
    }

    // If occupant is not contributing, email and phone are optional
    if (_localRentContribution == "No – This occupant is not contributing.") {
      return true;
    }

    // If occupant is contributing, email and phone are required
    if (_localRentContribution == "Yes – This occupant will share the rent.") {
      return _emailController.text.isNotEmpty &&
          isValidEmail(_emailController.text) &&
          _phoneController.text.isNotEmpty &&
          isValidPhoneNumber(_phoneController.text);
    }

    return false;
  }
}
