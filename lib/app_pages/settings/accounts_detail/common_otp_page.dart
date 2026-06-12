import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/auth/cubit/auth_state.dart';
import 'package:revun/app_pages/auth/model/request_models/signup_model.dart';
import 'package:revun/app_pages/settings/accounts_detail/cubit/account_detail_cubit.dart';
import 'package:revun/app_pages/settings/accounts_detail/cubit/account_detail_state.dart';
import 'package:revun/app_pages/settings/accounts_detail/otp_context.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_underline_text.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

class CommonOtpPage extends StatefulWidget {
  final String phoneNumber;
  final String email;
  final String countryCode;
  final String comingFrom;
  final String countryISOCode;
  const CommonOtpPage({
    super.key,
    required this.phoneNumber,
    required this.email,
    required this.countryCode,
    required this.comingFrom,
    required this.countryISOCode,
  });

  OtpContext get otpContext {
    switch (comingFrom) {
      case 'changeEmail':
        return OtpContext.changeEmail;
      case 'changePhone':
        return OtpContext.changePhone;
      case 'changeRecoveryPhone':
        return OtpContext.changeRecoveryPhone;
      case 'signupWithEmail':
        return OtpContext.signupEmail;
      default:
        return OtpContext.signupPhone;
    }
  }

  @override
  State<CommonOtpPage> createState() => _CommonOtpPageState();
}

class _CommonOtpPageState extends State<CommonOtpPage> {
  String currentOtp = '';

  @override
  void initState() {
    super.initState();
    final ctx = widget.otpContext;
    if (ctx.isAccountChange) {
      context.read<AccountDetailCubit>().setOtpButtonEnabled(false);
    } else {
      context.read<AuthCubit>().startResendOtpTimer();
      context.read<AuthCubit>().setOtpButtonEnabled(false);
    }
    _handleOtpChange('');
  }

  void _handleOtpChange(String code) {
    currentOtp = code;
    final isComplete = code.trim().length == 6;
    if (widget.otpContext.isAccountChange) {
      context.read<AccountDetailCubit>().setOtpButtonEnabled(isComplete);
    } else {
      context.read<AuthCubit>().setOtpButtonEnabled(isComplete);
    }
  }

  void _handleOtpSubmit(String code) {
    _handleOtpChange(code);
  }

