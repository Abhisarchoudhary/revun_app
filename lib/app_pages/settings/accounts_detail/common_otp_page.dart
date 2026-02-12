import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/auth/cubit/auth_cubit.dart';
import 'package:rypm_app/app_pages/auth/cubit/auth_state.dart';
import 'package:rypm_app/app_pages/auth/model/auth_data_response_model.dart';
import 'package:rypm_app/app_pages/auth/model/request_models/signup_model.dart';
import 'package:rypm_app/common_widget/app_bar_common.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/app_underline_text.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/strings.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class CommonOtpPage extends StatefulWidget {
  final String phoneNumber;
  final String email;
  final String countryCode;
  final String comingFrom;

  const CommonOtpPage({
    super.key,
    required this.phoneNumber,
    required this.email,
    required this.countryCode,
    required this.comingFrom,
  });

  @override
  State<CommonOtpPage> createState() => _CommonOtpPageState();
}

class _CommonOtpPageState extends State<CommonOtpPage> {
  String currentOtp = '';

  @override
  void initState() {
    context.read<AuthCubit>().startResendOtpTimer();
    _handleOtpChange("");
    super.initState();
  }

  void _handleOtpChange(String code) {
    final isComplete = code.trim().length == 6;
    context.read<AuthCubit>().setOtpButtonEnabled(isComplete);
    currentOtp = code;
  }

