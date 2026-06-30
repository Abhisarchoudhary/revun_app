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
                      SvgPicture.string(
                        state.selectedTourType == TourType.inPerson
                            ? '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9.00038 11.25C6.62282 11.25 4.50847 12.398 3.16237 14.1795C2.87265 14.5629 2.7278 14.7546 2.73253 15.0137C2.7362 15.2139 2.8619 15.4664 3.0194 15.59C3.22327 15.75 3.50578 15.75 4.0708 15.75H13.93C14.495 15.75 14.7775 15.75 14.9814 15.59C15.1389 15.4664 15.2646 15.2139 15.2682 15.0137C15.273 14.7546 15.1281 14.5629 14.8384 14.1795C13.4923 12.398 11.3779 11.25 9.00038 11.25Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.00038 9C10.8643 9 12.3754 7.48896 12.3754 5.625C12.3754 3.76104 10.8643 2.25 9.00038 2.25C7.13642 2.25 5.62538 3.76104 5.62538 5.625C5.62538 7.48896 7.13642 9 9.00038 9Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''
                            : '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_35317_128133)">
<path d="M17 9C17 13.4183 13.4183 17 9 17C7.93587 17 6.92027 16.7922 5.99155 16.4151C5.8138 16.3429 5.72493 16.3068 5.65308 16.2907C5.58281 16.2749 5.5308 16.2692 5.45878 16.2691C5.38516 16.2691 5.30497 16.2825 5.14458 16.3092L1.98201 16.8363C1.65083 16.8915 1.48524 16.9191 1.3655 16.8678C1.2607 16.8228 1.17718 16.7393 1.13223 16.6345C1.08087 16.5148 1.10847 16.3492 1.16367 16.018L1.69076 12.8554C1.71749 12.695 1.73086 12.6148 1.73085 12.5412C1.73084 12.4692 1.72508 12.4172 1.70933 12.3469C1.69323 12.2751 1.65713 12.1862 1.58494 12.0085C1.20777 11.0797 1 10.0641 1 9C1 4.58172 4.58172 1 9 1C13.4183 1 17 4.58172 17 9Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M11 9.5L12.445 10.463C13.13 10.92 13.472 11.148 13.735 11.007C14 10.865 14 10.454 14 9.631V8.37C14 7.547 14 7.136 13.736 6.994C13.472 6.854 13.13 7.081 12.446 7.537L11 8.5M11 9.5V8.5M11 9.5C11 10.435 11 10.902 10.799 11.25C10.6674 11.478 10.478 11.6674 10.25 11.799C9.902 12 9.435 12 8.5 12H8C6.586 12 5.879 12 5.44 11.56C5 11.122 5 10.415 5 9C5 7.585 5 6.879 5.44 6.44C5.878 6 6.585 6 8 6H8.5C9.435 6 9.902 6 10.25 6.201C10.478 6.33265 10.6674 6.52199 10.799 6.75C11 7.098 11 7.565 11 8.5" stroke="#001D3D" stroke-width="1.5" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_35317_128133">
<rect width="18" height="18" fill="white"/>
</clipPath>
</defs>
</svg>
''',
                      ),
                      8.horizontalSpace,
                      Text(
                        state.selectedTourType == TourType.inPerson
                            ? AppLocalizations.of(
                              context,
                            ).scheduleTourInPersonTour
                            : AppLocalizations.of(
                              context,
                            ).scheduleTourVirtualTour,
                        style: AppTextStyleSU.regular18(AppColors.primaryText),
                      ),
                    ],
                  ),
                  10.verticalSpace,
                  Row(
                    children: [
                      SvgPicture.string(
                        '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15.75 6.6H2.25M15.75 6.6V12.9C15.75 14.1601 15.75 14.7902 15.5048 15.2715C15.289 15.6948 14.9448 16.039 14.5215 16.2548C14.0402 16.5 13.4101 16.5 12.15 16.5H5.85C4.58988 16.5 3.95982 16.5 3.47852 16.2548C3.05516 16.039 2.71095 15.6948 2.49524 15.2715C2.25 14.7902 2.25 14.1601 2.25 12.9V6.6M15.75 6.6C15.75 5.33988 15.75 4.70982 15.5048 4.22852C15.289 3.80516 14.9448 3.46095 14.5215 3.24524C14.0402 3 13.4101 3 12.15 3H5.85C4.58988 3 3.95982 3 3.47852 3.24524C3.05516 3.46095 2.71095 3.80516 2.49524 4.22852C2.25 4.70982 2.25 5.33988 2.25 6.6M12 1.5V3M6 1.5V3" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M5.25 9.33301C5.37681 9.33301 5.46969 9.37268 5.5498 9.45215C5.62859 9.53039 5.66788 9.62191 5.66699 9.74805C5.66599 9.87731 5.62535 9.97117 5.54688 10.0508C5.47105 10.1277 5.3807 10.1675 5.25195 10.167H5.25C5.12168 10.167 5.03 10.1269 4.95215 10.0488C4.87362 9.97002 4.83331 9.87728 4.83301 9.74902C4.83275 9.62215 4.87243 9.53066 4.95117 9.45215C5.03067 9.37292 5.12309 9.33301 5.25 9.33301Z" stroke="#001D3D" stroke-width="0.666667"/>
<path d="M9 9.33301C9.12681 9.33301 9.21969 9.37268 9.2998 9.45215C9.37859 9.53039 9.41788 9.62191 9.41699 9.74805C9.41599 9.87731 9.37535 9.97117 9.29688 10.0508C9.22105 10.1277 9.1307 10.1675 9.00195 10.167H9C8.87168 10.167 8.78 10.1269 8.70215 10.0488C8.62362 9.97002 8.58331 9.87728 8.58301 9.74902C8.58275 9.62215 8.62243 9.53066 8.70117 9.45215C8.78067 9.37292 8.87309 9.33301 9 9.33301Z" stroke="#001D3D" stroke-width="0.666667"/>
<path d="M12.75 9.33301C12.8768 9.33301 12.9697 9.37268 13.0498 9.45215C13.1286 9.53039 13.1679 9.62191 13.167 9.74805C13.166 9.87731 13.1254 9.97117 13.0469 10.0508C12.971 10.1277 12.8807 10.1675 12.752 10.167H12.75C12.6217 10.167 12.53 10.1269 12.4521 10.0488C12.3736 9.97002 12.3333 9.87728 12.333 9.74902C12.3327 9.62215 12.3724 9.53066 12.4512 9.45215C12.5307 9.37292 12.6231 9.33301 12.75 9.33301Z" stroke="#001D3D" stroke-width="0.666667"/>
</svg>
''',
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
                      SvgPicture.string(
                        '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_35098_162468)">
<path d="M9 4.5V9L12 10.5M16.5 9C16.5 13.1421 13.1421 16.5 9 16.5C4.85786 16.5 1.5 13.1421 1.5 9C1.5 4.85786 4.85786 1.5 9 1.5C13.1421 1.5 16.5 4.85786 16.5 9Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_35098_162468">
<rect width="18" height="18" fill="white"/>
</clipPath>
</defs>
</svg>''',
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
                                              text:
                                                  AppLocalizations.of(
                                                    context,
                                                  ).scheduleTourPerMonth,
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
                    AppLocalizations.of(
                      context,
                    ).scheduleTourLocationDetailsLabel,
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
                      text:
                          AppLocalizations.of(
                            context,
                          ).scheduleTourScheduledPrefix,
                      style: AppTextStyleSU.semiBold20(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                      children: [
                        TextSpan(
                          text:
                              AppLocalizations.of(
                                context,
                              ).scheduleTourScheduledSuccessfully,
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
                      text:
                          AppLocalizations.of(
                            context,
                          ).scheduleTourConfirmWithin24Hours,
                      style: AppTextStyleSU.semiBold16(
                        AppColors.primaryText,
                        textHeight: 20 / 16,
                      ),
                      children: [
                        TextSpan(
                          text:
                              AppLocalizations.of(
                                context,
                              ).scheduleTourAvoidCancellationSuffix,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                            textHeight: 20 / 16,
                          ),
                        ),
                        TextSpan(
                          text:
                              AppLocalizations.of(
                                context,
                              ).scheduleTourStartingPrefix,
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
                              AppLocalizations.of(
                                context,
                              ).scheduleTourReminderNotificationSuffix,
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
                            text:
                                AppLocalizations.of(
                                  context,
                                ).scheduleTourTourDetailsButton,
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
                            text:
                                AppLocalizations.of(
                                  context,
                                ).scheduleTourDoneButton,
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
