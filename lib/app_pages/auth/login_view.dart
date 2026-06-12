import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/app_pages/auth/services/social_services.dart';
import 'package:revun/app_pages/onboarding/choose_user_type.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/app_locales.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

import '../../common_widget/app_underline_text.dart';
import '../../routes/app_pages.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_textstyle_su.dart';
import '../../utils/constants.dart' as constants;
import '../../utils/navigation.dart';
import 'cubit/auth_cubit.dart';
import 'cubit/auth_state.dart';
import 'model/request_models/signup_model.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key, this.args});

  final Map<String, dynamic>? args;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final TextEditingController phoneController = TextEditingController();
  final FocusNode phoneFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  final phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(###) ### - ####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  @override
  void initState() {
    context.read<AuthCubit>().init(args: widget.args);
    phoneFocusNode.addListener(_updateKeyboardVisibility);
    super.initState();
  }

  void _updateKeyboardVisibility() {
    final hasFocus = phoneFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  /// Active language from the central [AppLocales] registry so the chip covers
  /// every supported locale (not just the six with PNG icons) and never drifts
  /// from the picker.
  AppLanguage _currentLanguage() =>
      AppLocales.languageFromCode(PreferencesManager.getPreferredLanguage());

  /// Leading flag for the chip: PNG asset when one exists, otherwise the
  /// emoji-flag fallback (mirrors the picker in `choose_language_view.dart`).
  Widget _languageFlag(AppLanguage lang) {
    if (lang.assetIcon != null) {
      return Image.asset(lang.assetIcon!, height: 24.h, width: 24.w);
    }
    return SizedBox(
      height: 24.h,
      width: 24.w,
      child: Center(
        child: Text(lang.emojiFlag ?? '🏳️', style: TextStyle(fontSize: 20.sp)),
      ),
    );
  }

  void _openLanguagePicker() {
    NavigationService.navigateTo(AppRoutes.chooseLanguageView).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final phoneNumber = context.read<AuthCubit>().state.phoneNumber;
    if (phoneNumber.isNotEmpty && phoneController.text != phoneNumber) {
      phoneController.text = phoneNumber;
    }
  }

  @override
  void dispose() {
    phoneController.dispose();
    phoneFocusNode.removeListener(_updateKeyboardVisibility);
    phoneFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    UserRole userRole = UserRole.fromString(
      PreferencesManager.getString("userRole") ?? UserRole.tenant.name,
    );

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SingleChildScrollView(
                child:
                    userRole == UserRole.realtor
                        ? _realtorLogin()
                        : _normalLogin(),
              ),
            ),
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: BlocBuilder<AuthCubit, AuthState>(
                builder: (context, state) {
                  return KeyboardToolbar(
                    focusNodes: [phoneFocusNode],
                    doneLabel: AppLocalizations.of(context).continueButton,
                    onDone: () {
                      _continue(state.isButtonEnabled, state.isLoading);
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  void _continue(bool isActive, bool isLoading) async {
    if (isActive && !isLoading) {
      FocusScope.of(context).unfocus();
      final cubit = context.read<AuthCubit>();
      cubit
        ..setPhoneNumber(phoneController.text)
        ..setIsFromScheduleTour(widget.args?['isFromScheduleTour'] == true);

      final result = await cubit.sendOtpApiCall(type: 'phone');
      if (result.success) {
        final st = cubit.state;
        NavigationService.navigateTo(
          AppRoutes.otpView,
          arguments: {
            'phoneNumber': st.phoneNumber,
            'countryCode': st.countryCode,
            'email': '',
            'comingFrom': AuthType.loginWithMobile.name,
          },
        );
      }
    }
  }

  Widget _realtorLogin() {
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight:
            MediaQuery.of(context).size.height -
            MediaQuery.of(context).padding.top,
      ),
      child: IntrinsicHeight(
        child: Column(
          children: [
            if (widget.args?['isFromScheduleTour'] == true)
              Align(
                alignment: Alignment.centerLeft,
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop(false);
                  },
                  child: SizedBox(
                    child: SvgIcon(
                      assetPath: ImagePath.backThemeIcon,
                      width: 40.w,
                      height: 40.h,
                    ),
                    // >>>>>>> staging_development
                  ),
                ),
              ),
            20.verticalSpace,
            if (widget.args?['isFromScheduleTour'] != true)
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap:
                      () => NavigationService.navigateToAndRemoveAll(
                        AppRoutes.bottomNavigationBarView,
                      ),
                  child: AppUnderlinedText(
                    text: AppLocalizations.of(context).skip,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                      isUnderline: true,
                    ),
                    underlineThickness: 0.7,
                    underlineColor: AppColors.primaryText,
                  ),
                ),
              ),
            24.verticalSpace,
            SvgIcon(assetPath: ImagePath.logoIcon, width: 60.w, height: 60.h),
            22.verticalSpace,
            RichText(
              text: TextSpan(
                text: AppLocalizations.of(context).authSignInTo,
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: 'Revun',
                    style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                    children: [],
                  ),
                ],
              ),
            ),
            40.verticalSpace,
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                AppLocalizations.of(context).authPhoneNumberLabel,
                style: AppTextStyleSU.regular16(
                  AppColors.secondaryText,
                ).copyWith(letterSpacing: .32),
              ),
            ),
            4.verticalSpace,
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    return IntlPhoneField(
                      pickerDialogStyle: PickerDialogStyle(
                        backgroundColor: AppColors.textWhiteColor,
                        countryCodeStyle: AppTextStyleSU.regular16(
                          AppColors.primaryText,
                        ),
                        countryNameStyle: AppTextStyleSU.regular16(
                          AppColors.primaryText,
                        ),
                        listTileDivider: Container(),
                        listTilePadding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        searchFieldCursorColor: AppColors.primaryColor,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        searchFieldInputDecoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: AppColors.fieldBorderColor,
                            ),
                          ),
                          hintText: AppLocalizations.of(context).search,
                          hintStyle: AppTextStyleSU.regular18(
                            AppColors.primaryText.withOpacity(.3),
                          ),
                          prefixIcon: Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              bottom: 2,
                            ),
                            child: SvgIcon(
                              assetPath: ImagePath.searchGreyIcon,
                              height: 16.h,
                              width: 16.w,
                            ),
                          ),
                          prefixIconConstraints: BoxConstraints(
                            maxWidth: 42,
                            minWidth: 38,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: AppColors.fieldBorderColor,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: AppColors.fieldBorderColor,
                            ),
                          ),
                        ),
                      ),
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      controller: phoneController,
                      focusNode: phoneFocusNode,
                      inputFormatters: [phoneMaskFormatter],
                      disableLengthCheck: true,
                      showDropdownIcon: false,
                      flagsButtonPadding: EdgeInsets.only(left: 8.w),
                      dropdownTextStyle: AppTextStyleSU.regular18(
                        AppColors.primaryText,
                      ),
                      dropdownDecoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      onCountryChanged: (country) {
                        final rawNumber =
                            phoneMaskFormatter
                                .getUnmaskedText(); // removes mask
                        final isValid = constants.isValidPhoneNumber(rawNumber);
                        final isTenDigits = rawNumber.length == 10;
                        // Prevent duplicate countryCode display
                        if (rawNumber.isEmpty) {
                          phoneController.clear();
                        }

                        print('isValid--$isValid');

                        context.read<AuthCubit>().onPhoneChanged(
                          countryCode: '+${country.dialCode}',
                          countryISOCode: country.code,
                          phoneController.text,
                          isButtonEnabled:
                              isTenDigits && isValid, // or keep previous state
                          showError:
                              isTenDigits && !isValid
                                  ? AppLocalizations.of(
                                    context,
                                  ).authInvalidMobileNumber
                                  : null,
                        );
                      },
                      initialCountryCode: 'CA',
                      onChanged: (phone) {
                        final rawNumber =
                            phoneMaskFormatter
                                .getUnmaskedText(); // removes mask
                        final isValid = constants.isValidPhoneNumber(rawNumber);
                        final isTenDigits = rawNumber.length == 10;
                        // Prevent duplicate countryCode display
                        if (rawNumber.isEmpty) {
                          phoneController.clear();
                        }

                        print('isValid--$isValid');
                        context.read<AuthCubit>().onPhoneChanged(
                          countryCode: phone.countryCode,
                          countryISOCode: phone.countryISOCode,
                          phone.number,
                          isButtonEnabled: isTenDigits && isValid,
                          showError:
                              isTenDigits && !isValid
                                  ? AppLocalizations.of(
                                    context,
                                  ).authInvalidMobileNumber
                                  : null,
                        );
                      },
                      decoration: InputDecoration(
                        filled: true,
                        fillColor:
                            state.phoneErrorText != null
                                ? AppColors.errorTextColor.withValues(
                                  alpha: 0.05,
                                )
                                : AppColors.textWhiteColor,
                        errorText: state.phoneErrorText,
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppColors.errorTextColor,
                            width: 1.5,
                          ),
                        ),
                        hintText: '(XXX) XXX-XXXX',
                        hintStyle: AppTextStyleSU.regular16(
                          AppColors.lightText,
                        ),
                        // Your custom style
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 0,
                          vertical: 0,
                        ),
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
                            color: AppColors.backButtonBorderColor,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppColors.lightText,
                            width: 1.5,
                          ),
                        ),
                      ),
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                      validator: (value) {
                        return null;
                      },
                    );
                  },
                ),
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    return Column(
                      children: [
                        4.verticalSpace,
                        if (state.phoneErrorText == null)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              AppLocalizations.of(
                                context,
                              ).authPhoneConfirmHelper,
                              textAlign: TextAlign.start,
                              style: AppTextStyleSU.regular14(
                                AppColors.subTextColor,
                              ).copyWith(letterSpacing: .38),
                            ),
                          ),
                      ],
                    );
                  },
                ),

                32.verticalSpace,
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    return SizedBox(
                      width: double.infinity,
                      height: 50.h,
                      child: AppCommonButton(
                        text: AppLocalizations.of(context).continueButton,
                        elevation: 0,
                        onPressed: () {
                          _continue(state.isButtonEnabled, state.isLoading);
                        },
                        isDisabled: !state.isButtonEnabled,
                        backgroundColor: AppColors.newPrimaryColor,
                        disabledBackgroundColor: AppColors.disableButtonColor,
                        borderRadius: BorderRadius.circular(16),
                        borderColor: AppColors.lightGrayBorderColor,
                        isLoading: state.isLoading,
                        // child:
                        //     state.isLoading
                        //         ? SizedBox(
                        //           width: 24,
                        //           height: 24,
                        //           child: CircularProgressIndicator(
                        //             color: AppColors.textWhiteColor,
                        //             strokeWidth: 2,
                        //           ),
                        //         )
                        //         : Text(
                        //           'Continue',
                        //           style: AppTextStyleSU.semiBold18(
                        //             AppColors.textWhiteColor,
                        //           ),
                        //         ),
                      ),
                    );
                  },
                ),
                32.verticalSpace,
                Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: AppColors.backButtonBorderColor,
                        thickness: 1,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        AppLocalizations.of(context).authOrDivider,
                        style: AppTextStyleSU.regular12(AppColors.subTextColor),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        color: AppColors.backButtonBorderColor,
                        thickness: 1,
                      ),
                    ),
                  ],
                ),
                32.verticalSpace,
                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: AppCommonButton(
                    text: AppLocalizations.of(context).authSignUpWithResume,
                    elevation: 0,
                    onPressed: () async {
                      NavigationService.navigateTo(AppRoutes.signUpWithResume);
                    },
                    backgroundColor: AppColors.newPrimaryColor,
                    disabledBackgroundColor: AppColors.disableButtonColor,
                    borderRadius: BorderRadius.circular(16),
                    borderColor: AppColors.lightGrayBorderColor,
                    isLoading: false,
                  ),
                ),

                32.verticalSpace,
                Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: AppColors.backButtonBorderColor,
                        thickness: 1,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        AppLocalizations.of(context).authOrDivider,
                        style: AppTextStyleSU.regular12(AppColors.subTextColor),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        color: AppColors.backButtonBorderColor,
                        thickness: 1,
                      ),
                    ),
                  ],
                ),
                32.verticalSpace,
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: () async {
                              if (state.isLoading) return;
                              context.read<AuthCubit>().updateSocialIndex(0);
                              context.read<AuthCubit>().setLoading(true);
                              try {
                                final authService = SocialAuthService();
                                final result =
                                    await authService.signInWithGoogle();
                                if (result != null) {
                                  await apiCalls(
                                    result,
                                    authService,
                                    AuthProviderType.google.name,
                                  );
                                } else {
                                  context.read<AuthCubit>().setLoading(false);
                                }
                              } catch (_) {
                                context.read<AuthCubit>().setLoading(false);
                              }
                            },
                            child: SizedBox(
                              child: SvgIcon(
                                assetPath: ImagePath.googleIcon,
                                width: 50.w,
                                height: 50.w,
                              ),
                            ),
                          ),
                          20.horizontalSpace,
                          GestureDetector(
                            onTap: () async {
                              if (state.isLoading) return;
                              context.read<AuthCubit>().updateSocialIndex(1);
                              context.read<AuthCubit>().setLoading(true);
                              try {
                                final authService = SocialAuthService();
                                final result =
                                    await authService.signInWithApple();
                                if (result != null) {
                                  await apiCalls(
                                    result,
                                    authService,
                                    AuthProviderType.apple.name,
                                  );
                                } else {
                                  context.read<AuthCubit>().setLoading(false);
                                }
                              } catch (_) {
                                context.read<AuthCubit>().setLoading(false);
                              }
                            },
                            child: SizedBox(
                              child: SvgIcon(
                                assetPath: ImagePath.appleIcon,
                                width: 50.w,
                                height: 50.w,
                              ),
                            ),
                          ),
                          20.horizontalSpace,
                          GestureDetector(
                            onTap: () async {
                              if (state.isLoading) return;
                              context.read<AuthCubit>().updateSocialIndex(2);
                              if (Platform.isIOS) {
                                showDialog(
                                  context: NavigationService.context,
                                  builder:
                                      (_) => AlertDialog(
                                        contentTextStyle:
                                            AppTextStyleSU.regular14(
                                              AppColors.primaryText,
                                            ),
                                        title: Text(
                                          AppLocalizations.of(
                                            context,
                                          ).authFacebookSigninTitle,
                                        ),
                                        content: Text(
                                          AppLocalizations.of(
                                            context,
                                          ).authFacebookSigninMessage,
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed:
                                                () => NavigationService.goBack,
                                            child: Text(
                                              AppLocalizations.of(context).ok,
                                            ),
                                          ),
                                        ],
                                      ),
                                );
                                return;
                              }
                              if (state.isLoading) return;
                              context.read<AuthCubit>().setLoading(true);
                              try {
                                final authService = SocialAuthService();
                                final result =
                                    await authService.signInWithFacebook();
                                if (result != null) {
                                  await apiCalls(
                                    result,
                                    authService,
                                    AuthProviderType.facebook.name,
                                  );
                                } else {
                                  context.read<AuthCubit>().setLoading(false);
                                }
                              } catch (_) {
                                context.read<AuthCubit>().setLoading(false);
                              }
                            },
                            child: SizedBox(
                              child: SvgIcon(
                                assetPath: ImagePath.facebookIcon,
                                width: 50.w,
                                height: 50.w,
                              ),
                            ),
                          ),
                          20.horizontalSpace,
                          GestureDetector(
                            onTap: () {
                              print(
                                'email icon clicked -- ${AuthType.loginWithEmail.name.toString()}',
                              );
                              context.read<AuthCubit>().updateSocialIndex(3);
                              NavigationService.navigateTo(
                                AppRoutes.loginWithEmailView,
                                // arguments: false
                                arguments: {
                                  'comingFrom':
                                      AuthType.loginWithEmail.name.toString(),
                                  'email': '',
                                },
                              );
                            },
                            child: SizedBox(
                              child: SvgIcon(
                                assetPath: ImagePath.emailIcon,
                                width: 50.w,
                                height: 50.w,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
            24.verticalSpace,
            _languageChip(),
            42.verticalSpace,
          ],
        ),
      ),
    );
  }

  Widget _languageChip() {
    final lang = _currentLanguage();
    return InkWell(
      onTap: _openLanguagePicker,
      child: Container(
        height: 40.h,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: AppColors.fieldBorderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _languageFlag(lang),
            8.horizontalSpace,
            Text(
              lang.name,
              style: AppTextStyleSU.regular16(AppColors.primaryText),
            ),
          ],
        ),
      ),
    );
  }

  Widget _normalLogin() {
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight:
            MediaQuery.of(context).size.height -
            MediaQuery.of(context).padding.top,
      ),
      child: IntrinsicHeight(
        child: Column(
          children: [
            if (widget.args?['isFromScheduleTour'] == true)
              Align(
                alignment: Alignment.centerLeft,
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop(false);
                  },
                  child: SizedBox(
                    child: SvgIcon(
                      assetPath: ImagePath.backThemeIcon,
                      width: 40.w,
                      height: 40.h,
                    ),
                    // >>>>>>> staging_development
                  ),
                ),
              ),
            28.verticalSpace,
            if (widget.args?['isFromScheduleTour'] != true)
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap:
                      () => NavigationService.navigateToAndRemoveAll(
                        AppRoutes.bottomNavigationBarView,
                      ),
                  child: AppUnderlinedText(
                    text: AppLocalizations.of(context).skip,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                      isUnderline: true,
                    ),
                    underlineThickness: 0.7,
                    underlineColor: AppColors.primaryText,
                  ),
                ),
              ),
            33.verticalSpace,
            SvgIcon(assetPath: ImagePath.logoIcon, width: 60.w, height: 60.h),
            22.verticalSpace,
            RichText(
              text: TextSpan(
                text: AppLocalizations.of(context).authSignInTo,
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: 'Revun',
                    style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                    children: [],
                  ),
                ],
              ),
            ),
            63.verticalSpace,
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                AppLocalizations.of(context).authPhoneNumberLabel,
                style: AppTextStyleSU.regular16(
                  AppColors.secondaryText,
                ).copyWith(letterSpacing: .32),
              ),
            ),
            4.verticalSpace,
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    return IntlPhoneField(
                      pickerDialogStyle: PickerDialogStyle(
                        backgroundColor: AppColors.textWhiteColor,
                        countryCodeStyle: AppTextStyleSU.regular16(
                          AppColors.primaryText,
                        ),
                        countryNameStyle: AppTextStyleSU.regular16(
                          AppColors.primaryText,
                        ),
                        listTileDivider: Container(),
                        listTilePadding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        searchFieldCursorColor: AppColors.primaryColor,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        searchFieldInputDecoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: AppColors.fieldBorderColor,
                            ),
                          ),
                          hintText: AppLocalizations.of(context).search,
                          hintStyle: AppTextStyleSU.regular18(
                            AppColors.primaryText.withOpacity(.3),
                          ),
                          prefixIcon: Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              bottom: 2,
                            ),
                            child: SvgIcon(
                              assetPath: ImagePath.searchGreyIcon,
                              height: 16.h,
                              width: 16.w,
                            ),
                          ),
                          prefixIconConstraints: BoxConstraints(
                            maxWidth: 42,
                            minWidth: 38,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: AppColors.fieldBorderColor,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: AppColors.fieldBorderColor,
                            ),
                          ),
                        ),
                      ),
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      controller: phoneController,
                      focusNode: phoneFocusNode,
                      inputFormatters: [phoneMaskFormatter],
                      disableLengthCheck: true,
                      showDropdownIcon: false,
                      flagsButtonPadding: EdgeInsets.only(left: 8.w),
                      dropdownTextStyle: AppTextStyleSU.regular18(
                        AppColors.primaryText,
                      ),
                      dropdownDecoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      onCountryChanged: (country) {
                        final rawNumber =
                            phoneMaskFormatter
                                .getUnmaskedText(); // removes mask
                        final isValid = constants.isValidPhoneNumber(rawNumber);
                        final isTenDigits = rawNumber.length == 10;
                        // Prevent duplicate countryCode display
                        if (rawNumber.isEmpty) {
                          phoneController.clear();
                        }

                        print('isValid--$isValid');

                        context.read<AuthCubit>().onPhoneChanged(
                          countryCode: '+${country.dialCode}',
                          countryISOCode: country.code,
                          phoneController.text,
                          isButtonEnabled:
                              isTenDigits && isValid, // or keep previous state
                          showError:
                              isTenDigits && !isValid
                                  ? AppLocalizations.of(
                                    context,
                                  ).authInvalidMobileNumber
                                  : null,
                        );
                      },
                      initialCountryCode: 'CA',
                      onChanged: (phone) {
                        final rawNumber =
                            phoneMaskFormatter
                                .getUnmaskedText(); // removes mask
                        final isValid = constants.isValidPhoneNumber(rawNumber);
                        final isTenDigits = rawNumber.length == 10;
                        // Prevent duplicate countryCode display
                        if (rawNumber.isEmpty) {
                          phoneController.clear();
                        }

                        print('isValid--$isValid');
                        context.read<AuthCubit>().onPhoneChanged(
                          countryCode: phone.countryCode,
                          countryISOCode: phone.countryISOCode,
                          phone.number,
                          isButtonEnabled: isTenDigits && isValid,
                          showError:
                              isTenDigits && !isValid
                                  ? AppLocalizations.of(
                                    context,
                                  ).authInvalidMobileNumber
                                  : null,
                        );
                      },
                      decoration: InputDecoration(
                        filled: true,
                        fillColor:
                            state.phoneErrorText != null
                                ? AppColors.errorTextColor.withValues(
                                  alpha: 0.05,
                                )
                                : AppColors.textWhiteColor,
                        errorText: state.phoneErrorText,
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppColors.errorTextColor,
                            width: 1.5,
                          ),
                        ),
                        hintText: '(XXX) XXX-XXXX',
                        hintStyle: AppTextStyleSU.regular16(
                          AppColors.lightText,
                        ),
                        // Your custom style
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 0,
                          vertical: 0,
                        ),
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
                            color: AppColors.backButtonBorderColor,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppColors.lightText,
                            width: 1.5,
                          ),
                        ),
                      ),
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                      validator: (value) {
                        return null;
                      },
                    );
                  },
                ),
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    return Column(
                      children: [
                        4.verticalSpace,
                        if (state.phoneErrorText == null)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              AppLocalizations.of(
                                context,
                              ).authPhoneConfirmHelper,
                              textAlign: TextAlign.start,
                              style: AppTextStyleSU.regular14(
                                AppColors.lightText,
                              ).copyWith(letterSpacing: .38),
                            ),
                          ),
                      ],
                    );
                  },
                ),

                32.verticalSpace,
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    final isActive = state.isButtonEnabled;
                    return SizedBox(
                      width: double.infinity,
                      height: 50.h,
                      child: AppCommonButton(
                        text: AppLocalizations.of(context).continueButton,
                        elevation: 0,
                        onPressed: () async {
                          if (isActive && !state.isLoading) {
                            // prevent double clicks during loading
                            print('clicked');
                            FocusScope.of(context).unfocus();
                            context.read<AuthCubit>().setPhoneNumber(
                              phoneController.text,
                            );
                            final result = await context
                                .read<AuthCubit>()
                                .sendOtpApiCall(type: 'phone');
                            if (result.success) {
                              NavigationService.navigateTo(
                                AppRoutes.otpView,
                                arguments: {
                                  'phoneNumber': state.phoneNumber,
                                  'countryCode': state.countryCode,
                                  'email': '',
                                  'comingFrom': AuthType.loginWithMobile.name,
                                },
                              );
                            } else {
                              // handle failure if needed
                            }
                          }
                        },
                        isDisabled: !isActive,
                        backgroundColor: AppColors.newPrimaryColor,
                        disabledBackgroundColor: AppColors.disableButtonColor,
                        borderRadius: BorderRadius.circular(16),
                        borderColor: AppColors.lightGrayBorderColor,
                        isLoading: state.isLoading,
                      ),
                    );
                  },
                ),
                32.verticalSpace,
                Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: AppColors.backButtonBorderColor,
                        thickness: 1,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        AppLocalizations.of(context).authOrDivider,
                        style: AppTextStyleSU.regular12(AppColors.subTextColor),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        color: AppColors.backButtonBorderColor,
                        thickness: 1,
                      ),
                    ),
                  ],
                ),
                32.verticalSpace,
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: () async {
                              if (state.isLoading) return;
                              context.read<AuthCubit>().updateSocialIndex(0);
                              context.read<AuthCubit>().setLoading(true);
                              try {
                                final authService = SocialAuthService();
                                final result =
                                    await authService.signInWithGoogle();
                                if (result != null) {
                                  await apiCalls(
                                    result,
                                    authService,
                                    AuthProviderType.google.name,
                                  );
                                } else {
                                  context.read<AuthCubit>().setLoading(false);
                                }
                              } catch (_) {
                                context.read<AuthCubit>().setLoading(false);
                              }
                            },
                            child: SizedBox(
                              child: SvgIcon(
                                assetPath: ImagePath.googleIcon,
                                width: 50.w,
                                height: 50.w,
                              ),
                            ),
                          ),
                          20.horizontalSpace,
                          GestureDetector(
                            onTap: () async {
                              if (state.isLoading) return;
                              context.read<AuthCubit>().updateSocialIndex(1);
                              context.read<AuthCubit>().setLoading(true);
                              try {
                                final authService = SocialAuthService();
                                final result =
                                    await authService.signInWithApple();
                                if (result != null) {
                                  await apiCalls(
                                    result,
                                    authService,
                                    AuthProviderType.apple.name,
                                  );
                                } else {
                                  context.read<AuthCubit>().setLoading(false);
                                }
                              } catch (_) {
                                context.read<AuthCubit>().setLoading(false);
                              }
                            },
                            child: SizedBox(
                              child: SvgIcon(
                                assetPath: ImagePath.appleIcon,
                                width: 50.w,
                                height: 50.w,
                              ),
                            ),
                          ),
                          20.horizontalSpace,
                          GestureDetector(
                            onTap: () async {
                              if (state.isLoading) return;
                              context.read<AuthCubit>().updateSocialIndex(2);
                              if (Platform.isIOS) {
                                showDialog(
                                  context: NavigationService.context,
                                  builder:
                                      (_) => AlertDialog(
                                        contentTextStyle:
                                            AppTextStyleSU.regular14(
                                              AppColors.primaryText,
                                            ),
                                        title: Text(
                                          AppLocalizations.of(
                                            context,
                                          ).authFacebookSigninTitle,
                                        ),
                                        content: Text(
                                          AppLocalizations.of(
                                            context,
                                          ).authFacebookSigninMessage,
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed:
                                                () => NavigationService.goBack,
                                            child: Text(
                                              AppLocalizations.of(context).ok,
                                            ),
                                          ),
                                        ],
                                      ),
                                );
                                return;
                              }
                              if (state.isLoading) return;
                              context.read<AuthCubit>().setLoading(true);
                              try {
                                final authService = SocialAuthService();
                                final result =
                                    await authService.signInWithFacebook();
                                if (result != null) {
                                  await apiCalls(
                                    result,
                                    authService,
                                    AuthProviderType.facebook.name,
                                  );
                                } else {
                                  context.read<AuthCubit>().setLoading(false);
                                }
                              } catch (_) {
                                context.read<AuthCubit>().setLoading(false);
                              }
                            },
                            child: SizedBox(
                              child: SvgIcon(
                                assetPath: ImagePath.facebookIcon,
                                width: 50.w,
                                height: 50.w,
                              ),
                            ),
                          ),
                          20.horizontalSpace,
                          GestureDetector(
                            onTap: () {
                              print(
                                'email icon clicked -- ${AuthType.loginWithEmail.name.toString()}',
                              );
                              context.read<AuthCubit>().updateSocialIndex(3);
                              NavigationService.navigateTo(
                                AppRoutes.loginWithEmailView,
                                // arguments: false
                                arguments: {
                                  'comingFrom':
                                      AuthType.loginWithEmail.name.toString(),
                                  'email': '',
                                },
                              );
                            },
                            child: SizedBox(
                              child: SvgIcon(
                                assetPath: ImagePath.emailIcon,
                                width: 50.w,
                                height: 50.w,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
            32.verticalSpace,
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(bottom: 10.0.h),
                child: GestureDetector(
                  onTap: () {
                    NavigationService.navigateTo(AppRoutes.signUpEmail);
                  },
                  child: Text.rich(
                    TextSpan(
                      text: AppLocalizations.of(context).authDontHaveAccount,
                      style: AppTextStyleSU.regular16(
                        AppColors.secondaryText,
                        textHeight: 1.20,
                      ).copyWith(letterSpacing: .32),
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(context).authSignUp,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.newPrimaryColor,
                            textHeight: 1.20,
                          ).copyWith(letterSpacing: .32),
                        ),
                      ],
                    ),
                    style: AppTextStyleSU.regular12(AppColors.primaryText),
                  ),
                ),
              ),
            ),
            32.verticalSpace,
            Spacer(),
            _languageChip(),
            42.verticalSpace,
          ],
        ),
      ),
    );
  }

  Future<void> apiCalls(
    SocialAuthResult result,
    SocialAuthService authService,
    String provider,
  ) async {
    final userCredential = result.userCredential;
    print('User email: ${userCredential.user!.email}');
    print('Display name: ${userCredential.user!.displayName}');
    await authService.requestNotificationPermission();
    final fcmToken = await authService.getFCMToken();
    print('fcmToken: $fcmToken');

    final model = SignUpModel(
      firstName: userCredential.user?.displayName,
      email: userCredential.user?.email,
      authType: AuthType.googleSignup.name,
      deviceToken: fcmToken,
    );

    context.read<AuthCubit>().onEmailChanged(userCredential.user?.email ?? '');
    context.read<AuthCubit>().setSocialData(
      userCredential.user?.email ?? '',
      provider,
      userCredential.user!.uid,
      userCredential.user?.displayName ?? '',
    );

    context.read<AuthCubit>().setSignUpModel(model);

    await context.read<AuthCubit>().socialLoginApiCall(
      context,
      idToken: result.idToken,
      accessToken: result.accessToken,
    );
  }
}
