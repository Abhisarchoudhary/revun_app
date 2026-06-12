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

class ConsultationView extends StatefulWidget {
  const ConsultationView({super.key});

  @override
  State<ConsultationView> createState() => _State();
}

class _State extends State<ConsultationView> {
  @override
  void initState() {
    context.read<EventSchedulingCubit>().initializeConsultation();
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
                text: AppLocalizations.of(context).eventSchedulingPickA,
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: AppLocalizations.of(
                      context,
                    ).eventSchedulingConsultationHighlight,
                    style: AppTextStyleSU.semiBold24(AppColors.blueSegment2),
                  ),
                ],
              ),
            ),
            16.verticalSpace,
            Expanded(
              child: GridView.builder(
                padding: EdgeInsets.zero,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  // childAspectRatio: 1,
                  crossAxisSpacing: 16.w,
                  mainAxisSpacing: 16.h,
                  mainAxisExtent: 173.h
                ),
                itemBuilder: (context, index) {
                  return _ConsultationTypeWidget(
                    consultationType: ConsultationType.values[index],
                  );
                },
                itemCount: ConsultationType.values.length,
              ),
            ),
            BlocBuilder<EventSchedulingCubit, EventSchedulingState>(
              builder: (context, state) {
                return AppCommonButtonContainer(
                  text: AppLocalizations.of(context).eventSchedulingContinueButton,
                  onPressed: () {
                    context
                        .read<EventSchedulingCubit>()
                        .pickConsultationTypeContinueButtonPressed();
                  },
                  borderRadius: BorderRadius.circular(16.r),
                  isDisabled: state.selectedConsultationType == null,
                );
              },
            ),
            10.verticalSpace,
            StepIndicator(index: 1, totalSteps: 6),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }
}

class _ConsultationTypeWidget extends StatelessWidget {
  final ConsultationType consultationType;

  const _ConsultationTypeWidget({required this.consultationType});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EventSchedulingCubit, EventSchedulingState>(
      builder: (context, state) {
        return GestureDetector(
          onTap: () {
            context.read<EventSchedulingCubit>().selectConsultationType(
              consultationType,
            );
          },
          child: Container(
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(
              border:
                  state.selectedConsultationType == consultationType
                      ? Border.all(
                        width: 2,
                        color: AppColors.primaryColor,
                        strokeAlign: BorderSide.strokeAlignInside,
                      )
                      : null,
              borderRadius: BorderRadius.circular(18.r),
              image: DecorationImage(
                image: AssetImage(consultationType.imagePath),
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
                      padding: EdgeInsets.only(left: 12.w, top: 12.h),
                      child:
                          state.selectedConsultationType == consultationType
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
                    bottom: Radius.circular(16.r),
                  ),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                    child: Container(
                      height: 46.h,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.primaryText.withAlpha(76),
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(16.r),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // SvgIcon(
                          //   assetPath: consultationType.iconPath,
                          //   height: 16.h,
                          // ),
                          // 8.horizontalSpace,
                          Text(
                            consultationType.title,
                            style: AppTextStyleSU.semiBold18(
                              AppColors.textWhiteColor,
                            ),
                          ),
                        ],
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
