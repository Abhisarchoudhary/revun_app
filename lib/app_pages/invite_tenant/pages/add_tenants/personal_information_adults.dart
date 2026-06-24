import 'dart:io';
import 'dart:ui';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/api/api_service/account_details.dart';
import 'package:revun/api/api_service/auth_services.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/auth/model/request_models/signup_model.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/models/reserve/add_occupant_request.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/navigation.dart';

import '../../../../common_widget/app_common_button_container.dart';
import '../../../../common_widget/keyboard_toolbar.dart';
import '../../../../theme/app_colors.dart';
import '../../../../utils/app_textstyle_su.dart';
import '../../cubit/addtetant_sourceIcome_cubit.dart';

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
  commonLaw("Common-Law"),
  preferNotToSay("Prefer Not To Say");

  final String label;

  const MaritalStatusType(this.label);
}

enum CreditScoreType {
  excellent("Excellent (750+)"),
  good("Good (700-749)"),
  fair("Fair (650-699)"),
  poor("Poor (600-649)"),
  veryPoor("Very Poor (Below 600)"),
  unknown("No Credit History");

  final String label;

  const CreditScoreType(this.label);
}

class PersonalInformationAdultsState extends Equatable {
  final GenderType? gender;
  final MaritalStatusType? maritalStatus;
  final String? email;
  final String? phone;
  final String? countryCode;
  final CreditScoreType? creditScore;
  final bool isLoading;

  final String? genderError;
  final String? maritalStatusError;
  final String? emailError;
  final String? phoneError;
  final String? creditScoreError;

  const PersonalInformationAdultsState({
    this.gender,
    this.maritalStatus,
    this.email,
    this.phone,
    this.countryCode,
    this.creditScore,
    this.isLoading = false,
    this.genderError,
    this.maritalStatusError,
    this.emailError,
    this.phoneError,
    this.creditScoreError,
  });

  PersonalInformationAdultsState copyWith({
    GenderType? gender,
    MaritalStatusType? maritalStatus,
    String? email,
    String? phone,
    String? countryCode,
    CreditScoreType? creditScore,
    bool? isLoading,
    String? genderError,
    String? maritalStatusError,
    String? emailError,
    String? phoneError,
    String? creditScoreError,
  }) {
    return PersonalInformationAdultsState(
      gender: gender ?? this.gender,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      countryCode: countryCode ?? this.countryCode,
      creditScore: creditScore ?? this.creditScore,
      isLoading: isLoading ?? this.isLoading,
      genderError: genderError,
      maritalStatusError: maritalStatusError,
      emailError: emailError,
      phoneError: phoneError,
      creditScoreError: creditScoreError,
    );
  }

  bool get isFormValid {
    return gender != null &&
        maritalStatus != null &&
        email?.isNotEmpty == true &&
        emailError == null &&
        phone?.isNotEmpty == true &&
        phoneError == null &&
        genderError == null &&
        maritalStatusError == null;
  }

  /// For no-income flow: only gender + marital status are required,
  /// email and phone are optional.
  bool get isFormValidNoIncome {
    final emailOk = email == null || email!.isEmpty || emailError == null;
    final phoneOk = phone == null || phone!.isEmpty || phoneError == null;
    return gender != null &&
        maritalStatus != null &&
        genderError == null &&
        maritalStatusError == null &&
        emailOk &&
        phoneOk;
  }

  bool get isFormValidWithCreditScore {
    return isFormValid && creditScore != null && creditScoreError == null;
  }

  @override
  List<Object?> get props => [
    gender,
    maritalStatus,
    email,
    phone,
    countryCode,
    creditScore,
    isLoading,
    genderError,
    maritalStatusError,
    emailError,
    phoneError,
    creditScoreError,
  ];
}

