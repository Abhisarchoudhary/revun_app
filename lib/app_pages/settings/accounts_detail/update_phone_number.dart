import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:rypm_app/app_pages/auth/cubit/auth_cubit.dart';
import 'package:rypm_app/app_pages/auth/cubit/auth_state.dart';
import 'package:rypm_app/app_pages/settings/accounts_detail/common_otp_page.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart' as constants;
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class UpdatePhoneNumber extends StatefulWidget {
  const UpdatePhoneNumber({super.key});

  @override
  State<UpdatePhoneNumber> createState() => _UpdatePhoneNumberState();
}

class _UpdatePhoneNumberState extends State<UpdatePhoneNumber> {
  final TextEditingController phoneController = TextEditingController();

  final phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(###) ### - ####',
    filter: {"#": RegExp(r'[0-9]')},
  );
  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: 'Update Phone Number'),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 30.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Update Phone Number',
              style: AppTextStyleSU.regular16(AppColors.subTextColor2),
            ),
            16.verticalSpace,
            BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IntlPhoneField(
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
                          hintText: 'Search',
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
                                  ? 'Invalid mobile number. Try Again!'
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
                                  ? 'Invalid mobile number. Try Again!'
                                  : null,
                        );
                      },
                      decoration: InputDecoration(
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: Colors.red.shade400,
                            width: 1,
                          ),
                        ),
                        hintText: '(XXX) XXX-XXXX',
                        hintStyle: AppTextStyleSU.regular16(
                          AppColors.lightText,
                        ),
                        // Your custom style
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 16.h,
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
                        if (value?.number.isEmpty == true) {
                          return 'Please enter phone number';
                        }
                        return null;
                      },
                    ),
                    // Show error text if present
                    if (state.phoneErrorText != null)
                      Text(
                        state.phoneErrorText!,
                        style: AppTextStyleSU.semiBold14(
                          AppColors.errorTextColor,
                          textHeight: 1.4,
                        ).copyWith(letterSpacing: .38),
                      ),
                  ],
                );
              },
            ),
            Spacer(),
            BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                final isActive = state.isButtonEnabled;
                return SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: AppCommonButton(
                    text: 'Continue',
                    elevation: 0,
                    onPressed: () async {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => CommonOtpPage(
                                phoneNumber: state.phoneNumber,
                                email: '',
                                countryCode: state.countryCode,
                                comingFrom: AuthType.loginWithMobile.name,
                              ),
                        ),
                      );
                      // if (isActive && !state.isLoading) {
                      //   // prevent double clicks during loading
                      //   print('clicked');
                      //   FocusScope.of(context).unfocus();
                      //   context.read<AuthCubit>().setPhoneNumber(
                      //     phoneController.text,
                      //   );
                      //   final result = await context
                      //       .read<AuthCubit>()
                      //       .sendOtpApiCall(type: 'phone');
                      //   if (result.success) {
                      //     NavigationService.navigateTo(
                      //       AppRoutes.otpView,
                      //       arguments: {
                      //         'phoneNumber': state.phoneNumber,
                      //         'countryCode': state.countryCode,
                      //         'email': '',
                      //         'comingFrom': AuthType.loginWithMobile.name,
                      //       },
                      //     );
                      //   } else {
                      //     // handle failure if needed
                      //   }
                      // }
                    },
                    isDisabled: false,
                    backgroundColor: AppColors.primaryColor,
                    // isActive
                    //     ? AppColors.primaryColor
                    //     : AppColors.disableButtonColor,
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
          ],
        ),
      ),
    );
  }
}
