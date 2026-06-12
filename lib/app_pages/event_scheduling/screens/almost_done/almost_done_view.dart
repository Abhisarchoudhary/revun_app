import 'dart:ui' as ui;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_cubit.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_state.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

class AlmostDoneView extends StatefulWidget {
  const AlmostDoneView({super.key});

  @override
  State<AlmostDoneView> createState() => _AlmostDoneViewState();
}

class _AlmostDoneViewState extends State<AlmostDoneView> {
  late Uint8List markerIcon;
  bool _markerLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadMarkerIcon();
  }

  Future<Uint8List> _getResizedMarkerIcon(
    String assetPath,
    double width,
    double height,
  ) async {
    final ByteData byteData = await rootBundle.load(assetPath);
    final codec = await ui.instantiateImageCodec(
      byteData.buffer.asUint8List(),
      targetWidth: width.toInt(),
      targetHeight: height.toInt(),
    );
    final frame = await codec.getNextFrame();
    final image = frame.image;

    final byteDataResized = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    final resizedBytes = byteDataResized!.buffer.asUint8List();

    return resizedBytes;
  }

  Future<void> _loadMarkerIcon() async {
    try {
      markerIcon = await _getResizedMarkerIcon(
        ImagePath.addPropertyPin,
        10,
        16,
      );
      if (mounted) {
        setState(() {
          _markerLoaded = true;
        });
      }
    } catch (e) {
      print('Error loading marker icon: $e');
      // Set a default icon or handle error
      if (mounted) {
        setState(() {
          _markerLoaded = true; // Mark as loaded even in case of error
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        titleText: AppLocalizations.of(context).eventSchedulingScheduleTitle,
        iconHeight: 40,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: BlocBuilder<EventSchedulingCubit, EventSchedulingState>(
          builder: (context, state) {
            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      16.verticalSpace,
                      RichText(
                        text: TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).eventSchedulingAlmostDoneJust,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.primaryText,
                          ),
                          children: [
                            TextSpan(
                              text: AppLocalizations.of(
                                context,
                              ).eventSchedulingAlmostDoneCheck,
                              style: AppTextStyleSU.semiBold24(
                                AppColors.blueSegment2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      24.verticalSpace,
                      InfoRow(
                        iconPath:
                            state.selectedMeetType == MeetType.inPerson
                                ? ImagePath.personIcon
                                : ImagePath.virtualIcon,
                        text:
                            state.selectedMeetType == MeetType.inPerson
                                ? AppLocalizations.of(
                                  context,
                                ).eventSchedulingInPersonConsultation
                                : AppLocalizations.of(
                                  context,
                                ).eventSchedulingVirtualConsultation,
                      ),
                      8.verticalSpace,
                      InfoRow(
                        iconPath: ImagePath.calenderIcon,
                        text: DateFormat(
                          "EEEE, MMMM d, yyyy",
                        ).format(state.selectedDateTime!),
                      ),
                      8.verticalSpace,
                      InfoRow(
                        iconPath: ImagePath.clockIcon,
                        text: DateFormat("jm").format(state.selectedTimeSlot!),
                      ),
                      24.verticalSpace,
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24.r),
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            Image.asset(
                              state.selectedConsultationType!.imagePath,
                              height: 256.h,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                            ClipRRect(
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryText.withOpacity(.3),
                                  ),
                                  height: 42.h,
                                  width: double.infinity,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // SvgIcon(
                                      //   assetPath:
                                      //       state
                                      //           .selectedConsultationType!
                                      //           .iconPath,
                                      //   width: 16.w,
                                      //   height: 16.h,
                                      // ),
                                      // 8.horizontalSpace,
                                      Text(
                                        "Consultation - ${state.selectedConsultationType!.title}",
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
                      24.verticalSpace,
                      Text(
                          AppLocalizations.of(
                            context,
                          ).eventSchedulingLocationDetails,
                          style: AppTextStyleSU.semiBold18(
                            AppColors.primaryText,
                          ),
                      ),
                      12.verticalSpace,
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(top: 3.h),
                            child: SvgIcon(
                              assetPath: ImagePath.mapOutlinePinIcon,
                              color: AppColors.primaryColor,
                              width: 14.w,
                              height: 14.h,
                            ),
                          ),
                          6.horizontalSpace,
                          Expanded(
                            child: Text(
                              // "$addressLine1$addressLine2",
                              AppLocalizations.of(
                                context,
                              ).eventSchedulingSampleLocationAddress,
                              style: AppTextStyleSU.regular18(
                                AppColors.primaryText,
                                textHeight: 24/18,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      24.verticalSpace,
                      Text(AppLocalizations.of(context).eventSchedulingMeetingWith,style: AppTextStyleSU.semiBold18(AppColors.primaryText),),
                      12.verticalSpace,
                      Row(
                        children: [
                          Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              Container(
                                margin: EdgeInsets.all(1),
                                height: 40.h,
                                width: 40.w,
                                clipBehavior: Clip.hardEdge,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.blueSegment2.withAlpha(150),
                                ),
                                child: Image.network(
                                  //TODO: fix owner image
                                  // data?.propertyDetails2?.owner?.ownerImage ??
                                  "https://images.unsplash.com/flagged/photo-1570612861542-284f4c12e75f",
                                  fit: BoxFit.cover,
                                ),
                              ),
                              //TODO: fix verified icon
                              // if (data?.propertyDetails2?.owner?.verified == true)
                              SvgIcon(
                                assetPath: ImagePath.verifiedBlueIcon,
                                width: 16.w,
                                height: 16.h,
                              ),
                            ],
                          ),
                          8.horizontalSpace,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                // state.data?.propertyDetails2?.owner?.name ?? '-',
                                "Mark A.",
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.primaryText,
                                ),
                              ),
                              4.verticalSpace,
                              Text(
                                // data?.propertyDetails2?.owner?.type ??
                                AppLocalizations.of(
                                  context,
                                ).eventSchedulingFinanceSpecialist,
                                style: AppTextStyleSU.regular14(
                                  AppColors.subTextColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      10.verticalSpace,
                      // if(state.selectedMeetType != MeetType.inPerson) ... [
                      //   RichText(text: TextSpan(
                      //     children: [
                      //       TextSpan(text: "You can join the meeting from the Event section on ",style: AppTextStyleSU.regular15(AppColors.primaryText,textHeight: 1.25),),
                      //       TextSpan(text: "Tuesday, July 5th, 2025, at 10:30 a.m. \n \n",style: AppTextStyleSU.semiBold16(AppColors.primaryText,textHeight: 1.25),),
                      //       TextSpan(text: "Just click '",style: AppTextStyleSU.regular16(AppColors.primaryText,textHeight: 1.25),),
                      //       TextSpan(text: "Join Meeting Now",style: AppTextStyleSU.semiBold16(AppColors.primaryText,textHeight: 1.25),),
                      //       TextSpan(text: "' at that time, and you'll be connected with your representative.",style: AppTextStyleSU.regular15(AppColors.primaryText,textHeight: 1.25),),
                      //
                      //     ]
                      //   ),),
                      // ]
                    ],
                  ),
                ),
                BlocBuilder<EventSchedulingCubit, EventSchedulingState>(
                  builder: (context, state) {
                    return AppCommonButtonContainer(
                      text: AppLocalizations.of(
                        context,
                      ).eventSchedulingScheduleButton,
                      onPressed: () {
                        context.read<EventSchedulingCubit>().createEvent().then((value) {
                          if(value != null){
                            showDialog(
                              context: context,
                              builder: (context) {
                                return _Dialog();
                              },
                            );
                          }
                        },);

                      },
                      borderRadius: BorderRadius.circular(16.r),
                    );
                  },
                ),
                10.verticalSpace,
                StepIndicator(index: 6, totalSteps: 6),
                24.verticalSpace,
              ],
            );
          },
        ),
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  final String iconPath;
  final String text;

  const InfoRow({super.key, required this.iconPath, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SvgIcon(assetPath: iconPath, width: 16.w, height: 16.h),
        8.horizontalSpace,
        Text(text, style: AppTextStyleSU.regular18(AppColors.primaryText)),
      ],
    );
  }
}

class _Dialog extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EventSchedulingCubit, EventSchedulingState>(
      builder: (context, state) {
        return SizedBox.expand(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withAlpha(25),
              ),
              child: Center(
                child: Container(
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    color: AppColors.textWhiteColor,
                    borderRadius: BorderRadius.circular(24.r),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x4D20364D),
                        blurRadius: 20.r,
                        offset: Offset.zero,
                      ),
                    ],
                  ),
                  margin: EdgeInsets.all(16.w),
                  padding: EdgeInsets.all(20.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppLocalizations.of(context).eventSchedulingWoohoo,
                        style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                      ),
                      16.verticalSpace,
                      FittedBox(
                        child: Text(
                          AppLocalizations.of(
                            context,
                          ).eventSchedulingConsultationScheduledSuccess,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                            textHeight: 20 / 16,
                          ),
                        ),
                      ),
                      24.verticalSpace,
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16.r),
                        child: Image.asset(
                          state.selectedConsultationType!.imagePath,
                          height: 101.h,
                          width: 120.w,
                          fit: BoxFit.cover,
                        ),
                      ),
                      24.verticalSpace,
                      RichText(
                        text: TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).eventSchedulingConfirmWithin24Hours,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                            textHeight: 20 / 16,
                          ),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      24.verticalSpace,
                      RichText(
                        text: TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).eventSchedulingStartingPrefix,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                            textHeight: 20 / 16,
                          ),
                          children: [
                            TextSpan(
                              text: DateFormat(
                                "EEEE, MMMM d, y",
                              ).format(state.selectedDateTime!),
                              style: AppTextStyleSU.semiBold16(
                                AppColors.primaryText,
                                textHeight: 20 / 16,
                              ),
                            ),
                            TextSpan(
                              text: AppLocalizations.of(
                                context,
                              ).eventSchedulingReminderSuffix,
                              style: AppTextStyleSU.regular16(
                                AppColors.primaryText,
                                textHeight: 20 / 16,
                              ),
                            ),
                          ],
                        ),

                        textAlign: TextAlign.center,
                      ),
                      24.verticalSpace,
                      Material(
                        child: AppCommonButtonContainer(
                          onPressed: () {
                            NavigationService.navigatePopUntil(
                              AppRoutes.yourTourView,
                            );
                          },
                          height: 50.h,
                          text: AppLocalizations.of(
                            context,
                          ).eventSchedulingDoneButton,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
