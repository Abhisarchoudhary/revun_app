import 'dart:ui' as ui;
import 'dart:ui';

import 'package:blur/blur.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';
import 'package:revun/app_pages/event_scheduling/screens/almost_done/almost_done_view.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/config/static_function.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

part '../widgets/payment_confirmation_dialog.dart';

class PropertyAssessmentJustCheckPage extends StatefulWidget {
  const PropertyAssessmentJustCheckPage({super.key});

  @override
  State<PropertyAssessmentJustCheckPage> createState() =>
      _PropertyAssessmentJustCheckPageState();
}

class _PropertyAssessmentJustCheckPageState
    extends State<PropertyAssessmentJustCheckPage> {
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
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyPropertyAssessment,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: BlocBuilder<AddPropertyCubit, AddPropertyState>(
          builder: (context, state) {
            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      8.verticalSpace,
                      Text(
                        AppLocalizations.of(context).addPropertyScheduleEvent,
                        style: AppTextStyleSU.semiBold16(
                          AppColors.lightText,
                          textHeight: 18 / 16,
                        ),
                      ),
                      8.verticalSpace,
                      RichText(
                        text: TextSpan(
                          text:
                              AppLocalizations.of(
                                context,
                              ).addPropertyAlmostDoneJust,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.primaryText,
                          ),
                          children: [
                            TextSpan(
                              text:
                                  AppLocalizations.of(
                                    context,
                                  ).addPropertyAlmostDoneCheck,
                              style: AppTextStyleSU.semiBold24(
                                AppColors.blueSegment2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      20.verticalSpace,
                      InfoRow(
                        iconPath: ImagePath.personIcon,
                        text:
                            AppLocalizations.of(
                              context,
                            ).addPropertyInPersonConsultation,
                      ),
                      10.verticalSpace,
                      InfoRow(
                        iconPath: ImagePath.calenderIcon,
                        text: DateFormat(
                          "EEEE, MMMM d, yyyy",
                        ).format(state.propertyAssessmentData!.assessmentDate!),
                      ),
                      10.verticalSpace,
                      InfoRow(
                        iconPath: ImagePath.clockIcon,
                        text: DateFormat("jm").format(
                          state
                              .propertyAssessmentData!
                              .assessmentTime!
                              .slotDatetime!,
                        ),
                      ),
                      16.verticalSpace,
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24.r),
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            Image.asset(
                              ImagePath.pro,
                              height: 272.h,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                            SizedBox(
                              height: 32.h,
                              width: double.infinity,
                            ).blurred(
                              blur: 10,
                              colorOpacity: 0.24,
                              blurColor: AppColors.primaryColor,
                              borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(24.r),
                                bottomRight: Radius.circular(24.r),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.primaryText.withAlpha(76),
                              ),
                              height: 32.h,
                              width: double.infinity,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SvgIcon(
                                    assetPath: ImagePath.propertyAssessment,
                                    width: 16.w,
                                    height: 16.h,
                                  ),
                                  8.horizontalSpace,
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    ).addPropertyPropertyAssessment,
                                    style: AppTextStyleSU.semiBold16(
                                      AppColors.textWhiteColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      24.verticalSpace,
                      Text(
                        AppLocalizations.of(context).addPropertyLocationDetails,
                        style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                      ),
                      16.verticalSpace,
                      Container(
                        height: 132.h,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24.r),
                          border: Border.all(
                            color: AppColors.lightText,
                            width: 1.5.w,
                          ),
                        ),
                        padding: EdgeInsets.all(10.w),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16.r),
                              child: Builder(
                                builder: (context) {
                                  return SizedBox(
                                    height: 112.h,
                                    width: 179.w,
                                    child:
                                        _markerLoaded
                                            ? GoogleMap(
                                              mapType: MapType.normal,
                                              initialCameraPosition: CameraPosition(
                                                target: LatLng(
                                                  double.parse(
                                                    state
                                                            .addPropertyData
                                                            ?.lat ??
                                                        "43.6532", // Default to Toronto
                                                  ),
                                                  double.parse(
                                                    state
                                                            .addPropertyData
                                                            ?.lng ??
                                                        "-79.3832", // Default to Toronto
                                                  ),
                                                ),
                                                zoom:
                                                    15, // Increased zoom for better visibility
                                              ),
                                              markers: {
                                                Marker(
                                                  markerId: const MarkerId(
                                                    'selected-location',
                                                  ),
                                                  icon: BitmapDescriptor.bytes(
                                                    markerIcon,
                                                  ),
                                                  position: LatLng(
                                                    double.parse(
                                                      state
                                                              .addPropertyData
                                                              ?.lat ??
                                                          "43.6532", // Default to Toronto
                                                    ),
                                                    double.parse(
                                                      state
                                                              .addPropertyData
                                                              ?.lng ??
                                                          "-79.3832", // Default to Toronto
                                                    ),
                                                  ),
                                                  anchor: const Offset(
                                                    0.5,
                                                    1.0,
                                                  ),
                                                  infoWindow: InfoWindow(
                                                    title:
                                                        AppLocalizations.of(
                                                          context,
                                                        ).addPropertySelectedLocation,
                                                  ),
                                                ),
                                              },
                                              compassEnabled: false,
                                              myLocationEnabled: false,
                                              zoomControlsEnabled: false,
                                              mapToolbarEnabled: false,
                                              myLocationButtonEnabled: false,
                                            )
                                            : Center(
                                              child:
                                                  CircularProgressIndicator(),
                                            ),
                                  );
                                },
                              ),
                            ),
                            10.horizontalSpace,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Builder(
                                    builder: (context) {
                                      String location =
                                          AppLocalizations.of(
                                            context,
                                          ).addPropertyYourLocation;
                                      return Text(
                                        location,
                                        style: AppTextStyleSU.semiBold16(
                                          AppColors.primaryText,
                                        ),
                                      );
                                    },
                                  ),
                                  8.verticalSpace,
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(top: 3.h),
                                        child: SvgIcon(
                                          assetPath: ImagePath.mapPinIcon,
                                          height: 12.h,
                                          width: 12.w,
                                        ),
                                      ),
                                      4.horizontalSpace,
                                      Expanded(
                                        child: Builder(
                                          builder: (context) {
                                            String address = [
                                              if (state
                                                      .addPropertyData
                                                      ?.streetAddress
                                                      ?.isNotEmpty ??
                                                  false)
                                                state
                                                    .addPropertyData
                                                    ?.streetAddress!,
                                              if (state
                                                      .addPropertyData
                                                      ?.city
                                                      ?.isNotEmpty ??
                                                  false)
                                                state.addPropertyData?.city!,
                                              if (state
                                                      .addPropertyData
                                                      ?.province
                                                      ?.isNotEmpty ??
                                                  false)
                                                state
                                                    .addPropertyData
                                                    ?.province!,
                                              if (state
                                                      .addPropertyData
                                                      ?.postalCode
                                                      ?.isNotEmpty ??
                                                  false)
                                                state
                                                    .addPropertyData
                                                    ?.postalCode!,
                                              if (state
                                                      .addPropertyData
                                                      ?.country
                                                      ?.isNotEmpty ??
                                                  false)
                                                state.addPropertyData?.country!,
                                            ].join(', ');
                                            return Text(
                                              address,
                                              style: AppTextStyleSU.regular14(
                                                AppColors.primaryText,
                                                textHeight: 16 / 14,
                                              ),
                                              maxLines: 3,
                                              overflow: TextOverflow.ellipsis,
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                  Spacer(),
                                  Row(
                                    children: [
                                      InkWell(
                                        onTap: () {
                                          openGoogleMapsDirections(
                                            "43.6480,43.6480",
                                          );
                                        },
                                        child: SvgIcon(
                                          assetPath: ImagePath.googleMapIcon,
                                          height: 32,
                                          width: 32,
                                        ),
                                      ),
                                      10.horizontalSpace,
                                      InkWell(
                                        onTap: () {
                                          openUber(
                                            destLat:
                                                state.addPropertyData?.lat ??
                                                "43.6532",
                                            destLng:
                                                state.addPropertyData?.lng ??
                                                "-79.3832",
                                          );
                                        },
                                        child: SvgIcon(
                                          assetPath: ImagePath.uberIcon,
                                          height: 32,
                                          width: 32,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                BlocBuilder<AddPropertyCubit, AddPropertyState>(
                  builder: (context, state) {
                    return AppCommonButtonContainer(
                      text: AppLocalizations.of(context).addPropertyPayAndSchedule,
                      onPressed: () {
                        context
                            .read<AddPropertyCubit>()
                            .payAndSchedulePropertyAssessmentClicked(context);
                      },
                      borderRadius: BorderRadius.circular(16.r),
                    );
                  },
                ),
                24.verticalSpace,
              ],
            );
          },
        ),
      ),
    );
  }
}
