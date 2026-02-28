import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:rypm_app/app_pages/personal_information/personal_information_view.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../common_widget/app_common_button_container.dart';
import '../../../../common_widget/loading_indicator.dart';
import '../../../../theme/app_colors.dart';
import '../../../../utils/app_textstyle_su.dart';

enum GenderType {
  male("Male"),
  female("Female"),
  other("Other"),
  preferNotToSay("Prefer not to say");

  final String label;
  const GenderType(this.label);
}

enum MaritalStatusType {
  single("Single"),
  married("Married"),
  divorced("Divorced"),
  widowed("Widowed"),
  separated("Separated"),
  inARelationship("In a relationship");

  final String label;
  const MaritalStatusType(this.label);
}

class PersonalInformationTenantsState extends Equatable {
  final String? email;
  final String? phone;
  final String? countryCode;
  final GenderType? gender;
  final MaritalStatusType? maritalStatus;
  final bool isLoading;

  final String? emailError;
  final String? phoneError;
  final String? genderError;
  final String? maritalStatusError;

  const PersonalInformationTenantsState({
    this.email,
    this.phone,
    this.countryCode,
    this.gender,
    this.maritalStatus,
    this.isLoading = false,
    this.emailError,
    this.phoneError,
    this.genderError,
    this.maritalStatusError,
  });

  PersonalInformationTenantsState copyWith({
    String? email,
    String? phone,
    String? countryCode,
    GenderType? gender,
    MaritalStatusType? maritalStatus,
    bool? isLoading,
    String? emailError,
    String? phoneError,
    String? genderError,
    String? maritalStatusError,
  }) {
    return PersonalInformationTenantsState(
      email: email ?? this.email,
      phone: phone ?? this.phone,
      countryCode: countryCode ?? this.countryCode,
      gender: gender ?? this.gender,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      isLoading: isLoading ?? this.isLoading,
      emailError: emailError,
      phoneError: phoneError,
      genderError: genderError,
      maritalStatusError: maritalStatusError,
    );
  }

  bool get isFormValid {
    return gender != null &&
        maritalStatus != null &&
        emailError == null &&
        phoneError == null &&
        genderError == null &&
        maritalStatusError == null;
  }

  @override
  List<Object?> get props => [
    email,
    phone,
    countryCode,
    gender,
    maritalStatus,
    isLoading,
    emailError,
    phoneError,
    genderError,
    maritalStatusError,
  ];
}

class PersonalInformationTenantsCubit
    extends Cubit<PersonalInformationTenantsState> {
  PersonalInformationTenantsCubit()
    : super(const PersonalInformationTenantsState());

  void onEmailChanged(String value) {
    final isValid = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value);
    emit(
      state.copyWith(
        email: value,
        emailError: value.isNotEmpty && !isValid ? "Invalid email" : null,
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
            phone.isNotEmpty && !isValid ? "Invalid phone number" : null,
      ),
    );
  }

  void onGenderChanged(GenderType? value) {
    emit(
      state.copyWith(
        gender: value,
        genderError: value == null ? "Please select gender" : null,
      ),
    );
  }

  void onMaritalStatusChanged(MaritalStatusType? value) {
    emit(
      state.copyWith(
        maritalStatus: value,
        maritalStatusError:
            value == null ? "Please select marital status" : null,
      ),
    );
  }

  void setLoading(bool loading) {
    emit(state.copyWith(isLoading: loading));
  }
}

// class PersonalInformationTenantsView extends StatelessWidget {
//   const PersonalInformationTenantsView({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (_) => PersonalInformationTenantsCubit(),
//       child: Scaffold(
//         appBar: CommonAppbar(title: "Personal Information"),
//         body: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16.0),
//           child: PersonalInformationForm(),
//         ),
//       ),
//     );
//   }
// }

// class PersonalInformationForm extends StatefulWidget {
//   const PersonalInformationForm({super.key});

//   @override
//   State<PersonalInformationForm> createState() =>
//       _PersonalInformationFormState();
// }

// class _PersonalInformationFormState extends State<PersonalInformationForm> {
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController phoneController = TextEditingController();

//   late FocusNode _emailFocusNode;
//   late FocusNode _phoneFocusNode;
//   final phoneMaskFormatter = MaskTextInputFormatter(
//     mask: '(###) ### - ####',
//     filter: {"#": RegExp(r'[0-9]')},
//   );
//   @override
//   void initState() {
//     super.initState();
//     _emailFocusNode = FocusNode();
//     _phoneFocusNode = FocusNode();
//   }

//   @override
//   void dispose() {
//     emailController.dispose();
//     phoneController.dispose();
//     _emailFocusNode.dispose();
//     _phoneFocusNode.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BlocBuilder<
//       PersonalInformationTenantsCubit,
//       PersonalInformationTenantsState
//     >(
//       builder: (context, state) {
//         return Column(
//           children: [
//             Expanded(
//               child: ListView(
//                 children: [
//                   20.verticalSpace,