  void _handleOtpSubmit(String code) {
    final isComplete = code.trim().length == 6;
    context.read<AuthCubit>().setOtpButtonEnabled(isComplete);
    currentOtp = code;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40,
        titleText: Strings.enterCode,
      ),
      resizeToAvoidBottomInset: true,
      body: Padding(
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
                    BlocBuilder<AuthCubit, AuthState>(
                      builder: (context, state) {
                        final isActive = state.isOtpButtonEnabled;
                        // print("isActive state $isActive");
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            12.verticalSpace,
                            BlocBuilder<AuthCubit, AuthState>(
                              builder: (context, state) {
                                print(
                                  '=== OTP BlocBuilder - otpMessage: "${state.otpMessage}" ===',
                                );
                                print(
                                  '=== OTP BlocBuilder - otpMessage.isNotEmpty: ${state.otpMessage.isNotEmpty} ===',
                                );
                                return OtpTextField(
                                  numberOfFields: 6,
                                  fieldWidth: 50,
                                  fieldHeight: 50.h,
                                  textStyle: AppTextStyleSU.semiBold16(
                                    state.otpTextColor!,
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
                                          : state.otp.length == 6
                                          ? AppColors.fieldBorderColor
                                          : AppColors.fieldBorderColor,
                                  focusedBorderColor:
                                      state.otpMessage.isNotEmpty
                                          ? AppColors.fieldBorderColor
                                          : AppColors.lightText,

                                  borderRadius: BorderRadius.circular(8.w),
                                  showFieldAsBox: true,
                                  keyboardType: TextInputType.number,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  onCodeChanged: _handleOtpChange,
                                  onSubmit: _handleOtpSubmit,
                                );
                              },
                            ),
                            16.verticalSpace,
                            Text(
                              state.otpMessage.isNotEmpty
                                  ? state.otpMessage
                                  : widget.comingFrom ==
                                      AuthType.signupWithEmail.name
                                  ? 'We sent 6-digit code to ${widget.email}'
                                  : 'We sent 6-digit code to ${widget.countryCode} ${widget.phoneNumber}',
                              textAlign: TextAlign.left,
                              style:
                                  state.otpMessage.isNotEmpty
                                      ? AppTextStyleSU.regular14(
                                        AppColors.errorColor,
                                        textHeight: 1.28,
                                      ).copyWith(letterSpacing: .32)
                                      : AppTextStyleSU.regular16(
                                        AppColors.lightText,
                                        textHeight: 1.28,
                                      ).copyWith(letterSpacing: .32),
                            ),
                          ],
                        );
                      },
                    ),
                    22.verticalSpace,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        BlocBuilder<AuthCubit, AuthState>(
                          builder: (context, state) {
                            if (state.isSendOtpClickedMobile) {
                              return SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              );
                            }

                            if (!state.isResendButtonEnabled) {
                              return Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.0.r),
                                child: Row(
                                  children: [
                                    AppUnderlinedText(
                                      text: 'Resend code',
                                      style: AppTextStyleSU.semiBold14(
                                        AppColors.lightText,
                                        isUnderline: true,
                                      ),
                                      underlineColor: AppColors.lightText,
                                    ),

                                    8.horizontalSpace,
                                    Visibility(
                                      visible:
                                          state.resendTimerSeconds.toString() !=
                                          "0",
                                      child: Text(
                                        '${state.resendTimerSeconds.toString().padLeft(2, '0')} Sec ',
                                        style: AppTextStyleSU.regular14(
                                          AppColors.primaryColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return GestureDetector(
                              onTap: () {
                                context.read<AuthCubit>().resendOtp(
                                  context,
                                  widget.email.isNotEmpty ? 'email' : 'phone',
                                  widget.email.isNotEmpty ? true : false,
                                );
                              },
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.0.r),
                                child: Row(
                                  children: [
                                    AppUnderlinedText(
                                      text: 'Resend code',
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
                                          "0",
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
                            );
                          },
                        ),

                        widget.comingFrom == AuthType.signupWithEmail.name
                            ? SizedBox.shrink()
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
                                    "Edit phone number",
                                    style: AppTextStyleSU.regular14(
                                      AppColors.primaryText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                      ],
                    ),
                    Spacer(),
                    SizedBox(
                      width: double.infinity,
                      height: 50.h,
                      child: AppCommonButton(
                        text: 'Verify',
                        isLoading: state.isLoadingVerify,
                        onPressed: () async {
                          FocusScope.of(context).unfocus();
                          if (isActive) {
                            if (widget.comingFrom ==
                                AuthType.signupWithEmail.name) {
                              context.read<AuthCubit>().onEmailChanged(
                                widget.email,
                              );
                              context.read<AuthCubit>().setOtp(currentOtp);
                              AuthDataResponseModel? authDataResponseModel =
                                  await context
                                      .read<AuthCubit>()
                                      .verifyOtpApiCall('email');

                              if (authDataResponseModel != null) {
                                NavigationService.navigateTo(
                                  AppRoutes.createPasswardView,
                                  arguments: widget.email,
                                );
                              }
                            } else {
                              context
                                  .read<AuthCubit>()
                                  .setOtpVerificationParams(
                                    widget.phoneNumber,
                                    currentOtp,
                                    widget.countryCode,
                                  );
                              AuthDataResponseModel? authDataResponseModel =
                                  await context
                                      .read<AuthCubit>()
                                      .verifyOtpApiCall('phone');
                              if (authDataResponseModel != null) {
                                if (authDataResponseModel
                                        .data
                                        ?.isOnBoardingCompleted ==
                                    false) {
                                  final model = SignUpModel(
                                    phoneNumber: state.phoneNumber,
                                    authType: AuthType.loginWithMobile.name,
                                    deviceToken: '',
                                    countryCode: state.countryCode,
                                    countryISOCode: state.countryISOCode,
                                  );
                                  context.read<AuthCubit>().setSignUpModel(
                                    model,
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
                                      (route) =>
                                          route.settings.name ==
                                          (state.openingPage ??
                                              AppRoutes.scheduleTourView),
                                    );
                                    if (state.openingPage ==
                                        AppRoutes.propertyDetailsView) {
                                      NavigationService.navigateTo(
                                        AppRoutes.offerMoveInSelectionView,
                                        // AppRoutes.inviteTenantView,
                                        // arguments: true
                                      );
                                    }
                                  }
                                }
                              }
                            }
                          }
                        },
                        isDisabled: !isActive,
                        // backgroundColor:
                        //     isActive
                        //         ? AppColors.primaryColor
                        //         : AppColors.lightGrayBorderColor,
                        // disabledBackgroundColor:
                        //     AppColors.lightGrayBorderColor,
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
      ),
    );
  }
}
