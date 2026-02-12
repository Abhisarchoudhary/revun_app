import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/settings/accounts_detail/update_phone_number.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class PhoneNumberScreen extends StatefulWidget {
  const PhoneNumberScreen({super.key});

  @override
  State<PhoneNumberScreen> createState() => _PhoneNumberScreenState();
}

class _PhoneNumberScreenState extends State<PhoneNumberScreen> {
  final bool _isRecoveryEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Phone Number"),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- SECTION 1: Registered Number ---
            Text(
              'Registered number',
              style: AppTextStyleSU.regular18(AppColors.primaryColor),
            ),
            SizedBox(height: 8.h),
            Row(
              children: [
                // Flag Icon (Using Emoji for simplicity, or use Image.asset)
                const Text('🇨🇦', style: TextStyle(fontSize: 24)),
                const SizedBox(width: 8),
                Text(
                  '+1 (***) *** - 2165',
                  style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                ),
                const Spacer(),
                // Change Button
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => UpdatePhoneNumber(),
                      ),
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

            // --- SECTION 2: Recovery Number ---
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recovery number',
                      style: AppTextStyleSU.regular18(AppColors.primaryColor),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        const Text('🇨🇦', style: TextStyle(fontSize: 24)),
                        const SizedBox(width: 8),
                        Text(
                          '+1 (***) *** - 6457',
                          style: AppTextStyleSU.regular16(
                            AppColors.subTextColor2,
                          ),
                        ),

                        // SizedBox(
                        //   width: 50,
                        //   height: 30,
                        //   child: Switch(
                        //     value: _isRecoveryEnabled,
                        //     activeThumbColor: Colors.white,
                        //     activeTrackColor: AppColors.primaryColor,
                        //     inactiveThumbColor: Colors.white,
                        //     inactiveTrackColor: Colors.grey.shade300,
                        //     trackOutlineColor: WidgetStateProperty.all(
                        //       Colors.transparent,
                        //     ),
                        //     thumbIcon: WidgetStateProperty.resolveWith<Icon?>((
                        //       states,
                        //     ) {
                        //       if (states.contains(WidgetState.selected)) {
                        //         return const Icon(
                        //           Icons.check,
                        //           color: AppColors.primaryColor,
                        //           size: 16,
                        //         );
                        //       }
                        //       return null;
                        //     }),
                        //     onChanged: (val) {
                        //       setState(() {
                        //         _isRecoveryEnabled = val;
                        //       });
                        //     },
                        //   ),
                        // ),
                      ],
                    ),
                  ],
                ),
                const Spacer(),
                // Custom Toggle Switch
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16.sp,
                  color: Color(0xFF0B2545),
                ),
              ],
            ),

            const SizedBox(height: 30),
            const Divider(color: AppColors.backButtonBorderColor, thickness: 1),
            const SizedBox(height: 30),

            // --- SECTION 3: History ---
            Text(
              'History',
              style: AppTextStyleSU.semiBold16(AppColors.subTextColor2),
            ),
            20.verticalSpace,

            _buildHistoryItem(phone: '+1 (***) *** - 2165', date: 'Now'),
            _buildHistoryItem(
              phone: '+1 (***) *** - 4567',
              date: '11:17 AM  12/11/2025',
            ),
            _buildHistoryItem(
              phone: '+1 (***) *** - 2165',
              date: '02:18 PM  21/02/2025',
              label: 'Signed up with',
            ),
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
