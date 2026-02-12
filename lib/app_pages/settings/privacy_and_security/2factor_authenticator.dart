import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class TwoFAScreen extends StatefulWidget {
  const TwoFAScreen({super.key});

  @override
  State<TwoFAScreen> createState() => _TwoFAScreenState();
}

class _TwoFAScreenState extends State<TwoFAScreen> {
  // State to toggle between the "Intro" view and the "Instructions" view
  bool _showInstructions = false;

  final String _secretKey = 'RcJd04QINylvA1B2C3D5';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "2-Factor Authentication"),
      // AppBar(
      //   backgroundColor: Colors.white,
      //   elevation: 0,
      //   centerTitle: true,
      //   leading: IconButton(
      //     icon: const Icon(Icons.arrow_back_ios_new, size: 20),
      //     color: AppColors.primaryColor,
      //     onPressed: () {
      //       // If we are on the second step, going back returns to the first step
      //       if (_showInstructions) {
      //         setState(() {
      //           _showInstructions = false;
      //         });
      //       } else {
      //         // Otherwise, pop the screen
      //         // Navigator.pop(context);
      //       }
      //     },
      //   ),
      //   title: Text(
      //     '2-Factor Authentication',
      //     style: AppTextStyleSU.regular18(AppColors.primaryColor),
      //   ),
      // ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          // Conditionally render the view based on state
          child:
              _showInstructions ? _buildInstructionsView() : _buildIntroView(),
        ),
      ),
    );
  }

  // --- VIEW 1: The Initial "Enable" Screen ---
  Widget _buildIntroView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        16.verticalSpace,
        // Rich Text Title: "Enable" (Black) + "2-Factor Authentication" (Blue)
        RichText(
          text: TextSpan(
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              const TextSpan(text: 'Enable '),
              TextSpan(
                text: '2-Factor Authentication',
                style: AppTextStyleSU.semiBold24(AppColors.blueSegment),
              ),
            ],
          ),
        ),
        20.verticalSpace,
        Text(
          '2FA adds an extra layer of security to avoid unauthorized access to your account.',
          style: AppTextStyleSU.regular16(
            AppColors.subTextColor,
            textHeight: 1.4,
          ),
        ),

        const Spacer(),

        // Enable Button
        Padding(
          padding: EdgeInsets.fromLTRB(0, 12, 0, 12),
          child: AppCommonButtonContainer(
            text: "Enable",
            fontStyle: AppTextStyleSU.semiBold18(Colors.white),
            onPressed: () {
              setState(() {
                _showInstructions = true;
              });
            },
            height: 50.h,
            borderRadius: BorderRadius.circular(16.r),
          ),
        ),
        // SizedBox(
        //   width: double.infinity,
        //   height: 56,
        //   child: ElevatedButton(
        //     onPressed: () {
        //       // Switch to the Instructions view
        //       setState(() {
        //         _showInstructions = true;
        //       });
        //     },
        //     style: ElevatedButton.styleFrom(
        //       backgroundColor: AppColors.primaryColor,
        //       shape: RoundedRectangleBorder(
        //         borderRadius: BorderRadius.circular(16),
        //       ),
        //       elevation: 0,
        //     ),
        //     child: Text(
        //       'Enable',
        //       style: AppTextStyleSU.semiBold18(Colors.white),
        //     ),
        //   ),
        // ),
      ],
    );
  }

  // --- VIEW 2: The Instructions Screen ---
  Widget _buildInstructionsView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        16.verticalSpace,
        Text(
          'Instructions',
          style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
        ),
        40.verticalSpace,

        Center(
          child: Column(
            children: [
              Text(
                _secretKey,
                textAlign: TextAlign.center,
                style: AppTextStyleSU.semiBold24(
                  AppColors.primaryColor,
                ).copyWith(fontSize: 24, letterSpacing: 1.2),
              ),
              20.verticalSpace,

              OutlinedButton(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: _secretKey));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Key copied to clipboard!')),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryColor,
                  side: const BorderSide(
                    color: AppColors.primaryColor,
                    width: 1.5,
                  ),

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                ),
                child: Text(
                  'Copy Key',
                  style: AppTextStyleSU.semiBold16(AppColors.primaryColor),
                ),
              ),
            ],
          ),
        ),

        40.verticalSpace,

        Text(
          'Steps to set up 2FA',
          style: AppTextStyleSU.regular16(
            AppColors.subTextColor,
          ).copyWith(fontWeight: FontWeight.w600),
        ),
        16.verticalSpace,

        _buildStep(
          1,
          'Get an authenticator app on your phone (eg. Duo, Google Authenticator, Microsoft Authenticator).',
        ),
        _buildStep(2, 'Add the above key to the authenticator app.'),
        _buildStep(
          3,
          'Enter the 6-digit code your authenticator app generates in the last step.',
        ),

        const Spacer(),

        // Next Button
         Padding(
          padding: EdgeInsets.fromLTRB(0, 12, 0, 12),
          child: AppCommonButtonContainer(
            text: "Next",
            fontStyle: AppTextStyleSU.semiBold18(Colors.white),
            onPressed: () {
              // setState(() {
              //   _showInstructions = true;
              // });
            },
            height: 50.h,
            borderRadius: BorderRadius.circular(16.r),
          ),
        ),
      ],
    );
  }

  Widget _buildStep(int number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2.0),
            child: Text(
              '$number. ',
              style: AppTextStyleSU.regular16(AppColors.subTextColor),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: AppTextStyleSU.regular16(
                AppColors.subTextColor,
              ).copyWith(height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
