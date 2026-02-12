import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class SubmitDisputeScreen extends StatefulWidget {
  const SubmitDisputeScreen({super.key});

  @override
  State<SubmitDisputeScreen> createState() => _SubmitDisputeScreenState();
}

class _SubmitDisputeScreenState extends State<SubmitDisputeScreen> {
  bool _isDeclarationChecked = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Dispute case"),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 10.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Rich Text Header
                  RichText(
                    text: TextSpan(
                      style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
                      children: [
                        const TextSpan(text: 'Lodge legal '),
                        TextSpan(
                          text: 'dispute',
                          style: AppTextStyleSU.bold24(AppColors.blueSegment),
                        ),
                        const TextSpan(text: ' case'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // 2. Declaration Section
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Custom Checkbox
                      Padding(
                        padding: const EdgeInsets.only(
                          top: 4.0,
                        ), // Align with first line of text
                        child: SizedBox(
                          height: 25.h,
                          width: 25.w,
                          child: Checkbox(
                            value: _isDeclarationChecked,
                            onChanged: (bool? value) {
                              setState(() {
                                _isDeclarationChecked = value ?? false;
                              });
                            },
                            activeColor: AppColors.primaryColor,
                            checkColor: AppColors.textWhiteColor,
                            side: const BorderSide(
                              color: AppColors.primaryColor,
                              width: 2,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Declaration Text
                      Expanded(
                        child: GestureDetector(
                          // Allow tapping the text to toggle checkbox as well
                          onTap: () {
                            setState(() {
                              _isDeclarationChecked = !_isDeclarationChecked;
                            });
                          },
                          child: Text(
                            'I hereby declare that the facts and evidence submitted in this case are true and accurate to the best of my knowledge and belief. I understand that this submission initiates a formal, recorded dispute process mediated by Royal York Property Management, and that submitted evidence may be shared with the opposing party.',
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryColor,
                            ).copyWith(height: 1.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: AppCommonButtonContainer(
              text: "Submit case",
              onPressed:
                  _isDeclarationChecked
                      ? () {
                        print("Form Submitted");
                      }
                      : () {},
              height: 50.h,
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),

          // 3. Submit Button (Bottom)
        ],
      ),
    );
  }
}
