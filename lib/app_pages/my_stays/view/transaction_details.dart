import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/common_widget/app_common_text_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class TransactionDetails extends StatelessWidget {
  const TransactionDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Transaction detail"),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            36.verticalSpace,
            Align(alignment: AlignmentGeometry.center,child: Text("Charge of",style: AppTextStyleSU.regular16(AppColors.secondaryText),)),
            12.verticalSpace,
            Align(alignment: AlignmentGeometry.center,child: Text("\$282.50",style: AppTextStyleSU.semiBold32(AppColors.primaryText),)),
            12.verticalSpace,
            Align(
                alignment: AlignmentGeometry.center,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8,vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.errorTextColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4)
                ),
                child: Text("Unpaid",style: AppTextStyleSU.regular16(AppColors.errorTextColor),),
              ),
            ),
            40.verticalSpace,
            Text("Summary",style: AppTextStyleSU.semiBold20(AppColors.primaryText),),
            18.verticalSpace,
            Row(
              children: [
                Expanded(child: Text("Storage",style: AppTextStyleSU.regular18(AppColors.subTextColor),)),
                Text("\$250.00",style: AppTextStyleSU.regular16(AppColors.primaryText,textHeight: 24/16),),
              ],
            ),
            36.verticalSpace,
            Row(
              children: [
                Expanded(child: Text("Tax (HST 13%)",style: AppTextStyleSU.regular18(AppColors.subTextColor),)),
                Text("\$32.50",style: AppTextStyleSU.regular16(AppColors.primaryText,textHeight: 24/16),),
              ],
            ),
            36.verticalSpace,
            Row(
              children: [
                Expanded(child: Text("Transaction ID",style: AppTextStyleSU.regular18(AppColors.subTextColor),)),
                Text("#71d99721f54a",style: AppTextStyleSU.regular16(AppColors.primaryText,textHeight: 24/16),),
              ],
            ),
            36.verticalSpace,
            Row(
              children: [
                Expanded(child: Text("Charged",style: AppTextStyleSU.regular18(AppColors.subTextColor),)),
                Text("Nov 20, 2026 | 12:00 AM",style: AppTextStyleSU.regular16(AppColors.primaryText,textHeight: 24/16),),
              ],
            ),
            36.verticalSpace,
            Row(
              children: [
                Expanded(child: Text("Due",style: AppTextStyleSU.regular18(AppColors.subTextColor),)),
                Text("Nov 20, 2026 | 12:00 AM",style: AppTextStyleSU.regular16(AppColors.primaryText,textHeight: 24/16),),
              ],
            ),
            24.verticalSpace,
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: AppColors.fieldBorderColor)
              ),
              child: Row(
                children: [
                  Expanded(child: Text("  Apply for instant loan",style: AppTextStyleSU.semiBold18(AppColors.primaryText),)),
                  Container(
                    height: 48.h,
                    width: 48.w,
                    decoration: BoxDecoration(
                      color: AppColors.blueSegment,
                      borderRadius: BorderRadius.circular(8.r)
                    ),
                    alignment: Alignment.center,
                    child: Icon(Icons.arrow_forward,color: Colors.white,),
                  ),
                ],
              ),
            ),
            40.verticalSpace,
            Text("Description",style: AppTextStyleSU.semiBold20(AppColors.primaryText),),
            8.verticalSpace,
            Text("This Charge Is For Storage Space Included In Your Lease. Storage Details And Terms Are Shown In Your Lease And In The My Stays Section Of The App.",style: AppTextStyleSU.regular16(AppColors.primaryText,textHeight: 24/16),),
            28.verticalSpace,
            Text("Timeline",style: AppTextStyleSU.semiBold16(AppColors.secondaryText),),
            16.verticalSpace,
            PaymentTimelineCard(
              steps: [
                PaymentStep(
                  title: "Payment initiated",
                  time: "17:12",
                  date: "Feb 27",
                  isActive: true,
                  iconSvg: ImagePath.paymentIcon,
                ),
                PaymentStep(
                  title: "Processing",
                  time: "TBD",
                  date: "TBD",
                  isActive: false,
                  iconSvg: ImagePath.processingIcon,
                ),
                PaymentStep(
                  title: "Payment complete",
                  time: "TBD",
                  date: "TBD",
                  isActive: false,
                  iconSvg: ImagePath.completeIcon,
                ),
              ],
            ),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }
}

class PaymentTimelineCard extends StatefulWidget {
  final List<PaymentStep> steps;
  final int collapsedCount; // how many steps to show initially

  const PaymentTimelineCard({
    super.key,
    required this.steps,
    this.collapsedCount = 1,
  });

  @override
  State<PaymentTimelineCard> createState() => _PaymentTimelineCardState();
}

class _PaymentTimelineCardState extends State<PaymentTimelineCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final visibleSteps = _isExpanded
        ? widget.steps
        : widget.steps.take(widget.collapsedCount).toList();

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColors.fieldBorderColor,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          // Timeline items
          ...List.generate(
            visibleSteps.length,
                (index) => _TimelineItem(
              step: visibleSteps[index],
              isLast: index == visibleSteps.length - 1,
            ),
          ),

          // Show more / less button
          if (widget.steps.length > widget.collapsedCount) ...[
            12.verticalSpace,
            AppCommonTextButton(
              width: double.infinity,
              text: _isExpanded ? "Show less" : "Show more",
              fontStyle:
              AppTextStyleSU.semiBold16(AppColors.secondaryText),
              onPressed: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
            ),
          ],
        ],
      ),
    );
  }
}


class _TimelineItem extends StatelessWidget {
  final PaymentStep step;
  final bool isLast;

  const _TimelineItem({
    required this.step,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeline indicator
        Column(
          children: [
            Container(
              height: 44.h,
              width: 44.w,
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: step.isActive
                    ? AppColors.blueSegment
                    : AppColors.backButtonBGColor,
              ),
              child: SvgIcon(
                assetPath: step.iconSvg,
                color: step.isActive
                    ? AppColors.textWhiteColor
                    : AppColors.disableButtonColor,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 36.h,
                color: AppColors.fieldBorderColor.withOpacity(0.5),
              ),
          ],
        ),

        10.horizontalSpace,

        // Content
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    step.title,
                    style: AppTextStyleSU.semiBold16(
                      step.isActive
                          ? AppColors.primaryText
                          : AppColors.subTextColor,
                    ),
                  ),
                ),
                SizedBox(
                  width: 76.w,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _InfoRow(
                        icon: ImagePath.clockIcon,
                        value: step.time,
                      ),
                      6.verticalSpace,
                      _InfoRow(
                        icon: ImagePath.calenderIcon,
                        value: step.date,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}


class _InfoRow extends StatelessWidget {
  final String icon;
  final String value;

  const _InfoRow({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SvgIcon(
          assetPath: icon,
          width: 16.w,
          height: 16.h,
          color: AppColors.subTextColor,
        ),
        4.horizontalSpace,
        Text(
          value,
          style: AppTextStyleSU.regular14(AppColors.subTextColor),
        ),
      ],
    );
  }
}

class PaymentStep {
  final String title;
  final String time;
  final String date;
  final bool isActive;
  final String iconSvg;

  PaymentStep({
    required this.title,
    required this.time,
    required this.date,
    required this.isActive,
    required this.iconSvg,
  });
}