  @override
  Widget build(BuildContext context) {
    final ctx = widget.otpContext;
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40,
        titleText: AppLocalizations.of(context).commonOtpEnterCode,
      ),
      resizeToAvoidBottomInset: true,
      body: ctx.isAccountChange ? _buildAccountChangeBody() : _buildAuthBody(),
    );
  }

  Widget _buildAccountChangeBody() {
    return BlocBuilder<AccountDetailCubit, AccountDetailState>(
      builder: (context, state) {
        final isActive = state.isOtpButtonEnabled;
        final otpMessage = state.otpMessage ?? '';
        final hasError = otpMessage.isNotEmpty;

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 30.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              12.verticalSpace,
              OtpTextField(
                numberOfFields: 6,
                fieldWidth: 50,
                fieldHeight: 50.h,
                textStyle: AppTextStyleSU.regular16(
                  hasError ? AppColors.errorColor : AppColors.primaryColor,
                ),
                borderColor: AppColors.fieldBorderColor,
                disabledBorderColor: AppColors.fieldBorderColor,
                enabledBorderColor:
                    hasError ? Colors.red : AppColors.newPrimaryColor,
                focusedBorderColor:
                    hasError ? AppColors.fieldBorderColor : AppColors.lightText,
                borderRadius: BorderRadius.circular(8.w),
                showFieldAsBox: true,
                keyboardType: TextInputType.number,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                onCodeChanged: _handleOtpChange,
                onSubmit: _handleOtpSubmit,
              ),
              16.verticalSpace,
              Text(
                hasError
                    ? otpMessage
                    : widget.otpContext == OtpContext.changeEmail
                    ? 'We sent 6-digit code to ${widget.email}'
                    : widget.otpContext == OtpContext.changeRecoveryPhone
                    ? AppLocalizations.of(context).commonOtpSentToRegisteredPhone
                    : 'We sent 6-digit code to ${widget.countryCode} ${widget.phoneNumber}',
                textAlign: TextAlign.left,
                style: (hasError
                        ? AppTextStyleSU.regular14(
                          AppColors.errorColor,
                          textHeight: 1.28,
                        )
                        : AppTextStyleSU.regular16(
                          AppColors.lightText,
                          textHeight: 1.28,
                        ))
                    .copyWith(letterSpacing: .32),
              ),
              22.verticalSpace,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (!state.isResendButtonEnabled)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0.r),
                      child: Row(
                        children: [
                          AppUnderlinedText(
                            text: AppLocalizations.of(context).commonOtpResendCode,
                            style: AppTextStyleSU.semiBold14(
                              AppColors.lightText,
                              isUnderline: true,
                            ),
                            underlineColor: AppColors.lightText,
                          ),
                          8.horizontalSpace,
                          Visibility(
                            visible: state.resendTimerSeconds != 0,
                            child: Text(
                              '${state.resendTimerSeconds.toString().padLeft(2, '0')} Sec ',
                              style: AppTextStyleSU.regular14(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    GestureDetector(
                      onTap: () async {
                        final cubit = context.read<AccountDetailCubit>();
                        bool success = false;
                        if (widget.otpContext == OtpContext.changeEmail) {
                          success = await cubit.resendChangeEmailOtp(
                            widget.email,
                          );
                        } else if (widget.otpContext ==
                            OtpContext.changePhone) {
                          success = await cubit.resendChangePhoneOtp();
                        } else if (widget.otpContext ==
                            OtpContext.changeRecoveryPhone) {
                          success = await cubit.resendChangeRecoveryPhoneOtp(
                            state.recoveryPhoneNumber,
                            state.recoveryCountryCode,
                            state.recoveryCountryISOCode,
                          );
                        }
                        if (mounted && !success) {
                          ShowAppMessage.showToast(
                            cubit.state.otpMessage ?? AppLocalizations.of(context).commonOtpFailedToResend,
                            type: ToastType.error,
                          );
                        }
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0.r),
                        child: Row(
                          children: [
                            AppUnderlinedText(
                              text: AppLocalizations.of(context).commonOtpResendCode,
                              style: AppTextStyleSU.semiBold14(
                                AppColors.primaryText,
                                isUnderline: true,
                              ),
                              underlineColor: AppColors.primaryText,
                            ),
                          ],
                        ),
                      ),
                    ),
                  // GestureDetector(
                  //   onTap: () => Navigator.pop(context),
                  //   child: Row(
                  //     children: [
                  //       SvgIcon(assetPath: ImagePath.editIcon, width: 14.w, height: 14.h),
                  //       8.horizontalSpace,
                  //       Text(
                  //         widget.otpContext == OtpContext.changeEmail
                  //             ? 'Edit email'
                  //             : widget.otpContext == OtpContext.changeRecoveryPhone
                  //                 ? 'Edit recovery phone number'
                  //                 : 'Edit phone number',
                  //         style: AppTextStyleSU.regular14(AppColors.primaryText),
                  //       ),
                  //     ],
                  //   ),
                  // ),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 50.h,
                child: AppCommonButton(
                  text: AppLocalizations.of(context).commonOtpVerify,
                  isLoading: state.isLoadingVerify,
                  onPressed: () async {
                    FocusScope.of(context).unfocus();
                    if (!isActive) return;
                    final cubit = context.read<AccountDetailCubit>();
                    bool success = false;
                    if (widget.otpContext == OtpContext.changeEmail) {
                      success = await cubit.verifyChangeEmailOtp(
                        currentOtp,
                        widget.email,
                      );
                    } else if (widget.otpContext == OtpContext.changePhone) {
                      success = await cubit.verifyChangePhoneOtp(
                        currentOtp,
                        widget.phoneNumber,
                        widget.countryCode,
                        widget.countryISOCode,
                      );
                    } else if (widget.otpContext ==
                        OtpContext.changeRecoveryPhone) {
                      success = await cubit.verifyChangeRecoveryPhoneOtp(
                        currentOtp,
                        widget.phoneNumber,
                        widget.countryCode,
                        widget.countryISOCode,
                      );
                    }
                    if (success && mounted) {
                      ShowAppMessage.showToast(
                        widget.otpContext == OtpContext.changeEmail
                            ? AppLocalizations.of(context).commonOtpEmailUpdatedSuccessfully
                            : widget.otpContext ==
                                OtpContext.changeRecoveryPhone
                            ? AppLocalizations.of(context).commonOtpRecoveryPhoneUpdatedSuccessfully
                            : AppLocalizations.of(context).commonOtpPhoneNumberUpdatedSuccessfully,
                      );
                      Navigator.of(context).pop(true);
                    } else if (mounted) {
                      ShowAppMessage.showToast(
                        cubit.state.otpMessage ?? AppLocalizations.of(context).commonOtpVerificationFailed,
                        type: ToastType.error,
                      );
                    }
                  },
                  isDisabled: !isActive,
                  borderRadius: BorderRadius.circular(16),
                  borderColor: AppColors.lightGrayBorderColor,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAuthBody() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 30.h),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight:
              MediaQuery.of(context).size.height -
              MediaQuery.of(context).padding.top,
        ),
        child: IntrinsicHeight(
          child: BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) {
              final isActive = state.isOtpButtonEnabled;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  12.verticalSpace,
                  OtpTextField(
                    numberOfFields: 6,
                    fieldWidth: 50,
                    fieldHeight: 50.h,
                    textStyle: AppTextStyleSU.semiBold16(
                      state.otpTextColor ?? AppColors.primaryColor,
                    ),
                    borderColor:
                        state.otpMessage.isNotEmpty
                            ? AppColors.fieldBorderColor
                            : AppColors.fieldBorderColor,
                    disabledBorderColor:
                        state.otpMessage.isNotEmpty
                            ? AppColors.lightText
                            : AppColors.fieldBorderColor,
                    enabledBorderColor:
                        state.otpMessage.isNotEmpty
                            ? Colors.red
                            : AppColors.fieldBorderColor,
                    focusedBorderColor:
                        state.otpMessage.isNotEmpty
                            ? AppColors.fieldBorderColor
                            : AppColors.lightText,
                    borderRadius: BorderRadius.circular(8.w),
                    showFieldAsBox: true,
                    keyboardType: TextInputType.number,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    onCodeChanged: _handleOtpChange,
                    onSubmit: _handleOtpSubmit,
                  ),
                  16.verticalSpace,
                  Text(
                    state.otpMessage.isNotEmpty
                        ? state.otpMessage
                        : widget.comingFrom == AuthType.signupWithEmail.name
                        ? 'We sent 6-digit code to ${widget.email}'
                        : 'We sent 6-digit code to ${widget.countryCode} ${widget.phoneNumber}',
                    textAlign: TextAlign.left,
                    style: (state.otpMessage.isNotEmpty
                            ? AppTextStyleSU.regular14(
                              AppColors.errorColor,
                              textHeight: 1.28,
                            )
                            : AppTextStyleSU.regular16(
                              AppColors.lightText,
                              textHeight: 1.28,
                            ))
                        .copyWith(letterSpacing: .32),
                  ),
                  22.verticalSpace,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (state.isSendOtpClickedMobile)
                        const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else if (!state.isResendButtonEnabled)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0.r),
                          child: Row(
                            children: [
                              AppUnderlinedText(
                                text: AppLocalizations.of(context).commonOtpResendCode,
                                style: AppTextStyleSU.semiBold14(
                                  AppColors.lightText,
                                  isUnderline: true,
                                ),
                                underlineColor: AppColors.lightText,
                              ),
                              8.horizontalSpace,
                              Visibility(
                                visible:
                                    state.resendTimerSeconds.toString() != '0',
                                child: Text(
                                  '${state.resendTimerSeconds.toString().padLeft(2, '0')} Sec ',
                                  style: AppTextStyleSU.regular14(
                                    AppColors.primaryColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        GestureDetector(
                          onTap:
                              () => context.read<AuthCubit>().resendOtp(
                                context,
                                widget.email.isNotEmpty ? 'email' : 'phone',
                                widget.email.isNotEmpty,
                              ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.0.r),
                            child: Row(
                              children: [
                                AppUnderlinedText(
                                  text: AppLocalizations.of(context).commonOtpResendCode,
                                  style: AppTextStyleSU.semiBold14(
                                    AppColors.primaryText,
                                    isUnderline: true,
                                  ),
                                  underlineColor: AppColors.primaryText,
                                ),
                                8.horizontalSpace,
                                Visibility(
                                  visible:
                                      state.resendTimerSeconds.toString() !=
                                      '0',
                                  child: Text(
                                    '${state.resendTimerSeconds.toString().padLeft(2, '0')} Sec ',
                                    style: AppTextStyleSU.regular14(
                                      AppColors.primaryColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      widget.comingFrom == AuthType.signupWithEmail.name
                          ? const SizedBox.shrink()
                          : GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Row(
                              children: [
                                SvgIcon(
                                  assetPath: ImagePath.editIcon,
                                  width: 14.w,
                                  height: 14.h,
                                ),
                                8.horizontalSpace,
                                Text(
                                  AppLocalizations.of(context).commonOtpEditPhoneNumber,
                                  style: AppTextStyleSU.regular14(
                                    AppColors.primaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                    ],
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 50.h,
                    child: AppCommonButton(
                      text: AppLocalizations.of(context).commonOtpVerify,
                      isLoading: state.isLoadingVerify,
                      onPressed: () async {
                        FocusScope.of(context).unfocus();
                        if (!isActive) return;
                        if (widget.comingFrom ==
                            AuthType.signupWithEmail.name) {
                          context.read<AuthCubit>().onEmailChanged(
                            widget.email,
                          );
                          context.read<AuthCubit>().setOtp(currentOtp);
                          final authDataResponseModel = await context
                              .read<AuthCubit>()
                              .verifyOtpApiCall('email');
                          if (authDataResponseModel != null && mounted) {
                            NavigationService.navigateTo(
                              AppRoutes.createPasswardView,
                              arguments: widget.email,
                            );
                          }
                        } else {
                          context.read<AuthCubit>().setOtpVerificationParams(
                            widget.phoneNumber,
                            currentOtp,
                            widget.countryCode,
                          );
                          final authDataResponseModel = await context
                              .read<AuthCubit>()
                              .verifyOtpApiCall('phone');
                          if (authDataResponseModel != null && mounted) {
                            if (authDataResponseModel
                                    .data
                                    ?.isOnBoardingCompleted ==
                                false) {
                              context.read<AuthCubit>().setSignUpModel(
                                SignUpModel(
                                  phoneNumber: state.phoneNumber,
                                  authType: AuthType.loginWithMobile.name,
                                  deviceToken: '',
                                  countryCode: state.countryCode,
                                  countryISOCode: state.countryISOCode,
                                ),
                              );
                              NavigationService.navigateToReplacement(
                                AppRoutes.signUpView,
                              );
                            } else {
                              if (state.isFromScheduleTour != true) {
                                NavigationService.navigateToAndRemoveAll(
                                  AppRoutes.bottomNavigationBarView,
                                );
                              } else {
                                Navigator.of(context).popUntil(
                                  (r) =>
                                      r.settings.name ==
                                      (state.openingPage ??
                                          AppRoutes.scheduleTourView),
                                );
                                if (state.openingPage ==
                                    AppRoutes.propertyDetailsView) {
                                  NavigationService.navigateTo(
                                    AppRoutes.offerMoveInSelectionView,
                                  );
                                }
                              }
                            }
                          }
                        }
                      },
                      isDisabled: !isActive,
                      borderRadius: BorderRadius.circular(16),
                      borderColor: AppColors.lightGrayBorderColor,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
