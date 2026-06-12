import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class OfferActionBottomSheet extends StatefulWidget {
  final VoidCallback onDecline;
  final VoidCallback onCounter;
  final String title;
  final String subtitle;
  final String declineTitle;
  final String declineSubtitle;
  final String counterTitle;
  final String counterSubtitle;
  final Color? declineTitleColor;

  const OfferActionBottomSheet(
    this.onDecline,
    this.onCounter, {
    super.key,
    this.title = 'Decline or Counter offer?',
    this.subtitle =
        'You can decline this offer or send a counter offer with updated terms.',
    this.declineTitle = 'Decline Offer',
    this.declineSubtitle =
        'Politely reject this offer. The tenant will be notified.',
    this.counterTitle = 'Counter Offer',
    this.counterSubtitle =
        'Suggest a different rental amount, lease term, or move-in date.',
    this.declineTitleColor,
  });

  @override
  State<OfferActionBottomSheet> createState() => _OfferActionBottomSheetState();

  static showSheet(
    BuildContext context, {
    required VoidCallback onDecline,
    required VoidCallback onCounter,
    String title = 'Decline or Counter offer?',
    String subtitle =
        'You can decline this offer or send a counter offer with updated terms.',
    String declineTitle = 'Decline Offer',
    String declineSubtitle =
        'Politely reject this offer. The tenant will be notified.',
    String counterTitle = 'Counter Offer',
    String counterSubtitle =
        'Suggest a different rental amount, lease term, or move-in date.',
    Color? declineTitleColor,
  }) {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      scrollControlDisabledMaxHeightRatio: 0.8,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.primaryColor.withValues(alpha: 0.3),
      showDragHandle: false,
      elevation: 10,
      builder:
          (BuildContext context) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: OfferActionBottomSheet(
                onDecline,
                onCounter,
                title: title,
                subtitle: subtitle,
                declineTitle: declineTitle,
                declineSubtitle: declineSubtitle,
                counterTitle: counterTitle,
                counterSubtitle: counterSubtitle,
                declineTitleColor: declineTitleColor,
              ),
            ),
          ),
    );
  }
}

class _OfferActionBottomSheetState extends State<OfferActionBottomSheet> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.textWhiteColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                margin: EdgeInsets.only(bottom: 20.h),
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            ),
            Text(
              widget.title,
              style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            ),
            12.verticalSpace,
            Text(
              widget.subtitle,
              style: AppTextStyleSU.regular16(AppColors.subTextColor).copyWith(
                height: 1.2
              ),
            ),
            32.verticalSpace,

            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                widget.onDecline();
              },
              child: Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: AppColors.errorColor.withValues(alpha: 0.1),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SvgPicture.string(
                      '''<svg width="50" height="50" viewBox="0 0 50 50" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M29.0013 20.9974L21.0013 28.9974M21.0013 20.9974L29.0013 28.9974M38.3346 24.9974C38.3346 32.3612 32.3651 38.3307 25.0013 38.3307C17.6375 38.3307 11.668 32.3612 11.668 24.9974C11.668 17.6336 17.6375 11.6641 25.0013 11.6641C32.3651 11.6641 38.3346 17.6336 38.3346 24.9974Z" stroke="#E7000B" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                    ),
                    8.horizontalSpace,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          5.verticalSpace,
                          Text(
                            widget.declineTitle,
                            style: AppTextStyleSU.semiBold18(
                              widget.declineTitleColor ??
                                  AppColors.primaryColor,
                            ),
                          ),
                          15.verticalSpace,
                          Text(
                            widget.declineSubtitle,
                            style: AppTextStyleSU.regular16(
                              AppColors.subTextColor,
                            ).copyWith(height: 1.2),
                          ),
                          4.verticalSpace
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            16.verticalSpace,

            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                widget.onCounter();
              },
              child: Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: AppColors.blueSegment.withValues(alpha: 0.1),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SvgPicture.string(
                      '''<svg width="50" height="50" viewBox="0 0 50 50" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M11.668 27.6667C11.668 27.6667 11.8297 28.799 16.516 33.4853C21.2023 38.1716 28.8003 38.1716 33.4866 33.4853C35.1469 31.8249 36.219 29.799 36.7029 27.6667M11.668 27.6667V35.6667M11.668 27.6667H19.668M38.3346 22.3333C38.3346 22.3333 38.1729 21.201 33.4866 16.5147C28.8003 11.8284 21.2023 11.8284 16.516 16.5147C14.8557 18.1751 13.7836 20.201 13.2997 22.3333M38.3346 22.3333V14.3333M38.3346 22.3333H30.3346" stroke="#005CE6" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                    ),
                    8.horizontalSpace,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          5.verticalSpace,
                          Text(
                            widget.counterTitle,
                            style: AppTextStyleSU.semiBold18(
                              AppColors.primaryColor,
                            ),
                          ),
                          15.verticalSpace,
                          Text(
                            widget.counterSubtitle,
                            style: AppTextStyleSU.regular16(
                              AppColors.subTextColor,
                            ).copyWith(height: 1.2),
                          ),
                          4.verticalSpace,
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            44.verticalSpace,

            // Cancel Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.primary,
                    width: 1.5,
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                child: Text(
                  AppLocalizations.of(context).cancel,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(height: 12.h),
          ],
        ),
      ),
    );
  }
}