class PersonalInformationAdultsCubit
    extends Cubit<PersonalInformationAdultsState> {
  PersonalInformationAdultsCubit()
    : super(const PersonalInformationAdultsState());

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
    final isValid = digitsOnly.length == 10;

    emit(
      state.copyWith(
        phone: phone,
        countryCode: countryCode,
        phoneError: phone.isEmpty ? "" : (isValid ? null : ""),
      ),
    );
  }

  void onCreditScoreChanged(CreditScoreType? value) {
    emit(
      state.copyWith(
        creditScore: value,
        creditScoreError: value == null ? "Please select credit score" : null,
      ),
    );
  }

  void setLoading(bool loading) {
    emit(state.copyWith(isLoading: loading));
  }
}

class PersonalInformationAdultsView extends StatelessWidget {
  final bool isFromAddAdult;
  final bool hasNoIncome;
  final String? tenantId;
  final String? tenantStayId;
  final bool isInviteFlow;
  final String? inviteFirstName;
  final String? inviteLastName;
  final int? inviteAge;

  const PersonalInformationAdultsView({
    super.key,
    this.isFromAddAdult = false,
    this.hasNoIncome = false,
    this.tenantId,
    this.tenantStayId,
    this.isInviteFlow = false,
    this.inviteFirstName,
    this.inviteLastName,
    this.inviteAge,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PersonalInformationAdultsCubit(),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: CommonAppbar(
          title: AppLocalizations.of(context).inviteTenantPersonalInformation,
        ),
        body: PersonalInformationAdultsForm(
          isFromAddAdult: isFromAddAdult,
          hasNoIncome: hasNoIncome,
          tenantId: tenantId,
          tenantStayId: tenantStayId,
          isInviteFlow: isInviteFlow,
          inviteFirstName: inviteFirstName,
          inviteLastName: inviteLastName,
          inviteAge: inviteAge,
        ),
      ),
    );
  }
}

class PersonalInformationAdultsForm extends StatefulWidget {
  final bool isFromAddAdult;
  final bool hasNoIncome;
  final String? tenantId;
  final String? tenantStayId;
  final bool isInviteFlow;
  final String? inviteFirstName;
  final String? inviteLastName;
  final int? inviteAge;

  const PersonalInformationAdultsForm({
    super.key,
    required this.isFromAddAdult,
    this.hasNoIncome = false,
    this.tenantId,
    this.tenantStayId,
    this.isInviteFlow = false,
    this.inviteFirstName,
    this.inviteLastName,
    this.inviteAge,
  });

  @override
  State<PersonalInformationAdultsForm> createState() =>
      _PersonalInformationAdultsFormState();
}

