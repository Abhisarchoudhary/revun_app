import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

// ---------------------------------------------------------------------------
// Content block model
// ---------------------------------------------------------------------------

sealed class ContentBlock {}

/// Plain paragraph text.
class ParagraphBlock extends ContentBlock {
  ParagraphBlock(this.text);
  final String text;
}

/// A bullet point — optional bold [label] followed by [text].
class BulletBlock extends ContentBlock {
  BulletBlock({this.label, required this.text});
  final String? label;
  final String text;
}

/// A numbered step — auto-incremented by [CommonContentPage].
class NumberedBlock extends ContentBlock {
  NumberedBlock(this.text);
  final String text;
}

/// A sub-section heading inside the page body.
class SubheadingBlock extends ContentBlock {
  SubheadingBlock(this.text);
  final String text;
}

/// Vertical whitespace spacer.
class SpacerBlock extends ContentBlock {
  SpacerBlock([this.height = 16]);
  final double height;
}

// ---------------------------------------------------------------------------
// Page widget
// ---------------------------------------------------------------------------

/// A reusable detail page that renders [title] and a list of [ContentBlock]s.
/// Handles paragraphs, bullets, numbered steps, sub-headings, and spacers.
class CommonContentPage extends StatelessWidget {
  const CommonContentPage({
    super.key,
    required this.appBarTitle,
    required this.title,
    required this.blocks,
  });

  final String appBarTitle;
  final String title;
  final List<ContentBlock> blocks;

  @override
  Widget build(BuildContext context) {
    int stepCounter = 0;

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
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 30.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTextStyleSU.bold24(
                AppColors.primaryColor,
              ).copyWith(height: 1.4),
            ),
            32.verticalSpace,
            ...blocks.map((block) {
              if (block is NumberedBlock) stepCounter++;
              return _buildBlock(block, stepCounter);
            }),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }

  Widget _buildBlock(ContentBlock block, int stepNumber) {
    return switch (block) {
      ParagraphBlock b => Padding(
        padding: EdgeInsets.only(bottom: 16.h),
        child: Text(
          b.text,
          style: AppTextStyleSU.regular16(
            AppColors.primaryColor,
          ).copyWith(height: 1.6),
        ),
      ),
      BulletBlock b => _BulletRow(label: b.label, text: b.text),
      NumberedBlock b => _NumberedRow(number: stepNumber, text: b.text),
      SubheadingBlock b => Padding(
        padding: EdgeInsets.only(top: 8.h, bottom: 8.h),
        child: Text(
          b.text,
          style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
        ),
      ),
      SpacerBlock b => SizedBox(height: b.height.h),
    };
  }
}

// ---------------------------------------------------------------------------
// Private helpers
// ---------------------------------------------------------------------------

class _BulletRow extends StatelessWidget {
  const _BulletRow({this.label, required this.text});
  final String? label;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h, left: 8.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 10.h, right: 10.w),
            child: Container(
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                color: AppColors.primaryColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: AppTextStyleSU.regular16(
                  AppColors.primaryColor,
                ).copyWith(height: 1.5),
                children: [
                  if (label != null)
                    TextSpan(
                      text: '$label: ',
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryColor,
                      ).copyWith(height: 1.5),
                    ),
                  TextSpan(text: text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NumberedRow extends StatelessWidget {
  const _NumberedRow({required this.number, required this.text});
  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$number. ',
            style: AppTextStyleSU.regular16(AppColors.primaryColor),
          ),
          Expanded(
            child: Text(
              text,
              style: AppTextStyleSU.regular16(
                AppColors.primaryColor,
              ).copyWith(height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
