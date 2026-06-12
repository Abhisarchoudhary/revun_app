import 'package:flutter/material.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class FeedbackHistoryScreen extends StatelessWidget {
  const FeedbackHistoryScreen({super.key});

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
          onPressed: () {},
        ),
        title: Text(
          AppLocalizations.of(context).feedbackTimelineSendFeedback,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              AppLocalizations.of(context).feedbackTimelineYourAnswers,
              style: AppTextStyleSU.semiBold24(AppColors.primaryText),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context).feedbackTimelineAnsweredCount,
              style: AppTextStyleSU.regular14(AppColors.subTextColor),
            ),
            const SizedBox(height: 32),

            // Timeline List
            Expanded(
              child: ListView(
                children: [
                  _buildTimelineItem(
                    isLast: false,
                    isFilled: true,
                    title:
                        AppLocalizations.of(
                          context,
                        ).feedbackTimelineExperienceQuestion,
                    content: Row(
                      children: [
                        ...List.generate(
                          4,
                          (index) => const Icon(
                            Icons.star_rounded,
                            color: AppColors.primaryColor,
                            size: 20,
                          ),
                        ),
                        const Icon(
                          Icons.star_border_rounded,
                          color: AppColors.primaryColor,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "4/5",
                          style: AppTextStyleSU.regular14(
                            AppColors.subTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildTimelineItem(
                    isLast: false,
                    isFilled: true,
                    title:
                        AppLocalizations.of(
                          context,
                        ).feedbackTimelineHelpfulFeatureQuestion,
                    content: Text(
                      AppLocalizations.of(
                        context,
                      ).feedbackTimelineRoommateSearchManagement,
                      style: AppTextStyleSU.regular14(AppColors.subTextColor),
                    ),
                  ),
                  _buildTimelineItem(
                    isLast: false,
                    isFilled: false, // Grey dot
                    // We make this line fade out to indicate missing/upcoming content
                    shouldFadeLine: true,
                    title:
                        AppLocalizations.of(
                          context,
                        ).feedbackTimelineImproveQuestion,
                    content: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppLocalizations.of(
                            context,
                          ).feedbackTimelineNotAnswered,
                          style: AppTextStyleSU.regular14(
                            AppColors.subTextColor,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {},
                          child: Row(
                            children: [
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).feedbackTimelineAnswer,
                                style: AppTextStyleSU.semiBold14(
                                  AppColors.primaryColor,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.arrow_forward_ios,
                                size: 12,
                                color: AppColors.primaryColor,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildTimelineItem(
                    isLast: true, // Stops the line
                    isFilled: true,
                    title:
                        AppLocalizations.of(
                          context,
                        ).feedbackTimelineRecommendQuestion,
                    content: Text(
                      AppLocalizations.of(context).feedbackTimelineVeryLikely5,
                      style: AppTextStyleSU.regular14(AppColors.subTextColor),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem({
    required bool isLast,
    required bool isFilled,
    required String title,
    required Widget content,
    bool shouldFadeLine = false, // Optional: Force fade on specific segments
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Column: Dot and Line
          SizedBox(
            width: 24,
            child: Column(
              children: [
                // Top spacing to align dot with text
                const SizedBox(height: 4),

                // The Dot
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color:
                        isFilled
                            ? AppColors.primaryColor
                            : AppColors.lightGrayBorderColor,
                    shape: BoxShape.circle,
                  ),
                ),

                // The Connecting Line (Updated with Gradient)
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors:
                              shouldFadeLine
                                  ? [
                                    // Fade effect: Navy -> Transparent/White
                                    AppColors.primaryColor,
                                    AppColors.primaryColor.withValues(
                                      alpha: 0.0,
                                    ),
                                  ]
                                  : [
                                    // Solid Color (Standard line)
                                    AppColors.primaryColor,
                                    AppColors.primaryColor,
                                  ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(width: 16),

          // Right Column: Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  ),
                  const SizedBox(height: 8),
                  content,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
