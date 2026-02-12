import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/settings/help_and_feedback/lodge_dispute/lodgeDispute_detail_page.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class DisputeCaseScreen extends StatelessWidget {
  const DisputeCaseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Dispute case"),
      body: Padding(
        padding: const EdgeInsets.only(left: 16.0, right: 16, top: 30.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Rich Text Header
            RichText(
              text: TextSpan(
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor).copyWith(height: 1.2),
                children: [
                  TextSpan(
                    text: 'Resolve disputes ',
                    style: AppTextStyleSU.semiBold24(AppColors.blueSegment),
                  ),
                  const TextSpan(text: 'with\nprofessional clarity'),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 2. Illustration Placeholder
            // Since I cannot access the exact vector asset, I am using a Container
            // with an Icon to represent the image area shown in your screenshot.
            // Replace this Container with: Image.asset('assets/dispute_illustration.png')
            Center(
              child: Container(
                height: 150.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(ImagePath.disputeIcon),
                  ),
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // 3. Sub-header
            Text(
              'Fair, Fast, Transparent',
              style: AppTextStyleSU.semiBold18(AppColors.subTextColor2),
            ),
            const SizedBox(height: 12),

            // 4. Body Paragraph 1
            Text(
              'Whether it’s an unresolved maintenance issue, a security deposit discrepancy, or a lease violation, HomeSwipe is here to help you navigate the formal process.',
              style: AppTextStyleSU.regular16(
                AppColors.subTextColor2,
                textHeight: 1.4,
              ),
            ),
            const SizedBox(height: 16),

            // 5. Body Paragraph 2
            Text(
              'Use this tool to lodge a formal dispute, organize your evidence, and prepare the necessary documentation for provincial regulatory bodies (like the LTB). We’ll guide you step-by-step to ensure your case is compliant, professional, and ready for a fair resolution.',
              style: AppTextStyleSU.regular16(
                AppColors.subTextColor2,
                textHeight: 1.4,
              ),
            ),
            const SizedBox(height: 30),

            // Case Card
            // GestureDetector(
            //   onTap: () {
            //     Navigator.push(
            //       context,
            //       MaterialPageRoute(
            //         builder: (_) => const DisputeDetailScreen(),
            //       ),
            //     );
            //   },
            //   child: Container(
            //     padding: const EdgeInsets.all(16),
            //     decoration: BoxDecoration(
            //       color: Colors.white,
            //       borderRadius: BorderRadius.circular(16),
            //       border: Border.all(color: AppColors.backButtonBorderColor),
            //       boxShadow: [
            //         BoxShadow(
            //           color: Colors.black.withOpacity(0.03),
            //           blurRadius: 10,
            //           offset: const Offset(0, 4),
            //         ),
            //       ],
            //     ),
            //     child: Column(
            //       crossAxisAlignment: CrossAxisAlignment.start,
            //       children: [
            //         Row(
            //           crossAxisAlignment: CrossAxisAlignment.start,
            //           children: [
            //             Expanded(
            //               child: Text(
            //                 "The service guy was going to arrive by this time, but he didn't",
            //                 style: AppTextStyleSU.regular18(
            //                   AppColors.primaryColor,
            //                 ),
            //               ),
            //             ),
            //             const SizedBox(width: 8),
            //             Container(
            //               padding: const EdgeInsets.symmetric(
            //                 horizontal: 8,
            //                 vertical: 4,
            //               ),
            //               decoration: BoxDecoration(
            //                 color: AppColors.lightGreen,
            //                 borderRadius: BorderRadius.circular(6),
            //                 border: Border.all(color: AppColors.greenText),
            //               ),
            //               child: Text(
            //                 'Open',
            //                 style: AppTextStyleSU.medium12(
            //                   AppColors.primaryColor,
            //                 ),
            //               ),
            //             ),
            //           ],
            //         ),
            //         const SizedBox(height: 12),
            //         Row(
            //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //           children: [
            //             Text(
            //               '2 incidents recorded',
            //               style: AppTextStyleSU.regular14(
            //                 AppColors.subTextColor2,
            //               ),
            //             ),
            //             Text(
            //               'Today',
            //               style: AppTextStyleSU.regular14(
            //                 AppColors.subTextColor2,
            //               ),
            //             ),
            //           ],
            //         ),
            //         const SizedBox(height: 12),
            //         Text(
            //           'Service Non-Delivery/Quality',
            //           style: AppTextStyleSU.bold16(AppColors.primaryColor),
            //         ),
            //       ],
            //     ),
            //   ),
            // ),
            const Spacer(), // Pushes the button to the bottom
            // 6. "Lodge a case" Button
            Padding(
              padding: EdgeInsets.fromLTRB(0, 12, 0, 24),
              child: AppCommonButtonContainer(
                text: "Lodge a case",
                fontStyle: AppTextStyleSU.semiBold18(Colors.white),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LodgeDisputeDetailsScreen(),
                    ),
                  );
                },
                height: 50.h,
                borderRadius: BorderRadius.circular(16.r),
              ),
            ),
            const SizedBox(height: 20), // Bottom safe area padding
          ],
        ),
      ),
    );
  }
}
