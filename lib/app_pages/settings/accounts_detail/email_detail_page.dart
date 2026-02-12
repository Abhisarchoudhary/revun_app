import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/settings/accounts_detail/enter_email_page.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class EmailNotddedPage extends StatefulWidget {
  const EmailNotddedPage({super.key});

  @override
  State<EmailNotddedPage> createState() => _EmailNotddedPageState();
}

class _EmailNotddedPageState extends State<EmailNotddedPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Email"),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            16.verticalSpace,
            Text(
              'Email',
              style: AppTextStyleSU.regular18(AppColors.primaryColor),
            ),
            SizedBox(height: 8.h),
            Row(
              children: [
                Text(
                  'john@example.com',
                  style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                ),
                const Spacer(),
                // Change Button
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => EnterEmailPage()),
                    );
                  },
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Change',
                    style: AppTextStyleSU.semiBold14(AppColors.primaryColor),
                  ),
                ),
              ],
            ),

            30.verticalSpace,

            // --- SECTION 3: History ---
            Text(
              'History',
              style: AppTextStyleSU.semiBold16(AppColors.subTextColor2),
            ),
            20.verticalSpace,

            _buildHistoryItem(
              phone: 'j.doe123@email.com',
              date: '11:17 AM  12/11/2025',
            ),
            // Text(
            //   "Your email is not added",
            //   style: AppTextStyleSU.semiBold24(AppColors.primaryText),
            // ),
            // 16.verticalSpace,
            // Text(
            //   "There was no email added at the time of sign up. You can add it now and even change it later.",
            //   style: AppTextStyleSU.regular16(AppColors.subTextColor2).copyWith(height: 1.5),
            // ),
            // 30.verticalSpace,
            // Padding(
            //   padding: EdgeInsets.fromLTRB(0, 12, 0, 24),
            //   child: AppCommonOutlineButton(
            //     text: "Add email",
            //     onPressed: () {
            //       Navigator.push(
            //         context,
            //         MaterialPageRoute(builder: (_) => const EnterEmailPage()),
            //       );
            //     },
            //     height: 50.h,
            //     width: double.infinity,
            //     borderWidth: 2.0,
            //     borderColor: AppColors.outlineButtonBorderColor,
            //     textColor: AppColors.primaryText,
            //     fontStyle: AppTextStyleSU.semiBold18(AppColors.primaryText),
            //     borderRadius: BorderRadius.circular(16.r),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem({
    required String phone,
    required String date,
    String label = 'Updated to',
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 30.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              style: AppTextStyleSU.regular18(AppColors.primaryColor),
              children: [
                TextSpan(text: '$label '),
                TextSpan(text: phone), // Phone number stays regular/same color
              ],
            ),
          ),
          8.verticalSpace,
          Text(date, style: AppTextStyleSU.regular16(AppColors.subTextColor2)),
        ],
      ),
    );
  }
}
