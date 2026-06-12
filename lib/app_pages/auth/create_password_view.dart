import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

import '../../common_widget/app_common_button.dart';
import '../../common_widget/app_textfield.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_textstyle_su.dart';
import '../../utils/image_path.dart';
import 'cubit/auth_cubit.dart';
import 'cubit/auth_state.dart';

class CreatePasswordView extends StatefulWidget {
  CreatePasswordView({super.key});

  @override
  State<CreatePasswordView> createState() => _CreatePasswordViewState();
}

class _CreatePasswordViewState extends State<CreatePasswordView> {
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final FocusNode passwordFocusNode = FocusNode();
  final FocusNode confirmPasswordFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    passwordFocusNode.addListener(_updateKeyboardVisibility);
    confirmPasswordFocusNode.addListener(_updateKeyboardVisibility);
  }

  void _updateKeyboardVisibility() {
    final hasFocus =
        passwordFocusNode.hasFocus || confirmPasswordFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    passwordFocusNode.removeListener(_updateKeyboardVisibility);
    confirmPasswordFocusNode.removeListener(_updateKeyboardVisibility);
    passwordFocusNode.dispose();
    confirmPasswordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {


    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40,
        titleText: '',
      ),
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top,
            ),
            child: IntrinsicHeight(
              child: BlocBuilder<AuthCubit, AuthState>(
                builder: (context, state) {
                  final cubit = context.read<AuthCubit>();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      24.verticalSpace,
                      RichText(text: TextSpan(children: [
                        TextSpan(text: AppLocalizations.of(context).authCreateNew, style: AppTextStyleSU.semiBold24(AppColors.primaryText)),
                        TextSpan(text: AppLocalizations.of(context).authPassword, style: AppTextStyleSU.semiBold24(AppColors.blueSegment)),
                      ],
                      ),
                      ),
                      32.verticalSpace,
                      Text(AppLocalizations.of(context).authNewPassword,style: AppTextStyleSU.regular16(AppColors.secondaryText),),
                      8.verticalSpace,
                      SizedBox(
                        height: 50.h,
                        child: AppTextField(
                          controller: passwordController,
                          focusNode: passwordFocusNode,
                          textInputAction: TextInputAction.next,
                          onSubmitted: (_) {
                            FocusScope.of(
                              context,
                            ).requestFocus(confirmPasswordFocusNode);
                          },
                          focusedColor: AppColors.lightText,
                          hintText: '',
                          isPassword: true,
                          hintStyle: AppTextStyleSU.regular14(
                            AppColors.lightText,
                          ),
                          keyboardType: TextInputType.visiblePassword,
                          onChanged: cubit.updatePassword,
                          // errorText: state.email!.isNotEmpty && !state.isEmailValid
                          //     ? 'Enter a valid email'
                          //     : null,
                          borderColor: AppColors.backButtonBorderColor,
                        ),
                      ),
                      16.verticalSpace,

                      Wrap(
                        spacing: 0,
                        runSpacing: 8.h,
                        children: [
                          _buildValidationRow(
                            AppLocalizations.of(context).authPasswordRuleLength,
                            state.hasValidLength,
                            state.password.isNotEmpty,
                          ),
                          _buildValidationRow(
                            AppLocalizations.of(context).authPasswordRuleNumber,
                            state.hasNumber,
                            state.password.isNotEmpty,
                          ),
                          _buildValidationRow(
                            AppLocalizations.of(context).authPasswordRuleUppercase,
                            state.hasUppercase,
                            state.password.isNotEmpty,
                          ),
                          _buildValidationRow(
                            AppLocalizations.of(context).authPasswordRuleSpecialChar,
                            state.hasSpecialCharacter,
                            state.password.isNotEmpty,
                          ),
                          _buildValidationRow(
                            AppLocalizations.of(context).authPasswordRuleNoSpace,
                            state.hasNoSpace,
                            state.password.isNotEmpty,
                          ),
                          _buildValidationRow(
                            AppLocalizations.of(context).authPasswordRuleLowercase,
                            state.hasLowercase,
                            state.password.isNotEmpty,
                          ),
                        ],
                      ),

                      32.verticalSpace,
                      Text(AppLocalizations.of(context).authConfirmPassword,style: AppTextStyleSU.regular16(AppColors.secondaryText),),
                      8.verticalSpace,
                      SizedBox(
                        height: 50.h,
                        child: AppTextField(
                          controller: confirmPasswordController,
                          focusNode: confirmPasswordFocusNode,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) {
                            FocusScope.of(context).unfocus();
                          },
                          focusedColor: AppColors.lightText,
                          // controller: wishListNameController,
                          hintText: '',
                          isPassword: true,
                          hintStyle: AppTextStyleSU.regular14(
                            AppColors.lightText,
                          ),
                          keyboardType: TextInputType.visiblePassword,
                          onChanged: cubit.updateConfirmPassword,
                          // errorText: state.email!.isNotEmpty && !state.isEmailValid
                          //     ? 'Enter a valid email'
                          //     : null,
                          borderColor: AppColors.backButtonBorderColor,
                        ),
                      ),

                      Visibility(
                        visible: state.showMismatchError,
                        child: Text(
                          AppLocalizations.of(context).authPasswordsDoNotMatch,
                          textAlign: TextAlign.left,
                          style: AppTextStyleSU.regular14(
                            AppColors.errorTextColor,
                            textHeight: 1.40
                          ).copyWith(letterSpacing: .38),
                        ),
                      ),
                      40.verticalSpace,

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: AppCommonButton(
                          text: AppLocalizations.of(context).authConfirm,
                          isLoading: state.isLoading,
                          onPressed: () async {
                            print('----');
                            if (state.isValid && state.isMatch) {
                              print('clicked email-- ${state.email!}');
                              context.read<AuthCubit>().setPasswords(passwordController.text,
                                  confirmPasswordController.text,state.email!);
                              await context.read<AuthCubit>().createPasswordApiCall();
                            }
                          },
                          isDisabled: !(state.isValid && state.isMatch),
                          // backgroundColor:
                          //     (state.isValid && state.isMatch)
                          //         ? AppColors.primaryColor
                          //         : AppColors.lightGrayBorderColor,
                          // disabledBackgroundColor:
                          //     AppColors.lightGrayBorderColor,
                          borderRadius: BorderRadius.circular(16),
                          borderColor: AppColors.lightGrayBorderColor,
                        ),
                      ),
                      24.verticalSpace,
                    ],
                  );
                },
              ),
            ),
          ),
        ),
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(
                focusNodes: [passwordFocusNode, confirmPasswordFocusNode],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildValidationRow(String label, bool isValid, bool hasTyped) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTextStyleSU.regular13(
            isValid ? AppColors.verifyColor : hasTyped ? AppColors.errorColor : AppColors.lightText,
          ),
        ),
        4.horizontalSpace,
        Visibility(
          visible: hasTyped,
          child: Icon(
            isValid ? Icons.check : Icons.error_outline,
            color: isValid ? Colors.green : Colors.red,
            size: 16,
          ),
        ),
        12.horizontalSpace,
      ],
    );
  }
}
