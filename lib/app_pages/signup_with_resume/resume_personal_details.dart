import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/api/api_service/account_details.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/auth/cubit/auth_state.dart';
import 'package:revun/app_pages/signup_with_resume/resume_parsed_data_store.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_textfield.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class ResumePersonalDetails extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String email;
  final String phone;

  const ResumePersonalDetails({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
  });

  @override
  State<ResumePersonalDetails> createState() => _ResumePersonalDetailsState();
}

class _ResumePersonalDetailsState extends State<ResumePersonalDetails> {
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final String _initialCountryISOCode;

  final phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(###) ### - ####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  @override
  void initState() {
    super.initState();
    final cubit = context.read<AuthCubit>();
    final cubitState = cubit.state;
    final cubitEmail = cubitState.email ?? '';
    final cubitPhoneDigits = cubitState.phoneNumber.replaceAll(
      RegExp(r'\D'),
      '',
    );

    final parsed = ResumeParsedDataStore.data;
    final parsedFirstName = (parsed?.firstName ?? '').trim();
    final parsedLastName = (parsed?.lastName ?? '').trim();
    final parsedEmail = (parsed?.email ?? '').trim();
    final parsedPhone = (parsed?.phone ?? '').replaceAll(RegExp(r'\D'), '');

    final firstName = widget.firstName.isNotEmpty
        ? widget.firstName
        : parsedFirstName;
    final lastName = widget.lastName.isNotEmpty
        ? widget.lastName
        : parsedLastName;
    final email = cubitEmail.isNotEmpty
        ? cubitEmail
        : (widget.email.isNotEmpty ? widget.email : parsedEmail);
    final rawPhone = cubitPhoneDigits.isNotEmpty
        ? cubitPhoneDigits
        : (widget.phone.isNotEmpty ? widget.phone : parsedPhone);
    final digits = rawPhone.replaceAll(RegExp(r'\D'), '');
    final maskedPhone =
        digits.isNotEmpty ? phoneMaskFormatter.maskText(digits) : '';

    _initialCountryISOCode = cubitState.countryISOCode.isNotEmpty
        ? cubitState.countryISOCode
        : 'CA';

    _firstNameController = TextEditingController(text: firstName);
    _lastNameController = TextEditingController(text: lastName);
    _emailController = TextEditingController(text: email);
    _phoneController = TextEditingController(text: maskedPhone);

    cubit.onFirstNameChanged(firstName);
    cubit.onLastNameChanged(lastName);
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _onNext() async {
    final cubit = context.read<AuthCubit>();
    if (cubit.state.isLoading) return;

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();

    if (firstName.isEmpty || lastName.isEmpty) {
      ShowAppMessage.showToast(
        AppLocalizations.of(context).resumePersonalEnterFirstAndLastName,
        type: ToastType.error,
      );
      return;
    }

    cubit.onFirstNameChanged(firstName);
    cubit.onLastNameChanged(lastName);

    FocusManager.instance.primaryFocus?.unfocus();

    final result = await cubit.signUpAuthApiCall();
    if (!mounted) return;

    if (!result.success) {
      ShowAppMessage.showToast(
        result.message,
        type: ToastType.error,
      );
      return;
    }

    final state = cubit.state;
    final phoneDigits = cubit.formatPhoneNumber(state.phoneNumber);
    await AccountDetailsService.postAccountInfo({
      'type': 'PERSONAL_INFORMATION',
      'data': {
        'first_name': firstName,
        'sur_name': lastName,
        'email': state.email,
        'mobile_number': phoneDigits,
        'country_code': state.countryCode,
      },
    }, isShowMessage: false);
    if (!mounted) return;

    Navigator.pushNamed(context, AppRoutes.resumePersonalInfo);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40,
        titleText: AppLocalizations.of(context).resumePersonalInformationTitle,
        onSkip:
            () => Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.resumeJobBoard,
              (route) => false,
            ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    24.verticalSpace,
                    _buildEditHeader(),
                    36.verticalSpace,
                    _buildNameFields(),
                    4.verticalSpace,
                    _buildNameHint(),
                    24.verticalSpace,
                    _buildEmailField(),
                    24.verticalSpace,
                    _buildPhoneField(),
                    24.verticalSpace,
                  ],
                ),
              ),
            ),
          ),
          _buildNextButton(),
        ],
      ),
    );
  }

  Widget _buildEditHeader() {
    return Row(
      children: [
        SvgPicture.string(
          '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_206_18577)">
<path d="M12.0013 6.66817L9.33465 4.0015M1.66797 14.3348L3.92421 14.0841C4.19987 14.0535 4.3377 14.0382 4.46653 13.9965C4.58083 13.9595 4.6896 13.9072 4.78989 13.8411C4.90294 13.7665 5.001 13.6685 5.19712 13.4724L14.0013 4.66817C14.7377 3.93179 14.7377 2.73788 14.0013 2.0015C13.2649 1.26512 12.071 1.26512 11.3347 2.0015L2.53045 10.8057C2.33433 11.0018 2.23627 11.0999 2.16173 11.2129C2.09559 11.3132 2.04331 11.422 2.00631 11.5363C1.96461 11.6651 1.94929 11.8029 1.91866 12.0786L1.66797 14.3348Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_206_18577">
<rect width="16" height="16" fill="white"/>
</clipPath>
</defs>
</svg>
''',
        ),
        8.horizontalSpace,
        Text(
          AppLocalizations.of(context).resumePersonalEditPersonalDetails,
          style: AppTextStyleSU.semiBold16(AppColors.primaryColor),
        ),
      ],
    );
  }

  Widget _buildNameFields() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).resumePersonalFirstNameLabel,
                style: AppTextStyleSU.regular16(AppColors.secondaryText),
              ),
              8.verticalSpace,
              AppTextField(
                controller: _firstNameController,
                hintText: AppLocalizations.of(context).resumePersonalFirstNameHint,
                borderColor: AppColors.fieldBorderColor,
                focusedColor: AppColors.fieldBorderColor,
                borderRadius: 8.r,
                textCapitalization: TextCapitalization.words,
                onChanged: (value) =>
                    context.read<AuthCubit>().onFirstNameChanged(value),
              ),
            ],
          ),
        ),
        16.horizontalSpace,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).resumePersonalLastNameLabel,
                style: AppTextStyleSU.regular16(AppColors.secondaryText),
              ),
              8.verticalSpace,
              AppTextField(
                controller: _lastNameController,
                hintText: AppLocalizations.of(context).resumePersonalLastNameHint,
                borderColor: AppColors.fieldBorderColor,
                focusedColor: AppColors.fieldBorderColor,
                borderRadius: 8.r,
                textCapitalization: TextCapitalization.words,
                onChanged: (value) =>
                    context.read<AuthCubit>().onLastNameChanged(value),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNameHint() {
    return Text(
      AppLocalizations.of(context).resumePersonalNameMatchIdHint,
      style: AppTextStyleSU.regular14(AppColors.secondaryText),
    );
  }

  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppLocalizations.of(context).resumePersonalEmailLabel, style: AppTextStyleSU.regular16(AppColors.secondaryText)),
        8.verticalSpace,
        AppTextField(
          controller: _emailController,
          readOnly: true,
          hintText: AppLocalizations.of(context).resumePersonalEmailHint,
          borderColor: AppColors.fieldBorderColor,
          focusedColor: AppColors.fieldBorderColor,
          borderRadius: 8.r,
          keyboardType: TextInputType.emailAddress,
        ),
      ],
    );
  }

  Widget _buildPhoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).resumePersonalMobileNumberLabel,
          style: AppTextStyleSU.regular16(AppColors.secondaryText),
        ),
        8.verticalSpace,
        IntlPhoneField(
          readOnly: true,
          pickerDialogStyle: PickerDialogStyle(
            backgroundColor: AppColors.textWhiteColor,
            countryCodeStyle: AppTextStyleSU.regular16(AppColors.primaryText),
            countryNameStyle: AppTextStyleSU.regular16(AppColors.primaryText),
            listTileDivider: Container(),
            listTilePadding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            searchFieldCursorColor: AppColors.primaryColor,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            searchFieldInputDecoration: InputDecoration(
              border: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.fieldBorderColor),
              ),
              hintText: AppLocalizations.of(context).resumePersonalCountrySearchHint,
              hintStyle: AppTextStyleSU.regular18(
                AppColors.primaryText.withValues(alpha: 0.3),
              ),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 16.0, bottom: 2),
                child: SvgIcon(
                  assetPath: ImagePath.searchGreyIcon,
                  height: 16.h,
                  width: 16.w,
                ),
              ),
              prefixIconConstraints: BoxConstraints(maxWidth: 42, minWidth: 38),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.fieldBorderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.fieldBorderColor),
              ),
            ),
          ),
          autovalidateMode: AutovalidateMode.onUserInteraction,
          controller: _phoneController,
          inputFormatters: [phoneMaskFormatter],
          disableLengthCheck: true,
          showDropdownIcon: false,
          flagsButtonPadding: EdgeInsets.only(left: 8.w),
          dropdownTextStyle: AppTextStyleSU.regular18(AppColors.primaryText),
          dropdownDecoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          onCountryChanged: (country) {},
          initialCountryCode: _initialCountryISOCode,
          onChanged: (phone) {},
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.textWhiteColor,
            errorText: "",
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
            hintText: AppLocalizations.of(context).resumePersonalPhoneHint,
            hintStyle: AppTextStyleSU.regular16(AppColors.lightText),
            contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 0),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: AppColors.fieldBorderColor,
                width: 1.5,
              ),
            ),
          ),
          style: AppTextStyleSU.regular18(AppColors.lightText),
          validator: (value) {
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildSecurityNote() {
    return RichText(
      text: TextSpan(
        style: AppTextStyleSU.regular16(
          AppColors.subTextColor,
          textHeight: 1.4,
        ),
        children: [
          TextSpan(
            text:
                AppLocalizations.of(context).resumePersonalSecurityNotePrefix,
          ),
          TextSpan(
            text: AppLocalizations.of(context).resumePersonalAccountSettings,
            style: AppTextStyleSU.regular16(AppColors.newPrimaryColor),
          ),
          const TextSpan(text: '.'),
        ],
      ),
    );
  }

  Widget _buildNextButton() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: _buildSecurityNote(),
        ),
        24.verticalSpace,
        BlocBuilder<AuthCubit, AuthState>(
          buildWhen: (p, c) => p.isLoading != c.isLoading,
          builder: (context, state) {
            final isLoading = state.isLoading;
            return Container(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
              color: Colors.white,
              child: GestureDetector(
                onTap: isLoading ? null : _onNext,
                child: Container(
                  width: double.infinity,
                  height: 50.h,
                  decoration: BoxDecoration(
                    color: AppColors.newPrimaryColor,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  alignment: Alignment.center,
                  child: isLoading
                      ? SizedBox(
                          width: 20.w,
                          height: 20.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Text(
                          AppLocalizations.of(context).resumePersonalNextButton,
                          style: AppTextStyleSU.semiBold18(Colors.white),
                        ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