class _PersonalInformationAdultsFormState
    extends State<PersonalInformationAdultsForm> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController monthlyIncomeController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  late FocusNode _emailFocusNode;
  late FocusNode _phoneFocusNode;
  late FocusNode _monthlyIncomeFocusNode;

  bool creditcard = false;

  final phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(###) ### - ####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  void initState() {
    super.initState();
    _emailFocusNode = FocusNode();
    _phoneFocusNode = FocusNode();
    _monthlyIncomeFocusNode = FocusNode();
  }

  @override
  void dispose() {
    emailController.dispose();
    phoneController.dispose();
    _emailFocusNode.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      PersonalInformationAdultsCubit,
      PersonalInformationAdultsState
    >(
      builder: (context, state) {
        return Stack(
          children: [
            Padding(
              // Lift the whole form above the keyboard + floating toolbar
              // (the Scaffold uses resizeToAvoidBottomInset: false). The extra
              // 60.h clears the KeyboardToolbar height so focused fields and the
              // last field scroll fully above it, with no white gap.
              padding: EdgeInsets.only(
                left: 16.w,
                right: 16.w,
                bottom: MediaQuery.of(context).viewInsets.bottom > 0
                    ? MediaQuery.of(context).viewInsets.bottom + 60.h
                    : 0,
              ),
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      children: [
                        20.verticalSpace,
                        // Gender and Marital Status
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context).inviteTenantGender,
                              style: AppTextStyleSU.regular16(
                                AppColors.secondaryText,
                              ),
                            ),
                            4.verticalSpace,
                            _buildGenderDropdown(state),
                          ],
                        ),
                        24.verticalSpace,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(
                                context,
                              ).inviteTenantMaritalStatus,
                              style: AppTextStyleSU.regular16(
                                AppColors.secondaryText,
                              ),
                            ),
                            4.verticalSpace,
                            _buildMaritalStatusDropdown(state),
                          ],
                        ),
                        24.verticalSpace,
                        // Email
                        MyAccountTextField(
                          hasError: state.emailError != null,
                          focusNode: _emailFocusNode,
                          textInputAction: TextInputAction.next,
                          onSubmitted: (value) {
                            _phoneFocusNode.requestFocus();
                          },
                          onChanged: (value) {
                            context
                                .read<PersonalInformationAdultsCubit>()
                                .onEmailChanged(value);
                          },
                          keyboardType: TextInputType.emailAddress,
                          controller: emailController,
                          labelText: AppLocalizations.of(context).email,
                          labelTextSize: 16.sp,
                        ),
                        24.verticalSpace,
                        // Mobile number
                        Text(
                          AppLocalizations.of(context).inviteTenantMobileNumber,
                          style: AppTextStyleSU.regular16(
                            AppColors.secondaryText,
                          ),
                        ),
                        4.verticalSpace,
                        _buildPhoneField(state),

                        24.verticalSpace,

                        if (widget.isFromAddAdult && !widget.hasNoIncome)
                          // Monthly income
                          MyAccountTextField(
                            hasError: state.emailError != null,
                            focusNode: _monthlyIncomeFocusNode,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              DollarThousandFormatter(),
                            ],
                            onSubmitted: (value) {
                              _phoneFocusNode.requestFocus();
                            },
                            onChanged: (value) {},
                            keyboardType: TextInputType.number,
                            controller: monthlyIncomeController,
                            labelText: AppLocalizations.of(
                              context,
                            ).inviteTenantMonthlyIncome,
                            labelTextSize: 16.sp,
                          ),
                        if (widget.isFromAddAdult && !widget.hasNoIncome)
                          4.verticalSpace,
                        if (widget.isFromAddAdult && !widget.hasNoIncome)
                          Text(
                            AppLocalizations.of(
                              context,
                            ).inviteTenantGrossIncomeCad,
                            style: AppTextStyleSU.regular14(
                              AppColors.secondaryText,
                            ),
                          ),
                        if (!widget.isFromAddAdult && !widget.hasNoIncome)
                          // Credit Score
                          Text(
                            AppLocalizations.of(context).inviteTenantCreditScore,
                            style: AppTextStyleSU.semiBold18(
                              AppColors.primaryText,
                            ),
                          ),
                        if (!widget.isFromAddAdult && !widget.hasNoIncome)
                          12.verticalSpace,
                        if (!widget.isFromAddAdult && !widget.hasNoIncome)
                          Text(
                            AppLocalizations.of(
                              context,
                            ).inviteTenantSelectCreditScore,
                            style: AppTextStyleSU.regular14(
                              AppColors.lightText,
                            ),
                          ),
                        if (!widget.isFromAddAdult && !widget.hasNoIncome)
                          4.verticalSpace,
                        if (!widget.isFromAddAdult && !widget.hasNoIncome)
                          Container(
                            height: 50,
                            child: Builder(
                              builder: (context) {
                                var border = OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: BorderSide(
                                    color:
                                        state.creditScoreError != null &&
                                                !creditcard
                                            ? AppColors.errorColor
                                            : state.creditScore != null
                                            ? AppColors.lightText
                                            : AppColors.backButtonBorderColor,
                                    width: 1.5,
                                  ),
                                );
                                return DropdownButtonFormField2<String>(
                                  isExpanded: true,
                                  decoration: InputDecoration(
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    border: border,
                                    enabledBorder: border,
                                    focusedBorder: border,
                                    errorBorder: border,
                                    focusedErrorBorder: border,
                                  ),
                                  hint: Text(
                                    AppLocalizations.of(
                                      context,
                                    ).inviteTenantSelect,
                                    style: AppTextStyleSU.regular18(
                                      AppColors.lightText,
                                    ),
                                  ),
                                  value: state.creditScore?.label,
                                  items:
                                      CreditScoreType.values
                                          .map(
                                            (item) => DropdownMenuItem<String>(
                                              value: item.label,
                                              child: Text(
                                                item.label,
                                                style: AppTextStyleSU.regular16(
                                                  AppColors.primaryText,
                                                ),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                  validator: (value) {
                                    if (value == null && !creditcard) {
                                      return AppLocalizations.of(
                                        context,
                                      ).inviteTenantSelectCreditScoreOrOrder;
                                    }
                                    return null;
                                  },
                                  onChanged: (value) {
                                    final creditScoreType = CreditScoreType
                                        .values
                                        .firstWhere(
                                          (type) => type.label == value,
                                        );
                                    context
                                        .read<PersonalInformationAdultsCubit>()
                                        .onCreditScoreChanged(creditScoreType);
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
                                    ),
                                  ),
                                  menuItemStyleData: const MenuItemStyleData(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        if (!widget.isFromAddAdult && !widget.hasNoIncome)
                          if (state.creditScoreError != null)
                            Padding(
                              padding: EdgeInsets.only(top: 4.h),
                              child: Text(
                                state.creditScoreError!,
                                style: AppTextStyleSU.regular12(
                                  AppColors.errorColor,
                                ),
                              ),
                            ),
                        if (!widget.isFromAddAdult && !widget.hasNoIncome)
                          16.verticalSpace,
                        if (!widget.isFromAddAdult && !widget.hasNoIncome)
                          InkWell(
                            borderRadius: BorderRadius.circular(24.r),
                            onTap: () {
                              if (!creditcard) {
                                // Show generating dialog when Order Report is clicked
                                WidgetsBinding.instance.addPostFrameCallback((
                                  _,
                                ) {
                                  _showGeneratingDialog();
                                });
                              } else {
                                // Show report pending dialog when credit report is clicked
                                WidgetsBinding.instance.addPostFrameCallback((
                                  _,
                                ) {
                                  _showReportPendingDialog();
                                });
                              }
                            },
                            child: Container(
                              height: 72.h,
                              padding: EdgeInsets.symmetric(horizontal: 8.w),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppColors.disableButtonColor,
                                  width: 1.5.w,
                                ),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        AppLocalizations.of(
                                          context,
                                        ).inviteTenantCreditReport,
                                        style: AppTextStyleSU.regular18(
                                          AppColors.primaryText,
                                        ),
                                      ),
                                    ],
                                  ),
                                  creditcard
                                      ? Row(
                                        children: [
                                          Text(
                                            AppLocalizations.of(
                                              context,
                                            ).inviteTenantPending,
                                            style: AppTextStyleSU.regular12(
                                              AppColors.lightText,
                                            ).copyWith(
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                          12.horizontalSpace,
                                          Container(
                                            height: 35,
                                            width: 35,
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade300,
                                              shape: BoxShape.circle,
                                            ),
                                            child: IconButton(
                                              padding: EdgeInsets.all(0),
                                              icon: Icon(
                                                Icons.remove_red_eye_rounded,
                                                color: Colors.black,
                                                size: 20,
                                              ),
                                              onPressed: () {
                                                if (creditcard) {
                                                  _showReportPendingDialog();
                                                }
                                              },
                                            ),
                                          ),
                                        ],
                                      )
                                      : Row(
                                        children: [
                                          Container(
                                            padding: EdgeInsets.only(
                                              top: 5.h,
                                              bottom: 5.h,
                                              left: 10.w,
                                              right: 6.w,
                                            ),
                                            // padding: EdgeInsets.symmetric(
                                            //   vertical: 5.h,
                                            //   horizontal: 6.w,
                                            // ),
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryColor,
                                              borderRadius:
                                                  BorderRadius.circular(12.r),
                                            ),
                                            child: Row(
                                              children: [
                                                Text(
                                                  AppLocalizations.of(
                                                    context,
                                                  ).inviteTenantOrderReport,
                                                  style:
                                                      AppTextStyleSU.semiBold14(
                                                        AppColors
                                                            .textWhiteColor,
                                                      ),
                                                ),
                                                8.horizontalSpace,
                                                Container(
                                                  width: 34.w,
                                                  height: 30.h,
                                                  decoration: BoxDecoration(
                                                    color:
                                                        AppColors
                                                            .textWhiteColor,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8.r,
                                                        ),
                                                    // shape: BoxShape.circle, // circular shape
                                                  ),
                                                  alignment: Alignment.center,
                                                  // center text inside
                                                  child: Padding(
                                                    padding: EdgeInsets.all(
                                                      4.w,
                                                    ),
                                                    child: Text(
                                                      "\$19",
                                                      style:
                                                          AppTextStyleSU.semiBold14(
                                                            AppColors
                                                                .blackColor,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                                // Show Skip button only if credit score is selected

                                                //   padding: EdgeInsets.all(4.w),
                                                //   decoration: BoxDecoration(
                                                //     color: AppColors.textWhiteColor,
                                                //     borderRadius: BorderRadius.circular(16.r),
                                                //   ),
                                                //   child: Text(
                                                //     "\$19",
                                                //     style: AppTextStyleSU.semiBold14(
                                                //       AppColors.blackColor,
                                                //     ),
                                                //   ),
                                                // ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                ],
                              ),
                            ),
                          ),
                        if (!widget.hasNoIncome) ...[
                          16.verticalSpace,
                          Text(
                            widget.isFromAddAdult
                                ? AppLocalizations.of(
                                  context,
                                ).inviteTenantOccupantLinkInfo
                                : AppLocalizations.of(
                                  context,
                                ).inviteTenantUnlockReportInfo,
                            style: AppTextStyleSU.regular16(
                              AppColors.lightText,
                              textHeight: 1.4,
                            ).copyWith(letterSpacing: -.4),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Hide the Continue button while typing — the floating
                  // toolbar's Done/Next handles navigation then.
                  if (MediaQuery.of(context).viewInsets.bottom == 0) ...[
                  16.verticalSpace,
                  AppCommonButtonContainer(
                    height: 50.h,
                    onPressed: () async {
                      final cubit =
                          context.read<PersonalInformationAdultsCubit>();

                      if (widget.hasNoIncome || widget.isFromAddAdult) {
                        cubit.setLoading(true);
                        final saved = await _savePersonalInformation(state);
                        cubit.setLoading(false);
                        if (!saved || !mounted) return;
                        // Pop back to caller with success signal
                        Navigator.pop(context, true);
                        return;
                      }
                      if ((state.isFormValid) && !state.isLoading) {
                        cubit.setLoading(true);
                        final saved = await _savePersonalInformation(state);
                        cubit.setLoading(false);
                        if (!saved || !mounted) return;
                        // Go directly to next page
                        context
                            .read<AddTetantSourceOfIncomeCubit>()
                            .clearSelectedSource();
                        NavigationService.navigateTo(
                          AppRoutes.AddtetantssourceOfIncomeView,
                          arguments: "Add details",
                        );
                      }
                    },
                    backgroundColor: AppColors.newPrimaryColor,
                    isDisabled: _isButtonEnable(state),
                    text: AppLocalizations.of(context).continueButton,
                    isLoading: state.isLoading,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  24.verticalSpace,
                  ],
                ],
              ),
            ),
            if (MediaQuery.of(context).viewInsets.bottom > 0)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: KeyboardToolbar(inBottomNavigationBar: true, 
                  focusNodes: [
                    _emailFocusNode,
                    _phoneFocusNode,
                    if (widget.isFromAddAdult && !widget.hasNoIncome)
                      _monthlyIncomeFocusNode,
                  ],
                  doneLabel: 'Done',
                  onDone: () => FocusScope.of(context).unfocus(),
                ),
              ),
          ],
        );
      },
    );
  }

  /// Save occupant personal information via `/api/v2/account-information`
  /// with `type: PERSONAL_INFORMATION`.
  Future<bool> _savePersonalInformation(
    PersonalInformationAdultsState state,
  ) async {
    try {
      String? resolvedTenantId = widget.tenantId;

      // Logged-in tenant adding the occupant; read before the async gaps below.
      final currentTenantId = context.read<AuthCubit>().state.userData?.id;

      if (widget.isInviteFlow) {
        final createResponse = await AuthServices.createUser(
          SignUpModel(
            firstName: widget.inviteFirstName,
            lastName: widget.inviteLastName,
            email: state.email?.isNotEmpty == true ? state.email : null,
            phoneNumber: state.phone,
            countryCode: state.countryCode,
            countryISOCode: 'CA',
            platform: Platform.isAndroid ? 'android' : 'ios',
            termsAccepted: true,
            preferredLanguage: 'en',
          ),
        );

        if (createResponse?.status != true && createResponse?.success != true) {
          return false;
        }
        resolvedTenantId = createResponse?.data?.tenant?.id;

        if (resolvedTenantId != null) {
          await MyStaysService.addOccupant(
            AddOccupantRequest(
              occupantId: resolvedTenantId,
              tenantId: currentTenantId,
              tenantStayId: widget.tenantStayId,
            ),
          );
        }

        // Step 1: basic info (name + age) with tenant_id
        await AccountDetailsService.postAccountInfo({
          'type': 'PERSONAL_INFORMATION',
          if (resolvedTenantId != null) 'tenant_id': resolvedTenantId,
          'data': {
            'first_name': widget.inviteFirstName,
            'last_name': widget.inviteLastName,
            if (widget.inviteAge != null) 'age': widget.inviteAge,
          },
        }, isShowMessage: false);
      }

      // Step 2: adult info (gender, marital status, email, phone, income/credit)
      final data = <String, dynamic>{
        'gender': state.gender?.label,
        'marital_status': state.maritalStatus?.label,
        if (state.creditScore != null) 'credit_score': state.creditScore!.label,
        if (state.email?.isNotEmpty == true) 'email': state.email,
        if (state.phone?.isNotEmpty == true) ...{
          'mobile_number': state.phone,
          'country_code': state.countryCode,
        },
      };

      final monthlyIncome = monthlyIncomeController.text.trim();
      if (monthlyIncome.isNotEmpty) {
        data['monthly_income'] =
            double.tryParse(monthlyIncome.replaceAll(RegExp(r'[^\d.]'), '')) ??
            0.0;
      }

      final response = await AccountDetailsService.postAccountInfo({
        'type': 'PERSONAL_INFORMATION',
        if (resolvedTenantId != null) 'tenant_id': resolvedTenantId,
        'data': data,
      }, isShowMessage: false);
      return response?['success'] == true;
    } catch (e) {
      debugPrint('Error saving occupant personal information: $e');
      return false;
    }
  }

  bool _isButtonEnable(PersonalInformationAdultsState state) {
    if (widget.hasNoIncome) {
      return !state.isFormValidNoIncome;
    } else if (widget.isFromAddAdult) {
      return !state.isFormValid;
    } else {
      return !(state.isFormValid && (state.creditScore != null || creditcard));
    }
  }

  Widget _buildGenderDropdown(PersonalInformationAdultsState state) {
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: BorderSide(
        color:
            state.genderError != null
                ? AppColors.errorColor
                : AppColors.backButtonBorderColor,
        width: 1.5,
      ),
    );

    return DropdownButtonFormField2<GenderType>(
      key: ValueKey(state.gender),
      value: state.gender,
      isExpanded: true,
      decoration: InputDecoration(
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        errorBorder: border,
        focusedErrorBorder: border,
        contentPadding: EdgeInsets.only(right: 12.w, top: 0.h),
      ),
      hint: Text(
        AppLocalizations.of(context).inviteTenantSelect,
        style: AppTextStyleSU.regular16(AppColors.lightText),
      ),
      items:
          GenderType.values
              .map(
                (item) =>
                    DropdownMenuItem(value: item, child: Text(item.label)),
              )
              .toList(),
      onChanged: (value) {
        context.read<PersonalInformationAdultsCubit>().onGenderChanged(value);
      },
      validator:
          (value) =>
              value == null
                  ? AppLocalizations.of(context).inviteTenantPleaseSelectGender
                  : null,
      iconStyleData: const IconStyleData(
        icon: Icon(Icons.keyboard_arrow_down, color: AppColors.primaryColor),
        iconSize: 24,
      ),
      selectedItemBuilder: (context) {
        return GenderType.values.map((item) {
          return Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyleSU.regular16(AppColors.primaryText),
          );
        }).toList();
      },
      style: AppTextStyleSU.regular16(AppColors.textBlackColor),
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
    );
  }

  Widget _buildMaritalStatusDropdown(PersonalInformationAdultsState state) {
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: BorderSide(
        color:
            state.maritalStatusError != null
                ? AppColors.errorColor
                : AppColors.backButtonBorderColor,
        width: 1.5,
      ),
    );

    return DropdownButtonFormField2<MaritalStatusType>(
      key: ValueKey(state.maritalStatus),
      value: state.maritalStatus,
      isExpanded: true,
      decoration: InputDecoration(
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        errorBorder: border,
        focusedErrorBorder: border,
        contentPadding: EdgeInsets.only(right: 12.w, top: 0.h),
      ),
      hint: Text(
        AppLocalizations.of(context).inviteTenantSelect,
        style: AppTextStyleSU.regular16(AppColors.lightText),
      ),
      items:
          MaritalStatusType.values
              .map(
                (item) =>
                    DropdownMenuItem(value: item, child: Text(item.label)),
              )
              .toList(),
      onChanged: (value) {
        context.read<PersonalInformationAdultsCubit>().onMaritalStatusChanged(
          value,
        );
      },
      selectedItemBuilder: (context) {
        return MaritalStatusType.values.map((item) {
          return Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyleSU.regular16(AppColors.primaryText),
          );
        }).toList();
      },
      validator:
          (value) =>
              value == null
                  ? AppLocalizations.of(
                    context,
                  ).inviteTenantPleaseSelectMaritalStatus
                  : null,
      iconStyleData: const IconStyleData(
        icon: Icon(Icons.keyboard_arrow_down, color: AppColors.primaryColor),
        iconSize: 24,
      ),
      style: AppTextStyleSU.regular16(AppColors.textBlackColor),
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
    );
  }

  Widget _buildPhoneField(PersonalInformationAdultsState state) {
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(
        color:
            state.phoneError != null
                ? AppColors.errorColor
                : state.phone != null && state.phone!.isNotEmpty
                ? AppColors.lightText
                : AppColors.backButtonBorderColor,
        width: 1.5,
      ),
    );

    return IntlPhoneField(
      controller: phoneController,
      focusNode: _phoneFocusNode,
      textInputAction: TextInputAction.done,
      onSubmitted: (value) {
        FocusScope.of(context).unfocus();
      },
      inputFormatters: [phoneMaskFormatter],
      disableLengthCheck: true,
      showDropdownIcon: false,
      flagsButtonPadding: EdgeInsets.only(left: 8.w),
      dropdownTextStyle: AppTextStyleSU.regular18(AppColors.primaryText),
      dropdownDecoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      initialCountryCode: 'CA',
      onTap: () {},
      onChanged: (phone) {
        final rawNumber = phoneMaskFormatter.getUnmaskedText();
        context.read<PersonalInformationAdultsCubit>().onPhoneChanged(
          countryCode: phone.countryCode,
          phone: rawNumber,
        );
      },

      decoration: InputDecoration(
        hintText: '(416) 943-1910',
        hintStyle: AppTextStyleSU.regular14(AppColors.lightText),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 16,
        ),
        errorBorder: border,
        border: border,
        enabledBorder: border,
        focusedBorder: border,
      ),
      style: AppTextStyleSU.regular14(AppColors.primaryText),
    );
  }

  void _showGeneratingDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,

      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.2),
      // dim background
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3), // background blur
          child: Center(
            child: Dialog(
              insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header with close button
                  Padding(
                    padding: EdgeInsets.only(
                      top: 24.h,
                      right: 16.w,
                      left: 16.w,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 24.w, height: 24.h),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              AppLocalizations.of(context).inviteTenantGenerating,
                              style: AppTextStyleSU.semiBold24(
                                AppColors.primaryText,
                              ),
                              textAlign:
                                  TextAlign.center, // centers text in Expanded
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                          child: Container(
                            width: 24.w,
                            height: 24.h,
                            decoration: BoxDecoration(
                              color: Color(0xFF001D3D4D).withOpacity(0.3),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close,
                              size: 16.sp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Content
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 24.h),
                    child: Column(
                      children: [
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: AppTextStyleSU.regular16(
                              const Color(0xFF001D3D),
                              textHeight: 1.25,
                            ),
                            children: [
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).inviteTenantYour,
                              ),
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).inviteTenantCreditReportSpan,
                                style: AppTextStyleSU.semiBold16(
                                  const Color(0xFF001D3D),
                                ), // bold
                              ),
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).inviteTenantReportGeneratingSpan,
                              ),
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).inviteTenantMyDetailsSpan,
                                style: AppTextStyleSU.semiBold16(
                                  const Color(0xFF001D3D),
                                ), // bold
                              ),
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).inviteTenantPageSpan,
                              ),
                            ],
                          ),
                        ),
                        24.verticalSpace,
                        // Property image in dialog
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8.r),
                          child: Image.asset(
                            "assets/my_stays/creadit_report.png",
                            height: 239.h,
                            width: double.infinity,
                            fit: BoxFit.fill,
                          ),
                        ),
                        24.verticalSpace,
                        AppCommonButton(
                          height: 50,
                          width: double.infinity,
                          text: AppLocalizations.of(context).continueButton,
                          onPressed: () {
                            setState(() {
                              creditcard = true;
                            });
                            Navigator.of(context).pop();
                          },
                          fontStyle: AppTextStyleSU.semiBold16(
                            AppColors.textWhiteColor,
                          ),
                          backgroundColor: AppColors.primaryColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showReportPendingDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,

      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.2),
      // dim background
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3), // background blur
          child: Center(
            child: Dialog(
              insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header with close button
                  Padding(
                    padding: EdgeInsets.only(
                      top: 24.h,
                      right: 16.w,
                      left: 16.w,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 24.w, height: 24.h),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              AppLocalizations.of(
                                context,
                              ).inviteTenantCreditReportPending,
                              style: AppTextStyleSU.semiBold24(
                                AppColors.primaryText,
                              ),
                              textAlign:
                                  TextAlign.center, // centers text in Expanded
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                          child: Container(
                            width: 24.w,
                            height: 24.h,
                            decoration: BoxDecoration(
                              color: Color(0xFF001D3D4D).withOpacity(0.3),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close,
                              size: 16.sp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Content
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 24.h),
                    child: Column(
                      children: [
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: AppTextStyleSU.regular16(
                              const Color(0xFF001D3D),
                              textHeight: 1.25,
                            ),
                            children: [
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).inviteTenantYour,
                              ),
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).inviteTenantCreditReportSpan,
                                style: AppTextStyleSU.semiBold16(
                                  const Color(0xFF001D3D),
                                ), // bold
                              ),
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).inviteTenantReportPendingSpan,
                              ),
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).inviteTenantMyDetailsSpanPending,
                                style: AppTextStyleSU.semiBold16(
                                  const Color(0xFF001D3D),
                                ), // bold
                              ),
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).inviteTenantReportPendingSectionSpan,
                              ),
                            ],
                          ),
                        ),
                        24.verticalSpace,
                        // Property image in dialog
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8.r),
                          child: Image.asset(
                            "assets/my_stays/creadit_report.png",
                            height: 239.h,
                            width: double.infinity,
                            fit: BoxFit.fill,
                          ),
                        ),
                        24.verticalSpace,
                        AppCommonButton(
                          height: 50,
                          width: double.infinity,
                          text: AppLocalizations.of(context).continueButton,
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          fontStyle: AppTextStyleSU.semiBold16(
                            AppColors.textWhiteColor,
                          ),
                          backgroundColor: AppColors.primaryColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
