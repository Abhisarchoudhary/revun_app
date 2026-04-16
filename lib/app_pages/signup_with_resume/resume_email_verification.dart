import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/app_textfield.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/keyboard_toolbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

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
    _emailController = TextEditingController(text: widget.email);
    _isEmailFilled.value = widget.email.trim().isNotEmpty;
    _emailController.addListener(_onEmailChanged);
    _emailFocusNode.addListener(_updateKeyboardVisibility);
  }

  void _onEmailChanged() {
    _isEmailFilled.value = _emailController.text.trim().isNotEmpty;
  }

  void _submitEmail() {
    if (!_isEmailFilled.value) {
      FocusManager.instance.primaryFocus?.unfocus();
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.pushNamed(
      context,
      AppRoutes.resumeEmailOtp,
      arguments: {'email': _emailController.text.trim()},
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
                        'Email verification',
                        style: AppTextStyleSU.semiBold24(
                          AppColors.primaryColor,
                        ),
                      ),
                      32.verticalSpace,
                      Text(
                        'Email',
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
                        hintText: 'Enter your email',
                        borderColor: AppColors.fieldBorderColor,
                        focusedColor: AppColors.fieldBorderColor,
                        borderRadius: 8.r,
                      ),
                      12.verticalSpace,
                      Text(
                        "You'll need to confirm this email later",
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
                doneLabel: 'Done',
              )
            else
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
                child: ValueListenableBuilder<bool>(
                  valueListenable: _isEmailFilled,
                  builder: (_, isEnabled, __) {
                    return AppCommonButton(
                      width: double.infinity,
                      height: 50.h,
                      text: 'Verify',
                      onPressed: () {
                        if (!isEnabled) return;
                        Navigator.pushNamed(
                          context,
                          AppRoutes.resumeEmailOtp,
                          arguments: {
                            'email': _emailController.text.trim(),
                          },
                        );
                      },
                      backgroundColor:
                          isEnabled
                              ? AppColors.newPrimaryColor
                              : AppColors.disableButtonColor,
                      borderColor:
                          isEnabled
                              ? AppColors.newPrimaryColor
                              : AppColors.disableButtonColor,
                      borderRadius: BorderRadius.circular(16.r),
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
