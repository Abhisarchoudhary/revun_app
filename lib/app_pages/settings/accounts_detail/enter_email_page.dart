import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/settings/accounts_detail/common_otp_page.dart';
import 'package:revun/app_pages/settings/accounts_detail/cubit/account_detail_cubit.dart';
import 'package:revun/app_pages/settings/accounts_detail/cubit/account_detail_state.dart';
import 'package:revun/app_pages/settings/accounts_detail/otp_context.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class EnterEmailPage extends StatefulWidget {
  const EnterEmailPage({super.key});

  @override
  State<EnterEmailPage> createState() => _EnterEmailPageState();
}

class _EnterEmailPageState extends State<EnterEmailPage> {
  final TextEditingController emailController = TextEditingController();
  final FocusNode _emailFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    _emailFocusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    final hasFocus = _emailFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    _emailFocusNode.removeListener(_onFocusChanged);
    _emailFocusNode.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<void> _handleVerify() async {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      ShowAppMessage.showToast(
          AppLocalizations.of(context).enterEmailPleaseEnterEmail,
          type: ToastType.error);
      return;
    }
    final success = await context
        .read<AccountDetailCubit>()
        .sendChangeEmailOtp(email);
    if (success) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: context.read<AccountDetailCubit>(),
            child: CommonOtpPage(
              phoneNumber: '',
              email: email,
              countryCode: '',
              comingFrom: OtpContext.changeEmail.name,
              countryISOCode: '',
            ),
          ),
        ),
      );
    } else if (mounted) {
      final message = context.read<AccountDetailCubit>().state.otpMessage ??
          AppLocalizations.of(context).enterEmailFailedToSendOtp;
      if (message.isNotEmpty) {
        ShowAppMessage.showToast(message, type: ToastType.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(title: AppLocalizations.of(context).enterEmailTitle),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: BlocBuilder<AccountDetailCubit, AccountDetailState>(
              buildWhen: (prev, curr) =>
                  prev.isSendOtpLoading != curr.isSendOtpLoading ||
                  prev.otpMessage != curr.otpMessage,
              builder: (context, state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    16.verticalSpace,
                    Text(
                      AppLocalizations.of(context).enterEmailNewEmail,
                      style: AppTextStyleSU.regular14(AppColors.subTextColor2),
                    ),
                    8.verticalSpace,
                    TextField(
                      controller: emailController,
                      focusNode: _emailFocusNode,
                      maxLines: 1,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _handleVerify(),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.backButtonBorderColor,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.backButtonBorderColor,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.primaryColor),
                        ),
                        contentPadding: const EdgeInsets.all(16),
                      ),
                    ),
                    const Spacer(),
                    Padding(
                      padding: EdgeInsets.fromLTRB(0, 12, 0, 24),
                      child: AppCommonButtonContainer(
                        text: AppLocalizations.of(context).enterEmailVerify,
                        onPressed: _handleVerify,
                        isDisabled: state.isSendOtpLoading,
                        isLoading: state.isSendOtpLoading,
                        height: 50.h,
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(
                focusNodes: [_emailFocusNode],
                onDone: _handleVerify,
              ),
            ),
        ],
      ),
    );
  }
}
