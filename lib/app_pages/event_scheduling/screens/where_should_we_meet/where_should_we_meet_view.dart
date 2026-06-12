import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_cubit.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_state.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class WhereShouldWeMeetView extends StatefulWidget {
  const WhereShouldWeMeetView({super.key});

  @override
  State<WhereShouldWeMeetView> createState() => _WhereShouldWeMeetViewState();
}

class _WhereShouldWeMeetViewState extends State<WhereShouldWeMeetView> {
  @override
  void initState() {
    context.read<EventSchedulingCubit>().initializeWhereShouldWeMeet();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        titleText: AppLocalizations.of(context).eventSchedulingScheduleEventTitle,
        iconHeight: 40,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 60.verticalSpace,
            // InkWell(
            //   onTap: () {
            //     Navigator.pop(context);
            //   },
            //   borderRadius: BorderRadius.circular(50),
            //   child: SizedBox(
            //     height: 40.h,
            //     width: 40.w,
            //     child: Center(
            //       child: SvgIcon(
            //         assetPath: ImagePath.backThemeIcon,
            //         height: 40.h,
            //         width: 40.w,
            //       ),
            //     ),
            //   ),
            // ),
            // 24.verticalSpace,
            // Text(
            //   "Schedule Event",
            //   style: AppTextStyleSU.semiBold16(
            //     AppColors.lightText,
            //     textHeight: 18 / 16,
            //   ),
            // ),
            16.verticalSpace,
            RichText(
              text: TextSpan(
                text: AppLocalizations.of(context).eventSchedulingWhereShouldWe,
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: AppLocalizations.of(context).eventSchedulingMeetWord,
                    style: AppTextStyleSU.semiBold24(AppColors.blueSegment2),
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context).eventSchedulingYouQuestion,
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  ),
                ],
              ),
            ),
            32.verticalSpace,
            Expanded(
              child: Center(
                child: Column(
                  children: [
                    _WhereShouldWeMeetWidget(
                      inPersonLocationType:
                          InPersonEventLocationType.rypmOffice,
                    ),
                    40.verticalSpace,
                    _WhereShouldWeMeetWidget(
                      inPersonLocationType:
                          InPersonEventLocationType.yourLocation,
                    ),
                  ],
                ),
              ),
            ),
            BlocBuilder<EventSchedulingCubit, EventSchedulingState>(
              builder: (context, state) {
                return AppCommonButtonContainer(
                  text: AppLocalizations.of(context).eventSchedulingContinue,
                  onPressed: () {
                    context
                        .read<EventSchedulingCubit>()
                        .pickWhereShouldWeMeetContinueButtonPressed();
                  },
                  borderRadius: BorderRadius.circular(16.r),
                  isDisabled: state.selectedInPersonEventLocationType == null,
                );
              },
            ),
            10.verticalSpace,
            StepIndicator(index: 3, totalSteps: 6),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }
}

class _WhereShouldWeMeetWidget extends StatelessWidget {
  final InPersonEventLocationType inPersonLocationType;

  const _WhereShouldWeMeetWidget({required this.inPersonLocationType});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EventSchedulingCubit, EventSchedulingState>(
      builder: (context, state) {
        return GestureDetector(
          onTap: () {
            context.read<EventSchedulingCubit>().selectInPersonLocationType(
              inPersonLocationType,
            );
          },
          child: Container(
            height: 230.h,
            width: 230.w,
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(
              border:
                  state.selectedInPersonEventLocationType ==
                          inPersonLocationType
                      ? Border.all(
                        width: 3,
                        color: AppColors.primaryColor,
                        strokeAlign: BorderSide.strokeAlignInside,
                      )
                      : null,
              borderRadius: BorderRadius.circular(26.r),
              image: DecorationImage(
                image: AssetImage(inPersonLocationType.imagePath),
                fit: BoxFit.cover,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: EdgeInsets.only(left: 16.w, top: 16.h),
                      child:
                          state.selectedInPersonEventLocationType ==
                                  inPersonLocationType
                              ? SvgIcon(
                                assetPath: ImagePath.radioCheckedIcon,
                                height: 24.h,
                              )
                              : SvgIcon(
                                assetPath: ImagePath.radioBlankIcon,
                                height: 24.h,
                              ),
                    ),
                  ),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(24.r),
                  ),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                    child: Container(
                      height: 46.h,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.primaryText.withAlpha(76),
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(24.r),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          inPersonLocationType.title,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.textWhiteColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