//                   // Gender and Marital Status Row
//                   Row(
//                     children: [
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               "Gender",
//                               style: AppTextStyleSU.semiBold18(
//                                 AppColors.primaryText,
//                               ),
//                             ),
//                             12.verticalSpace,

//                             Text(
//                               "Select your gender",
//                               style: AppTextStyleSU.regular14(
//                                 AppColors.lightText,
//                               ),
//                             ),
//                             4.verticalSpace,
//                             _buildGenderDropdown(state),
//                           ],
//                         ),
//                       ),
//                       16.horizontalSpace,
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               "Marital Status",
//                               style: AppTextStyleSU.semiBold18(
//                                 AppColors.primaryText,
//                               ),
//                             ),
//                             12.verticalSpace,
//                             Text(
//                               "select marital status",
//                               style: AppTextStyleSU.regular14(
//                                 AppColors.lightText,
//                               ),
//                             ),
//                             4.verticalSpace,
//                             _buildMaritalStatusDropdown(state),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),

//                   24.verticalSpace,

//                   // Email section
//                   Text(
//                     "Email",
//                     style: AppTextStyleSU.semiBold18(AppColors.primaryText),
//                   ),

//                   12.verticalSpace,
//                   MyAccountTextField(
//                     controller: emailController,
//                     focusNode: _emailFocusNode,
//                     textInputAction: TextInputAction.next,
//                     onSubmitted: (value) {
//                       _phoneFocusNode.requestFocus();
//                     },
//                     labelText: "Valid email ID (e.g.example@email.com) ",
//                     labelTextSize: 14.sp,
//                     hasError: state.emailError != null,
//                     onChanged: (value) {
//                       context
//                           .read<PersonalInformationTenantsCubit>()
//                           .onEmailChanged(value);
//                     },
//                     keyboardType: TextInputType.emailAddress,
//                   ),

//                   24.verticalSpace,

