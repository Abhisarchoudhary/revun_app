import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:percent_indicator/percent_indicator.dart';

class FeatureAccordionItem extends StatefulWidget {
  final String title;
  final List<Widget> children;
  final bool isExpanded;
  final bool showExpandedIcon;
  final VoidCallback? onToggle;
  final bool isLast;
  final bool isPending;

  const FeatureAccordionItem({
    required this.title,
    required this.children,
    this.isExpanded = false,
    this.showExpandedIcon = true,
    this.onToggle,
    this.isLast = false,
    this.isPending = false,
    super.key,
  });

  @override
  State<FeatureAccordionItem> createState() => _FeatureAccordionItemState();
}

class _FeatureAccordionItemState extends State<FeatureAccordionItem> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.isExpanded;
  }

  @override
  Widget build(BuildContext context) {
    // Build the content - either children or pending message
    Widget contentWidget;
    if (widget.children.isEmpty && widget.isPending) {
      // Show Pending message inside the accordion when no children
      contentWidget = Container(
        padding: EdgeInsets.all(16.w),
        margin: EdgeInsets.only(bottom: 8.h),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3CD), // Light orange/yellow background
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.hourglass_empty,
              color: const Color(0xFFD97706),
              size: 18.w,
            ),
            8.horizontalSpace,
            Text(
              AppLocalizations.of(context).listingPropertyPending,
              style: AppTextStyleSU.medium14(const Color(0xFFD97706)),
            ),
          ],
        ),
      );
    } else {
      contentWidget = Column(children: widget.children);
    }

    return AnimatedCrossFade(
      firstChild: _buildHeader(isExpanded: false),
      secondChild: Column(
        children: [
          _buildHeader(isExpanded: true),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: contentWidget,
          ),
          if (!widget.isLast) ...[24.verticalSpace] else ...[16.verticalSpace],
        ],
      ),
      crossFadeState:
          _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      duration: const Duration(milliseconds: 300),
    );
  }

  Widget _buildHeader({required bool isExpanded}) {
    return GestureDetector(
      onTap: () {
        if (!widget.showExpandedIcon) return;
        if (widget.onToggle != null) {
          widget.onToggle!();
        } else {
          setState(() {
            _expanded = !_expanded;
          });
        }
      },
      child: Container(
        color: Colors.transparent, // Hit test
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              widget.title,
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            if (widget.showExpandedIcon)
              Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                color: AppColors.primaryColor,
                size: 24.w,
              ),
          ],
        ),
      ),
    );
  }
}

class FeatureRow extends StatelessWidget {
  final String iconPath;
  final String title;
  final String subtitle;
  final bool isLast;

  const FeatureRow({
    required this.iconPath,
    required this.title,
    required this.subtitle,
    this.isLast = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 24.h),
      child: Row(
        children: [
          // Icon Container
          SvgPicture.asset(
            iconPath,
            width: 24.w,
            height: 24.h,
            colorFilter: ColorFilter.mode(
              AppColors.primaryColor,
              BlendMode.srcIn,
            ),
          ),
          16.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyleSU.medium16(
                    AppColors.primaryColor,
                  ).copyWith(height: 1.25),
                ),
                2.verticalSpace,
                Text(
                  subtitle,
                  style: AppTextStyleSU.regular14(
                    const Color(0xFF6A7282),
                  ).copyWith(height: 1.29),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class UtilityRow extends StatelessWidget {
  final String iconPath;
  final String title;
  final String subtitle;
  final double percentage;
  final bool isLast;

  const UtilityRow({
    required this.iconPath,
    required this.title,
    required this.subtitle,
    required this.percentage,
    this.isLast = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 24.h),
      child: Row(
        children: [
          // Icon Container
          SvgPicture.asset(
            iconPath,
            width: 24.w,
            height: 24.h,
            colorFilter: ColorFilter.mode(
              AppColors.primaryColor,
              BlendMode.srcIn,
            ),
          ),
          16.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyleSU.regular18(
                    AppColors.primaryColor,
                  ).copyWith(height: 1.25),
                ),
                2.verticalSpace,
                Text(
                  subtitle,
                  style: AppTextStyleSU.regular16(
                    AppColors.subTextColor,
                  ).copyWith(height: 1.29),
                ),
              ],
            ),
          ),
          CircularPercentIndicator(
            radius: 20.r,
            lineWidth: 3.0,
            percent: percentage,
            center: Text(
              "${(percentage * 100).toInt()}%",
              style: AppTextStyleSU.semiBold10(
                AppColors.primaryColor,
              ), // Using small font for inside circle
            ),
            progressColor: AppColors.primaryColor,
            backgroundColor: const Color(0xFFF3F4F6),
            circularStrokeCap: CircularStrokeCap.round,
          ),
        ],
      ),
    );
  }
}
