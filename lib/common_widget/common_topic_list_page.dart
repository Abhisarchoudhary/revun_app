import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

/// A reusable page that shows an optional header widget, a bold section title,
/// a description paragraph, and a scrollable list of tappable topics with arrows.
class CommonTopicListPage extends StatelessWidget {
  const CommonTopicListPage({
    super.key,
    required this.appBarTitle,
    required this.sectionTitle,
    required this.description,
    required this.topics,
    required this.onTopicTap,
    this.headerWidget,
  });

  final String appBarTitle;
  final String sectionTitle;
  final String description;
  final List<String> topics;
  final void Function(String topic) onTopicTap;

  /// Optional widget rendered above the section title (e.g. an app info block).
  final Widget? headerWidget;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: appBarTitle,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20.0),
            child: Icon(Icons.more_vert),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (headerWidget != null) headerWidget!,

            // Section title + description
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sectionTitle,
                    style: AppTextStyleSU.bold24(AppColors.primaryColor),
                  ),
                  16.verticalSpace,
                  Text(
                    description,
                    style: AppTextStyleSU.regular14(
                      AppColors.primaryColor,
                    ).copyWith(height: 1.6),
                  ),
                ],
              ),
            ),
            20.verticalSpace,
            // Topic list
            ...topics.map(
              (topic) =>
                  _TopicListItem(title: topic, onTap: () => onTopicTap(topic)),
            ),

            20.verticalSpace,
          ],
        ),
      ),
    );
  }
}

class _TopicListItem extends StatelessWidget {
  const _TopicListItem({required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTextStyleSU.regular18(AppColors.primaryColor),
              ),
            ),
            16.horizontalSpace,
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.primaryColor,
            ),
          ],
        ),
      ),
    );
  }
}