//                   // Mobile number section
//                   Text(
//                     "Mobile number",
//                     style: AppTextStyleSU.semiBold18(AppColors.primaryText),
//                   ),
//                   12.verticalSpace,
//                   Text(
//                     "Registered mobile number (e.g.+1 (416) 123-4567)",
//                     style: AppTextStyleSU.regular14(AppColors.lightText),
//                   ),
//                   4.verticalSpace,
//                   _buildPhoneField(state),
//                 ],
//               ),
//             ),
//             16.verticalSpace,
//             AppCommonButtonContainer(
//               height: 50.h,
//               onPressed:
//                   state.isFormValid && !state.isLoading
//                       ? () async {
//                         context
//                             .read<PersonalInformationTenantsCubit>()
//                             .setLoading(true);
//                         final prefs = await SharedPreferences.getInstance();
//                         await prefs.setBool("isAddedDetails", true);
//                         // Simulate API call
//                         Future.delayed(const Duration(seconds: 1), () {
//                           if (mounted) {
//                             context
//                                 .read<PersonalInformationTenantsCubit>()
//                                 .setLoading(false);
//                             Navigator.pop(context);
//                             Navigator.pop(context);
//                           }
//                         });
//                       }
//                       : () {},
//               backgroundColor:
//                   state.isFormValid ? AppColors.primaryColor : Colors.grey[300],
//               text: '',
//               borderRadius: BorderRadius.circular(16.r),
//               child:
//                   state.isLoading
//                       ? const LoadingIndicator()
//                       : Text(
//                         'Save & Next',
//                         style: AppTextStyleSU.semiBold18(
//                           AppColors.textWhiteColor,
//                         ),
//                       ),
//             ),
//             24.verticalSpace,
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildGenderDropdown(PersonalInformationTenantsState state) {
//     var border = OutlineInputBorder(
//       borderRadius: BorderRadius.circular(8.r),
//       borderSide: BorderSide(
//         color:
//             state.genderError != null
//                 ? AppColors.errorColor
//                 : state.gender != null
//                 ? AppColors.lightText
//                 : AppColors.backButtonBorderColor,
//         width: 1.5,
//       ),
//     );

//     return DropdownButtonFormField2<GenderType>(
//       key: ValueKey(state.gender),
//       value: state.gender,
//       isExpanded: true,
//       decoration: InputDecoration(
//         border: border,
//         enabledBorder: border,
//         focusedBorder: border,
//         errorBorder: border,
//         focusedErrorBorder: border,
//         contentPadding: EdgeInsets.only(right: 12.w, top: 0.h),
//       ),
//       hint: Text(
//         'Select',
//         style: AppTextStyleSU.regular16(AppColors.lightText),
//       ),
//       items:
//           GenderType.values
//               .map(
//                 (item) =>
//                     DropdownMenuItem(value: item, child: Text(item.label)),
//               )
//               .toList(),
//       onChanged: (value) {
//         context.read<PersonalInformationTenantsCubit>().onGenderChanged(value);
//       },
//       validator: (value) => value == null ? 'Please select gender' : null,
//       iconStyleData: const IconStyleData(
//         icon: Icon(Icons.keyboard_arrow_down, color: AppColors.primaryColor),
//         iconSize: 24,
//       ),
//       style: AppTextStyleSU.regular16(AppColors.textBlackColor),
//       dropdownStyleData: DropdownStyleData(
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(15),
//           color: Colors.white,
//         ),
//         elevation: 4,
//         offset: const Offset(0, 0),
//       ),
//       menuItemStyleData: const MenuItemStyleData(
//         padding: EdgeInsets.symmetric(horizontal: 16),
//       ),
//     );
//   }

//   Widget _buildMaritalStatusDropdown(PersonalInformationTenantsState state) {
//     var border = OutlineInputBorder(
//       borderRadius: BorderRadius.circular(8.r),
//       borderSide: BorderSide(
//         color:
//             state.maritalStatusError != null
//                 ? AppColors.errorColor
//                 : state.maritalStatus != null
//                 ? AppColors.lightText
//                 : AppColors.backButtonBorderColor,
//         width: 1.5,
//       ),
//     );

//     return DropdownButtonFormField2<MaritalStatusType>(
//       key: ValueKey(state.maritalStatus),
//       value: state.maritalStatus,
//       isExpanded: true,
//       decoration: InputDecoration(
//         border: border,
//         enabledBorder: border,
//         focusedBorder: border,
//         errorBorder: border,
//         focusedErrorBorder: border,
//         contentPadding: EdgeInsets.only(right: 12.w, top: 0.h),
//       ),
//       hint: Text(
//         'Select',
//         style: AppTextStyleSU.regular16(AppColors.lightText),
//       ),
//       items:
//           MaritalStatusType.values
//               .map(
//                 (item) =>
//                     DropdownMenuItem(value: item, child: Text(item.label)),
//               )
//               .toList(),
//       onChanged: (value) {
//         context.read<PersonalInformationTenantsCubit>().onMaritalStatusChanged(
//           value,
//         );
//       },
//       validator:
//           (value) => value == null ? 'Please select marital status' : null,
//       iconStyleData: const IconStyleData(
//         icon: Icon(Icons.keyboard_arrow_down, color: AppColors.primaryColor),
//         iconSize: 24,
//       ),
//       style: AppTextStyleSU.regular16(AppColors.textBlackColor),
//       dropdownStyleData: DropdownStyleData(
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(15),
//           color: Colors.white,
//         ),
//         elevation: 4,
//         offset: const Offset(0, 0),
//       ),
//       menuItemStyleData: const MenuItemStyleData(
//         padding: EdgeInsets.symmetric(horizontal: 16),
//       ),
//     );
//   }

//   Widget _buildPhoneField(PersonalInformationTenantsState state) {
//     var border = OutlineInputBorder(
//       borderRadius: BorderRadius.circular(8),
//       borderSide: BorderSide(
//         color:
//             state.phoneError != null
//                 ? AppColors.errorColor
//                 : state.phone != null && state.phone!.isNotEmpty
//                 ? AppColors.lightText
//                 : AppColors.backButtonBorderColor,
//         width: 1.5,
//       ),
//     );

//     return IntlPhoneField(
//       controller: phoneController,
//       focusNode: _phoneFocusNode,
//       textInputAction: TextInputAction.done,
//       onSubmitted: (value) {
//         FocusScope.of(context).unfocus();
//       },
//       inputFormatters: [phoneMaskFormatter],
//       disableLengthCheck: true,
//       showDropdownIcon: false,
//       flagsButtonPadding: EdgeInsets.only(left: 8.w),
//       dropdownTextStyle: AppTextStyleSU.regular14(AppColors.primaryText),
//       dropdownDecoration: BoxDecoration(
//         color: Colors.transparent,
//         borderRadius: BorderRadius.circular(10),
//       ),
//       initialCountryCode: 'CA',
//       onChanged: (phone) {
//         context.read<PersonalInformationTenantsCubit>().onPhoneChanged(
//           countryCode: phone.countryCode,
//           phone: phone.number,
//         );
//       },
//       decoration: InputDecoration(
//         hintText: 'Phone Number',
//         hintStyle: AppTextStyleSU.regular14(AppColors.lightText),
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 12,
//           vertical: 16,
//         ),
//         errorBorder: border,
//         border: border,
//         enabledBorder: border,
//         focusedBorder: border,
//       ),
//       style: AppTextStyleSU.regular14(AppColors.primaryText),
//     );
//   }
// }
