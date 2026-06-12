import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/auth/cubit/auth_state.dart';
import 'package:revun/app_pages/signup_with_resume/resume_parsed_data_store.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_common_dialog.dart';
import 'package:revun/common_widget/app_textfield.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class ResumeEmailVerification extends StatefulWidget {
  final String email;

  const ResumeEmailVerification({super.key, required this.email});

  @override
  State<ResumeEmailVerification> createState() =>
      _ResumeEmailVerificationState();
}

class _ResumeEmailVerificationState extends State<ResumeEmailVerification> {
  late final TextEditingController _emailController;
  final ValueNotifier<bool> _isEmailFilled = ValueNotifier(false);

  final FocusNode _emailFocusNode = FocusNode();

  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus = _emailFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void initState() {
    super.initState();
    final cubitEmail = context.read<AuthCubit>().state.email ?? '';
    final parsedEmail = ResumeParsedDataStore.data?.email ?? '';
    final initialEmail = cubitEmail.isNotEmpty
        ? cubitEmail
        : (widget.email.isNotEmpty ? widget.email : parsedEmail);
    _emailController = TextEditingController(text: initialEmail);
    _isEmailFilled.value = initialEmail.trim().isNotEmpty;
    _emailController.addListener(_onEmailChanged);
    _emailFocusNode.addListener(_updateKeyboardVisibility);
  }

  void _onEmailChanged() {
    _isEmailFilled.value = _emailController.text.trim().isNotEmpty;
  }

  Future<void> _submitEmail() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      FocusManager.instance.primaryFocus?.unfocus();
      return;
    }

    final authCubit = context.read<AuthCubit>();
    if (authCubit.state.isLoading) return;

    FocusManager.instance.primaryFocus?.unfocus();
    authCubit.onEmailChanged(email);

    final result = await authCubit.sendOtpApiCall(
      type: 'email',
      checkExists: true,
    );

    if (!mounted) return;

    if (result.success) {
      Navigator.pushNamed(
        context,
        AppRoutes.resumeEmailOtp,
        arguments: {'email': email, 'flow': 'resume'},
      );
    } else {
      _showEmailExistsDialog(email);
    }
  }

  void _showEmailExistsDialog(String email) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (_) => AppCommonDialog(
        title: AppLocalizations.of(context).signupResumeEmailAlreadyConnectedTitle,
        titleStyle: AppTextStyleSU.semiBold20(
          AppColors.primaryText,
        ).copyWith(height: 1.35),
        description: AppLocalizations.of(context).signupResumeEmailLoginInsteadPrompt,
        primaryButtonText: AppLocalizations.of(context).signupResumeGoToLogin,
        bottomText: AppLocalizations.of(context).signupResumeClose,
        bottomTextStyle: AppTextStyleSU.semiBold18(AppColors.primaryText),
        onPrimaryPressed: () {
          Navigator.of(context).pop();
          NavigationService.navigateTo(
            AppRoutes.loginWithEmailView,
            arguments: {
              'comingFrom': AuthType.loginWithEmail.name.toString(),
              'email': email,
            },
          );
        },
        isDivider: false,
        onClose: () => Navigator.of(context).pop(),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.removeListener(_onEmailChanged);
    _emailController.dispose();
    _isEmailFilled.dispose();
    _emailFocusNode.removeListener(_updateKeyboardVisibility);
    _emailFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: ""),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      20.verticalSpace,
                      Text(
                        AppLocalizations.of(context).signupResumeEmailVerificationTitle,
                        style: AppTextStyleSU.semiBold24(
                          AppColors.primaryColor,
                        ),
                      ),
                      32.verticalSpace,
                      Text(
                        AppLocalizations.of(context).signupResumeEmailLabel,
                        style: AppTextStyleSU.regular16(
                          AppColors.secondaryText,
                        ),
                      ),
                      8.verticalSpace,
                      AppTextField(
                        controller: _emailController,
                        focusNode: _emailFocusNode,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submitEmail(),
                        hintText: AppLocalizations.of(context).signupResumeEmailHint,
                        borderColor: AppColors.fieldBorderColor,
                        focusedColor: AppColors.fieldBorderColor,
                        borderRadius: 8.r,
                      ),
                      12.verticalSpace,
                      Text(
                        AppLocalizations.of(context).signupResumeConfirmEmailLaterNote,
                        style: AppTextStyleSU.regular14(
                          AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_isKeyboardVisible)
              KeyboardToolbar(
                focusNodes: [_emailFocusNode],
                onDone: _submitEmail,
                doneLabel: AppLocalizations.of(context).signupResumeDone,
              )
            else
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
                child: ValueListenableBuilder<bool>(
                  valueListenable: _isEmailFilled,
                  builder: (_, isEnabled, __) {
                    return BlocBuilder<AuthCubit, AuthState>(
                      buildWhen: (p, c) => p.isLoading != c.isLoading,
                      builder: (context, state) {
                        final bool tappable = isEnabled && !state.isLoading;
                        return AppCommonButton(
                          width: double.infinity,
                          height: 50.h,
                          text: AppLocalizations.of(context).signupResumeVerify,
                          isLoading: state.isLoading,
                          onPressed: () {
                            if (!tappable) return;
                            _submitEmail();
                          },
                          backgroundColor: isEnabled
                              ? AppColors.newPrimaryColor
                              : AppColors.disableButtonColor,
                          borderColor: isEnabled
                              ? AppColors.newPrimaryColor
                              : AppColors.disableButtonColor,
                          borderRadius: BorderRadius.circular(16.r),
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
