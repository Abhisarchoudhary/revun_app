import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/settings/help_and_feedback/raise_ticket_detail_page.dart';
import 'package:rypm_app/app_pages/settings/help_and_feedback/raise_ticket_page.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class SupportRequestsScreen extends StatelessWidget {
  const SupportRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Support requests"),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 30),
        children: [
          // Raise Ticket Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RaiseTicketScreen()),
                );
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(
                  color: AppColors.primaryColor,
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Raise a ticket',
                style: AppTextStyleSU.regular16(
                  AppColors.primaryColor,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),

          26.verticalSpace,

          Text(
            'Your tickets',
            style: AppTextStyleSU.bold24(AppColors.primaryColor),
          ),
          16.verticalSpace,
          Text(
            'You can raise, edit, and resolve tickets.',
            style: AppTextStyleSU.regular16(AppColors.subTextColor),
          ),

          24.verticalSpace,

          // Ticket List
          _buildTicketCard(
            context,
            title: 'Title of the ticket goes here and is also...',
            comments: 5,
            status: 'Open',
            category: 'Category of issue',
          ),
          _buildTicketCard(
            context,
            title: 'Title of the ticket goes here and is also...',
            comments: 7,
            status: 'Cancelled',
            category: 'Category of issue',
          ),
          _buildTicketCard(
            context,
            title: 'Title of the ticket goes here and is also...',
            comments: 10,
            status: 'Resolved',
            category: 'Category of issue',
          ),
        ],
      ),
    );
  }

  Widget _buildTicketCard(
    BuildContext context, {
    required String title,
    required int comments,
    required String status,
    required String category,
  }) {
    Color badgeBg = AppColors.backgroundGrey;
    Color badgeText = AppColors.subTextColor;
    Widget? icon;

    if (status == 'Open') {
      badgeBg = AppColors.greenText;
      badgeText = AppColors.backgroundGrey;
    } else if (status == 'Resolved') {
      icon = const Icon(Icons.check, size: 14, color: AppColors.subTextColor);
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TicketDetailScreen()),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.backButtonBorderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 260.w,
              child: Text(
                title,
                style: AppTextStyleSU.regular18(AppColors.primaryColor),
              ),
            ),
            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.backButtonBorderColor),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.chat_bubble_outline,
                        size: 18,
                        color: AppColors.subTextColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$comments',
                        style: AppTextStyleSU.regular14(
                          AppColors.subTextColor2,
                        ),
                      ),
                    ],
                  ),
                ),

                // Container(
                //   padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                //   decoration: BoxDecoration(
                //     color: AppColors.subTextColor2,
                //     borderRadius: BorderRadius.circular(8),

                //     border: Border.all(
                //       width: 2,
                //       color: AppColors.verifyColor.withValues(alpha: 0.1),
                //     ),
                //   ),
                //   child: Row(
                //     children: [
                //       Text(
                //         status,
                //         style: AppTextStyleSU.regular14(badgeText).copyWith(
                //           fontSize: 12,
                //           fontWeight: FontWeight.w600,
                //           color: AppColors.primaryColor,
                //         ),
                //       ),
                //       if (icon != null) ...[const SizedBox(width: 4), icon],
                //     ],
                //   ),
                // ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              category,
              style: AppTextStyleSU.regular16(
                AppColors.blueSegment,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
