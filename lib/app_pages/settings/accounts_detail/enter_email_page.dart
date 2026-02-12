import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class EnterEmailPage extends StatefulWidget {
  const EnterEmailPage({super.key});

  @override
  State<EnterEmailPage> createState() => _EnterEmailPageState();
}

class _EnterEmailPageState extends State<EnterEmailPage> {
  final TextEditingController emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Enter Email"),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            16.verticalSpace,
            Text(
              "New Email",
              style: AppTextStyleSU.regular14(AppColors.subTextColor2),
            ),
            8.verticalSpace,
            TextField(
              controller: emailController,
              maxLines: 1,
              decoration: InputDecoration(
                // hintText: 'Add more details (optional)',
                // hintStyle: AppTextStyleSU.regular18(
                //   AppColors.buttonDisabledColor,
                // ),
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
            Spacer(),
            Padding(
              padding: EdgeInsets.fromLTRB(0, 12, 0, 24),
              child: AppCommonButtonContainer(
                text: "Verify",
                onPressed: () {
                  if (emailController.text.isEmpty) {
                    // showToast(context, "Please enter your email");
                  } else {
                    // Navigator.push(
                    //   context,
                    //   MaterialPageRoute(builder: (_) =>  CommonOtpPage(email: emailController.text,  comingFrom: 'enter_email')),
                    // );
                  }
                  // Navigator.push(
                  //   context,
                  //   MaterialPageRoute(builder: (_) =>  CommonOtpPage(email: emailController.text,  comingFrom: 'enter_email')),
                  // );
                },
                height: 50.h,
                borderRadius: BorderRadius.circular(16.r),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
