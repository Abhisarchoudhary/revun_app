part of '../schedule_tour_view.dart';

class JustCheckWidget extends StatelessWidget {
  const JustCheckWidget({super.key, required this.useThreeStep, this.tourId});

  final bool useThreeStep;
  final String? tourId;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ScheduleTourCubit, ScheduleTourState>(
      listenWhen: (previous, current) {
        return previous.justCheckLoading != current.justCheckLoading;
      },
      listener: (context, state) async {
        if (state.justCheckLoading) {
          // Show loading indicator
          ///show success dialog here
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) {
              return _Dialog(
                selectedDate: state.selectedDate,
                propertyImage: state.propertyDetails?.data?.thumbnailUrl,
                tour: state.createTourResponse?.data,
              );
            },
          );
        } else {
          var tour = state.createTourResponse?.data?.copyWith(
            property: Property(
              id: state.propertyDetails!.data!.id,
              latitude: state.propertyDetails?.data?.latitude ?? "43.666906",
              longitude: state.propertyDetails?.data?.longitude ?? "-79.388265",
              address: state.propertyDetails!.data!.address,
              city: state.propertyDetails!.data!.city,
              thumbnailImage: state.propertyDetails!.data!.thumbnailUrl,
            ),
          );
          print("tour ==>> ${tour?.toJson()}");
          NavigationService.navigateToReplacementAndRemove(
            AppRoutes.propertiesMapView,
            argument: tour,
          );
        }
      },
      builder: (context, state) {
        final data = state.propertyDetails?.data;
        final addressLine1 = data?.address ?? '';
        final List<dynamic> addressParts =
            [
              data?.city.toString(),
              data?.province.toString(),
              data?.postalCode.toString(),
            ].where((e) => e != null && e.trim().isNotEmpty).toList();
        final addressLine2 = addressParts.join(', ');
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  24.verticalSpace,
                  Row(
                    children: [
                      SvgIcon(
                        assetPath:
                            state.selectedTourType == TourType.inPerson
                                ? ImagePath.personIcon
                                : ImagePath.virtualIcon,
                        width: 16.w,
                        height: 16.h,
                      ),
                      8.horizontalSpace,
                      Text(
                        state.selectedTourType == TourType.inPerson
                            ? AppLocalizations.of(context).scheduleTourInPersonTour
                            : AppLocalizations.of(context).scheduleTourVirtualTour,
                        style: AppTextStyleSU.regular18(AppColors.primaryText),
                      ),
                    ],
                  ),
                  10.verticalSpace,
                  Row(
                    children: [
                      SvgIcon(
                        assetPath: ImagePath.calenderIcon,
                        width: 16.w,
                        height: 16.h,
                      ),
                      8.horizontalSpace,
                      Text(
                        DateFormat(
                          "EEEE, MMMM d, y",
                        ).format(state.selectedDate!),
                        style: AppTextStyleSU.regular18(AppColors.primaryText),
                      ),
                    ],
                  ),
                  10.verticalSpace,
                  Row(
                    children: [
                      SvgIcon(
                        assetPath: ImagePath.clockIcon,
                        width: 16.w,
                        height: 16.h,
                      ),
                      8.horizontalSpace,
                      Text(
                        "${DateFormat("h:mm a").format(state.selectedTimeSlot!)} (Local Time)",
                        style: AppTextStyleSU.regular18(AppColors.primaryText),
                      ),
                    ],
                  ),
                  24.verticalSpace,
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: Stack(
                      children: [
                        Image(
                          image:
                              data?.thumbnailUrl != null
                                  ? NetworkImage(data?.thumbnailUrl!)
                                  : AssetImage(ImagePath.propertyTempImage2),
                          height: 256.h,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: ClipRRect(
                            child: BackdropFilter(
                              filter: ImageFilter.blur(
                                sigmaX: 7.1,
                                sigmaY: 7.1,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                width: MediaQuery.of(context).size.width,
                                decoration: BoxDecoration(
                                  color: AppColors.iconOverlayColor,
                                ),
                                child: Row(
                                  children: [
                                    Align(
                                      alignment: Alignment.topRight,
                                      child: RichText(
                                        text: TextSpan(
                                          text: "\$${data?.price ?? ''}",
                                          // "\$${NumberFormat('#,###').format(data.price)}",
                                          style: AppTextStyleSU.semiBold24(
                                            AppColors.textWhiteColor,
                                          ),
                                          children: [
                                            TextSpan(
                                              text: AppLocalizations.of(context).scheduleTourPerMonth,
                                              style: AppTextStyleSU.regular16(
                                                AppColors.textWhiteColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Spacer(),
                                    SvgPicture.asset(
                                      ImagePath.propertyBadIcon,
                                      height: 32.h,
                                      width: 32.w,
                                    ),
                                    4.horizontalSpace,
                                    Text(
                                      removeTrailingZeros(
                                        data?.bedrooms.toString(),
                                      ),
                                      style: AppTextStyleSU.regular18(
                                        AppColors.textWhiteColor,
                                      ),
                                    ),
                                    16.horizontalSpace,
                                    SvgPicture.asset(
                                      ImagePath.propertyBathIcon,
                                      height: 32.h,
                                      width: 32.w,
                                    ),
                                    4.horizontalSpace,
                                    Text(
                                      removeTrailingZeros(
                                        data?.bathrooms.toString(),
                                      ),
                                      style: AppTextStyleSU.regular18(
                                        AppColors.textWhiteColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  24.verticalSpace,
                  Text(
                    AppLocalizations.of(context).scheduleTourLocationDetailsLabel,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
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
                          "$addressLine1\n$addressLine2",
                          style: AppTextStyleSU.regular18(
                            AppColors.primaryText,
                            textHeight: 1.33,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  24.verticalSpace,
                  Text(
                    AppLocalizations.of(context).scheduleTourMeetingWithLabel,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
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
                            "Kevin V",
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                            ),
                          ),
                          4.verticalSpace,
                          Text(
                            // data?.propertyDetails2?.owner?.type ??
                            AppLocalizations.of(context).scheduleTourAgentRole,
                            style: AppTextStyleSU.regular14(
                              AppColors.subTextColor,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Image.asset(
                        "assets/images/move_smart_rentals.png",
                        width: 48,
                        height: 48,
                      ),
                    ],
                  ),
                  10.verticalSpace,
                ],
              ),
            ),
            AppCommonButtonContainer(
              onPressed: () {
                context.read<ScheduleTourCubit>().continueToNextStep4(
                  context,
                  useThreeStep,
                  tourId: tourId,
                );
              },
              text: AppLocalizations.of(context).scheduleTourConfirmTourButton,
              backgroundColor: AppColors.newPrimaryColor,
              fontStyle: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
              borderRadius: BorderRadius.circular(16.r),
            ),
          ],
        );
      },
    );
  }
}

class _Dialog extends StatelessWidget {
  final DateTime? selectedDate;
  final String? propertyImage;
  final Tour? tour;

  const _Dialog({this.selectedDate, this.propertyImage, this.tour});

  @override
  Widget build(BuildContext context) {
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
                  RichText(
                    text: TextSpan(
                      text: AppLocalizations.of(context).scheduleTourScheduledPrefix,
                      style: AppTextStyleSU.semiBold20(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(context).scheduleTourScheduledSuccessfully,
                          style: AppTextStyleSU.semiBold20(
                            AppColors.newPrimaryColor,
                            textHeight: 20 / 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  24.verticalSpace,
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: Image(
                      image:
                          propertyImage.isNullOrEmpty == true
                              ? AssetImage(ImagePath.propertyTempImage2)
                              : NetworkImage(propertyImage!) as ImageProvider,
                      height: 142.h,
                      width: 200.w,
                      fit: BoxFit.cover,
                    ),
                  ),
                  24.verticalSpace,
                  RichText(
                    text: TextSpan(
                      text: AppLocalizations.of(context).scheduleTourConfirmWithin24Hours,
                      style: AppTextStyleSU.semiBold16(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                      children: [
                        TextSpan(
                          text:
                              AppLocalizations.of(context).scheduleTourAvoidCancellationSuffix,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                            textHeight: 20 / 16,
                          ),
                        ),
                        TextSpan(
                          text: AppLocalizations.of(context).scheduleTourStartingPrefix,
                          style: AppTextStyleSU.regular16(
                            AppColors.subTextColor,
                            textHeight: 20 / 16,
                          ),
                        ),
                        TextSpan(
                          text: DateFormat(
                            "EEEE, MMMM d, yyyy",
                          ).format(selectedDate!),
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                            textHeight: 20 / 16,
                          ),
                        ),
                        TextSpan(
                          text:
                              AppLocalizations.of(context).scheduleTourReminderNotificationSuffix,
                          style: AppTextStyleSU.regular16(
                            AppColors.subTextColor,
                            textHeight: 20 / 16,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  24.verticalSpace,
                  SizedBox(
                    width: getScreenWidth() - 150,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Material(
                          child: AppCommonTextButton(
                            onPressed: () {
                              if (tour == null) return;
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => TourDetailsView(
                                        tourId: tour!.id!,
                                        tourStatus:
                                            tour!.propertyScheduleStatus.name,
                                        propertyId: tour!.propertyId,
                                        imagePath:
                                            tour?.property?.thumbnailImage,
                                      ),
                                ),
                                (route) =>
                                    route.settings.name ==
                                    AppRoutes.bottomNavigationBarView,
                              );
                            },
                            height: 50.h,
                            text: AppLocalizations.of(context).scheduleTourTourDetailsButton,
                            fontStyle: AppTextStyleSU.semiBold16(
                              AppColors.primaryColor,
                            ),
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                        const Spacer(),
                        Material(
                          child: AppCommonTextButton(
                            onPressed: () {
                              context
                                  .read<ScheduleTourCubit>()
                                  .closeJustCheckLoading();
                            },
                            height: 50.h,
                            text: AppLocalizations.of(context).scheduleTourDoneButton,
                            fontStyle: AppTextStyleSU.semiBold16(
                              AppColors.newPrimaryColor,
                            ),
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

extension StringExtensions on String? {
  get isNullOrEmpty => this == null || this!.isEmpty;
}
