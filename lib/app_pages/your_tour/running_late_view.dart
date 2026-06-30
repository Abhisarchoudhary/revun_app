import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/properties/widgets/location_permission_widget.dart';
import 'package:revun/app_pages/your_tour/cubit/your_tour_cubit.dart';
import 'package:revun/app_pages/your_tour/cubit/your_tour_state.dart';
import 'package:revun/app_pages/your_tour/widgets/tour_status_label.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_common_outline_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

class RunningLateView extends StatefulWidget {
  final Tour tour;

  const RunningLateView({super.key, required this.tour});

  @override
  State<RunningLateView> createState() => _RunningLateViewState();
}

class _RunningLateViewState extends State<RunningLateView> {
  // Hide the "Share location" button once location permission is granted
  // (the user has already shared their location).
  final ValueNotifier<bool> _showShareLocationNotifier = ValueNotifier(true);

  @override
  void initState() {
    context.read<YourTourCubit>().selectTime(null);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshShareLocationVisibility();
    });
    super.initState();
  }

  @override
  void dispose() {
    _showShareLocationNotifier.dispose();
    super.dispose();
  }

  // Check-only: hides the Share location button when permission is already
  // granted. The actual request happens on tap (_onCurrentLocationSelected).
  Future<void> _refreshShareLocationVisibility() async {
    final permission = await Geolocator.checkPermission();
    final granted =
        permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
    _showShareLocationNotifier.value = !granted;
  }

  Future<void> _onCurrentLocationSelected() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      // return null;
    }

    // Check location permission
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ShowAppMessage.showToast(
          AppLocalizations.of(context).runningLateLocationPermissionDenied,
          type: ToastType.error,
        );
        return; // Permission denied
      }
    }

    if (permission == LocationPermission.deniedForever) {
      showDialog(
        context: NavigationService.context,
        builder: (context) => LocationPermissionWidget(),
      ).then((value) async {
        LocationPermission newPermission = await Geolocator.checkPermission();
        if (newPermission == LocationPermission.whileInUse ||
            newPermission == LocationPermission.always) {
          // onCurrentLocationSelected(googleMapController);
        }
      });
      return; // Permission permanently denied
    }
    // Get current position
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    if (position != null) {
      // Shared — keep the button hidden if the user returns to this screen.
      _showShareLocationNotifier.value = false;
      NavigationService.goBack;
      ShowAppMessage.showToast(
        AppLocalizations.of(context).runningLateLocationRetrieved,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<YourTourCubit, YourTourState>(
      builder: (context, state) {
        final timeSlots = List.generate(6, (i) {
          final time = widget.tour.date!.add(Duration(minutes: 5 * (i + 1)));
          return time;
        });
        return Scaffold(
          appBar: CommonAppbar(
            title: AppLocalizations.of(context).runningLateTitle,
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              8.verticalSpace,
              SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    Stack(
                      fit: StackFit.loose,
                      alignment: AlignmentDirectional.bottomStart,
                      children: [
                        Image(
                          image:
                              widget.tour.property?.thumbnailImage == null
                                  ? const AssetImage(ImagePath.tourTempImage1)
                                  : NetworkImage(
                                        widget.tour.property!.thumbnailImage!,
                                      )
                                      as ImageProvider,
                          height: 329.h,
                          width: double.infinity,
                          fit: BoxFit.fill,
                        ),
                        Positioned(
                          bottom: 0,
                          child: ClipRRect(
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                              child: Container(
                                height: 76.h,
                                width: MediaQuery.of(context).size.width,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 16.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.iconOverlayColor,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        SvgPicture.string(
                                          '''<svg width="14" height="16" viewBox="0 0 14 16" fill="none" xmlns="http://www.w3.org/2000/svg">
                                <path d="M3.11111 7.2H4.66667V8.8H3.11111V7.2ZM14 3.2V14.4C14 15.28 13.3 16 12.4444 16H1.55556C1.143 16 0.747335 15.8314 0.455612 15.5314C0.163888 15.2313 0 14.8243 0 14.4L0.00777777 3.2C0.00777777 2.32 0.692222 1.6 1.55556 1.6H2.33333V0H3.88889V1.6H10.1111V0H11.6667V1.6H12.4444C13.3 1.6 14 2.32 14 3.2ZM1.55556 4.8H12.4444V3.2H1.55556V4.8ZM12.4444 14.4V6.4H1.55556V14.4H12.4444ZM9.33333 8.8H10.8889V7.2H9.33333V8.8ZM6.22222 8.8H7.77778V7.2H6.22222V8.8Z" fill="white"/>
                                </svg>
                                ''',
                                          colorFilter: const ColorFilter.mode(
                                            Colors.white,
                                            BlendMode.srcIn,
                                          ),
                                          height: 16.h,
                                          fit: BoxFit.fitWidth,
                                          width: 16.w,
                                        ),
                                        4.horizontalSpace,
                                        Text(
                                          // DateFormat('dd/MM/yyyy').parse(time.toString()).toString(), // Shows "15 May" instead of full date
                                          DateFormat(
                                            'EEE, MMM d',
                                          ).format(widget.tour.date!),
                                          // Shows "15 May" instead of full date
                                          // "Hello",
                                          style:
                                              widget.tour.status ==
                                                      PropertyScheduleStatus
                                                          .cancelled
                                                  ? AppTextStyleSU.semiBold16(
                                                    AppColors.textWhiteColor,
                                                  ).copyWith(
                                                    decoration:
                                                        TextDecoration
                                                            .lineThrough,
                                                    decorationColor:
                                                        Colors.white,
                                                  )
                                                  : AppTextStyleSU.semiBold16(
                                                    AppColors.textWhiteColor,
                                                  ),
                                        ),
                                        8.horizontalSpace,
                                        Container(
                                          height: 14.h,
                                          width: 1.5,
                                          color: Colors.grey,
                                        ),
                                        8.horizontalSpace,
                                        SvgPicture.asset(
                                          ImagePath.clockIcon,
                                          colorFilter: const ColorFilter.mode(
                                            Colors.white,
                                            BlendMode.srcIn,
                                          ),
                                          height: 16.h,
                                          width: 16.w,
                                        ),
                                        8.horizontalSpace,
                                        Text(
                                          DateFormat(
                                            'hh:mm a',
                                          ).format(widget.tour.date!),
                                          style:
                                              widget.tour.status ==
                                                      PropertyScheduleStatus
                                                          .cancelled
                                                  ? AppTextStyleSU.semiBold16(
                                                    AppColors.textWhiteColor,
                                                  ).copyWith(
                                                    decoration:
                                                        TextDecoration
                                                            .lineThrough,
                                                    decorationColor:
                                                        Colors.white,
                                                  )
                                                  : AppTextStyleSU.semiBold16(
                                                    AppColors.textWhiteColor,
                                                  ),
                                        ),
                                      ],
                                    ),
                                    12.verticalSpace,
                                    Row(
                                      children: [
                                        SvgPicture.asset(
                                          ImagePath.mapPinIcon,
                                          colorFilter: const ColorFilter.mode(
                                            Colors.white,
                                            BlendMode.srcIn,
                                          ),
                                          height: 14.h,
                                          width: 11.w,
                                        ),
                                        4.horizontalSpace,
                                        Expanded(
                                          child: Text(
                                            widget.tour.property?.address ?? '',
                                            style: AppTextStyleSU.regular16(
                                              AppColors.textWhiteColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 16.h,
                          left: 16.w,
                          child: TourStatusLabel(
                            status: widget.tour.propertyScheduleStatus,
                          ),
                        ),
                        Positioned(
                          top: 16.h,
                          right: 16.w,
                          child: ClipRRect(
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryText.withAlpha(76),
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                                child: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).runningLateTourBadge,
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
                    8.verticalSpace,
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    20.verticalSpace,
                    Text(
                      AppLocalizations.of(context).runningLateArrivalQuestion,
                      style: AppTextStyleSU.semiBold18(
                        AppColors.primaryText,
                        textHeight: 1.15,
                      ),
                    ),
                    12.verticalSpace,
                    Text(
                      AppLocalizations.of(context).runningLateExtendInfo,
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 20 / 14,
                      ),
                    ),
                    24.verticalSpace,
                    GridView.builder(
                      shrinkWrap: true,
                      itemCount: 3,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisExtent: 44.h,
                        crossAxisSpacing: 24.w,
                        mainAxisSpacing: 16.h,
                      ),
                      itemBuilder: (context, index) {
                        return InkWell(
                          borderRadius: BorderRadius.circular(16.r),
                          onTap: () {
                            context.read<YourTourCubit>().selectTime(
                              timeSlots[index],
                            );
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16.r),
                              color:
                                  timeSlots[index] ==
                                          state.runningLateSelectedTime
                                      ? AppColors.newPrimaryColor.withValues(
                                        alpha: 0.04,
                                      )
                                      : null,
                              border: Border.all(
                                color:
                                    timeSlots[index] ==
                                            state.runningLateSelectedTime
                                        ? AppColors.newPrimaryColor
                                        : AppColors.fieldBorderColor,
                                width: 1.5,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                DateFormat('hh:mm a').format(timeSlots[index]),
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryText,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              Spacer(),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.h),
                child: ValueListenableBuilder<bool>(
                  valueListenable: _showShareLocationNotifier,
                  builder: (context, showShareLocation, _) {
                    return Row(
                      children: [
                        // Only shown until the user grants permission / shares.
                        if (showShareLocation) ...[
                          Expanded(
                            child: AppCommonOutlineButton(
                              text: "",
                              borderColor: AppColors.newPrimaryColor,
                              onPressed: () {
                                _onCurrentLocationSelected();
                              },
                              padding: EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 15,
                              ),
                              borderRadius: BorderRadius.circular(16.r),
                              child: Row(
                                children: [
                                  SvgIcon(
                                    assetPath: ImagePath.currentLocationIcon,
                                    height: 20,
                                    width: 20,
                                    color: AppColors.newPrimaryColor,
                                  ),
                                  8.horizontalSpace,
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    ).runningLateShareLocation,
                                    style: AppTextStyleSU.semiBold15(
                                      AppColors.newPrimaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          16.horizontalSpace,
                        ],
                        Expanded(
                          child: AppCommonButton(
                            isDisabled: state.runningLateSelectedTime == null,
                            height: 50.h,
                            width: double.infinity,
                            backgroundColor: AppColors.newPrimaryColor,
                            borderColor: AppColors.newPrimaryColor,
                            text:
                                AppLocalizations.of(context).runningLateConfirm,
                            onPressed: () {
                              if (state.runningLateSelectedTime != null) {
                                context
                                    .read<YourTourCubit>()
                                    .runningLateTourUpdate(
                                      context,
                                      widget.tour,
                                    );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      AppLocalizations.of(
                                        context,
                                      ).runningLateSelectTimeSlot,
                                    ),
                                    backgroundColor: AppColors.primaryColor,
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              24.verticalSpace,
            ],
          ),
        );
      },
    );
  }
}
