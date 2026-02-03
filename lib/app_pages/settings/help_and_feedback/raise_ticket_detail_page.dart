import 'package:flutter/material.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class TicketDetailScreen extends StatelessWidget {
  const TicketDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: AppColors.primaryColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Support requests',
          style: AppTextStyleSU.regular18(AppColors.primaryColor),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Ticket Title
          Text(
            'Title of the ticket goes here and is also truncated',
            style: AppTextStyleSU.bold24(
              AppColors.primaryColor,
            ).copyWith(fontSize: 22),
          ),
          const SizedBox(height: 16),

          // Status Banner
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              // ignore: deprecated_member_use
              color: AppColors.yellowColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.yellowColor),
            ),
            child: RichText(
              text: TextSpan(
                style: AppTextStyleSU.regular14(AppColors.subTextColor2),
                children: [
                  const TextSpan(
                    text: 'Status: ',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const TextSpan(text: 'Waiting for the support team\'s reply'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: AppColors.primaryColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Cancel ticket',
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryColor,
                    ).copyWith(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: AppColors.primaryColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Mark as resolved',
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryColor,
                    ).copyWith(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),

          // Ticket Content
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.backButtonBorderColor),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'You',
                      style: AppTextStyleSU.bold14(AppColors.primaryColor),
                    ),
                    Text(
                      '1',
                      style: AppTextStyleSU.regular14(AppColors.subTextColor2),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'ID verification or account access',
                  style: AppTextStyleSU.regular14(
                    AppColors.blueSegment,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  'Hi,\nPlease explain how I can verify my ID and activate my account',
                  style: AppTextStyleSU.regular16(
                    AppColors.primaryColor,
                  ).copyWith(height: 1.4, fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 8),
                Text(
                  '6:29 PM, 29 Nov 2025',
                  style: AppTextStyleSU.regular14(
                    AppColors.subTextColor2,
                  ).copyWith(fontSize: 12),
                ),
                const SizedBox(height: 16),

                // Attachment Thumbnail
                Text(
                  'Attachments',
                  style: AppTextStyleSU.bold14(AppColors.subTextColor2),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    'https://via.placeholder.com/60',
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
