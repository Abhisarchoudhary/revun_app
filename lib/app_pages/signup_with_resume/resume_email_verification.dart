import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/app_textfield.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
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

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.email);
    _isEmailFilled.value = widget.email.trim().isNotEmpty;
    _emailController.addListener(_onEmailChanged);
  }

  void _onEmailChanged() {
    _isEmailFilled.value = _emailController.text.trim().isNotEmpty;
  }

  @override
  void dispose() {
    _emailController.removeListener(_onEmailChanged);
    _emailController.dispose();
    _isEmailFilled.dispose();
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
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    20.verticalSpace,
                    Text(
                      'Email verification',
                      style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
                    ),
                    32.verticalSpace,
                    Text(
                      'Email',
                      style: AppTextStyleSU.regular16(AppColors.secondaryText),
                    ),
                    8.verticalSpace,
                    AppTextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      hintText: 'Enter your email',
                      borderColor: AppColors.fieldBorderColor,
                      focusedColor: AppColors.fieldBorderColor,
                      borderRadius: 8.r,
                    ),
                    12.verticalSpace,
                    Text(
                      "You'll need to confirm this email later",
                      style: AppTextStyleSU.regular14(AppColors.secondaryText),
                    ),
                    32.verticalSpace,
                    ValueListenableBuilder<bool>(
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
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
