import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/place_type.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_cubit.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_state.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/gif_loading_dialog_widget.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

Future<Uint8List> getResizedMarkerIcon(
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

class AddPropertyView extends StatefulWidget {
  const AddPropertyView({super.key});

  @override
  State<AddPropertyView> createState() => _AddPropertyViewState();
}

class _AddPropertyViewState extends State<AddPropertyView> {
  final TextEditingController controller = TextEditingController();
  final TextEditingController streetAddressController = TextEditingController();
  // final TextEditingController cityController = TextEditingController();
  final TextEditingController unitNumberController = TextEditingController();
  final FocusNode locationFocusNode = FocusNode();
  final FocusNode unitNumberFocusNode = FocusNode();
  bool _isKeyboardVisible = false;
  // final TextEditingController provinceController = TextEditingController();
  // final TextEditingController postalCodeController = TextEditingController();
  // final TextEditingController countryController = TextEditingController();
  GoogleMapController? _mapController;
  Set<Marker> markers = {};

  @override
  void initState() {
    super.initState();
    context.read<EventSchedulingCubit>().initAddProperty();
    locationFocusNode.addListener(_onFocusChanged);
    unitNumberFocusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    final hasFocus = locationFocusNode.hasFocus || unitNumberFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  // Helper method to update map when coordinates change
  void _updateMapMarkerAndPosition(String lat, String lng) async {
    if (_mapController == null) {
      debugPrint("Map controller is null - can't update map");
      return;
    }

    try {
      final markerIcon = await getResizedMarkerIcon(
        ImagePath.addPropertyPin,
        33,
        48,
      );

      final newPosition = LatLng(double.parse(lat), double.parse(lng));

      debugPrint("Updating map to coordinates: $lat, $lng");

      setState(() {
        markers = {
          Marker(
            markerId: const MarkerId('selected-location'),
            icon: BitmapDescriptor.bytes(markerIcon),
            position: newPosition,
            anchor: const Offset(0.5, 1.0),
            infoWindow: InfoWindow(
              title: AppLocalizations.of(context).addPropertySelectedLocation,
            ),
          ),
        };
      });

      // Animate camera with a short delay
      await Future.delayed(Duration(milliseconds: 100));
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: newPosition, zoom: 15),
        ),
      );
    } catch (e) {
      debugPrint("Error updating map marker: $e");
    }
  }

  @override
  void dispose() {
    controller.dispose();
    streetAddressController.dispose();
    // cityController.dispose();
    // provinceController.dispose();
    // postalCodeController.dispose();
    // countryController.dispose();
    locationFocusNode.removeListener(_onFocusChanged);
    unitNumberFocusNode.removeListener(_onFocusChanged);
    locationFocusNode.dispose();
    unitNumberFocusNode.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      // appBar: AppBarCommon(titleText: "Add Property"),
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40,
        titleText: AppLocalizations.of(context).addPropertyPropertyLocation,
      ),
      body: Stack(
        children: [
          BlocConsumer<EventSchedulingCubit, EventSchedulingState>(
        listenWhen: (previous, current) {
          // Listen for changes in addPropertyState's lat/lng or address fields
          final prevLat = previous.addPropertyData?.lat;
          final currLat = current.addPropertyData?.lat;
          final prevLng = previous.addPropertyData?.lng;
          final currLng = current.addPropertyData?.lng;

          // Print debug info to see if state is changing
          debugPrint("PREVIOUS LAT/LNG: $prevLat / $prevLng");
          debugPrint("CURRENT LAT/LNG: $currLat / $currLng");

          // Return true whenever any property changes to ensure map updates
          return previous.addPropertyData?.lat !=
                  current.addPropertyData?.lat ||
              previous.addPropertyData?.lng != current.addPropertyData?.lng ||
              previous.addPropertyData?.streetAddress !=
                  current.addPropertyData?.streetAddress ||
              previous.addPropertyData?.city != current.addPropertyData?.city ||
              previous.addPropertyData?.province !=
                  current.addPropertyData?.province ||
              previous.addPropertyData?.postalCode !=
                  current.addPropertyData?.postalCode ||
              previous.addPropertyData?.country !=
                  current.addPropertyData?.country;
        },
        listener: (context, state) async {
          debugPrint("BlocListener triggered - updating map and fields");

          // Update text controllers if needed
          if (state.addPropertyData?.streetAddress !=
              streetAddressController.text) {
            streetAddressController.text =
                state.addPropertyData?.streetAddress ?? '';
          }
          // if (state.addPropertyData?.city != cityController.text) {
          //   cityController.text = state.addPropertyData?.city ?? '';
          // }
          // if (state.addPropertyData?.province != provinceController.text) {
          //   provinceController.text = state.addPropertyData?.province ?? '';
          // }
          // if (state.addPropertyData?.postalCode != postalCodeController.text) {
          //   postalCodeController.text = state.addPropertyData?.postalCode ?? '';
          // }
          // if (state.addPropertyData?.country != countryController.text) {
          //   countryController.text = state.addPropertyData?.country ?? '';
          // }

          // Update the map when listener is triggered using our helper method
          if (state.addPropertyData?.lat != null &&
              state.addPropertyData?.lng != null) {
            // Use our helper method to update the map
            _updateMapMarkerAndPosition(
              state.addPropertyData!.lat!,
              state.addPropertyData!.lng!,
            );
          } else {
            debugPrint("No valid coordinates to update map");
          }
        },
        builder: (context, state) {
          bool hasDetails =
              (state.addPropertyData!.streetAddress?.isNotEmpty == true ||
                  state.addPropertyData!.city?.isNotEmpty == true ||
                  state.addPropertyData!.postalCode?.isNotEmpty == true ||
                  state.addPropertyData!.country?.isNotEmpty == true ||
                  state.addPropertyData!.province?.isNotEmpty == true) &&
              controller.text.isNotEmpty;
          var border = OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: BorderSide(
              color:
                  state.addPropertyData?.locationError != null
                      ? AppColors.errorColor
                      : controller.text.isNotEmpty
                      ? AppColors.lightText
                      : AppColors.backButtonBorderColor,
              width: 1.5,
            ),
          );
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    children: [
                      8.verticalSpace,
                      Text(
                        (hasDetails)
                            ? AppLocalizations.of(context).addPropertyDetailAddress
                            : AppLocalizations.of(context).addPropertyPinYourLocation,
                        style: AppTextStyleSU.semiBold24(
                          AppColors.primaryText,
                          textHeight: 32 / 24,
                        ),
                      ),
                      16.verticalSpace,
                      // if (hasDetails) ...[
                      //   Text(
                      //     "Property Address",
                      //     style: AppTextStyleSU.semiBold18(
                      //       AppColors.primaryText,
                      //       textHeight: 18 / 16,
                      //     ),
                      //   ),
                      //   16.verticalSpace,
                      // ],
                      Text(
                        AppLocalizations.of(context).addPropertyAddLocation,
                        style: AppTextStyleSU.regular14(AppColors.lightText),
                      ),
                      4.verticalSpace,
                      GooglePlaceAutoCompleteTextField(
                        focusNode: locationFocusNode,
                        showError: false,
                        textEditingController: controller,
                        googleAPIKey: googleApiKey,
                        inputDecoration: InputDecoration(
                          border: border,
                          disabledBorder: border,
                          focusedBorder: border,
                          enabledBorder: border,
                          errorBorder: border,
                          focusedErrorBorder: border,
                          suffixIcon: SizedBox(
                            height: 38.h,
                            width: 38.w,
                            child: Center(
                              child: SvgIcon(
                                assetPath: ImagePath.googleMapPinIcon,
                                height: 38.h,
                                width: 38.w,
                              ),
                            ),
                          ),
                        ),
                        boxDecoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: AppColors.backButtonBorderColor,
                            width: 1,
                          ),
                        ),
                        itemClick: (Prediction prediction) {
                          controller.text = prediction.description ?? '';
                          controller.selection = TextSelection.fromPosition(
                            TextPosition(
                              offset: (prediction.description?.length ?? 0),
                            ),
                          );
                          context
                              .read<EventSchedulingCubit>()
                              .onSelectGooglePlace(prediction);
                        },
                        getPlaceDetailWithLatLng: (Prediction prediction) {
                          context
                              .read<EventSchedulingCubit>()
                              .onSelectGooglePlace(prediction);
                        },
                        itemBuilder: (context, index, Prediction prediction) {
                          return Container(
                            padding: EdgeInsets.all(10),
                            child: Row(
                              children: [
                                Icon(Icons.location_on),
                                SizedBox(width: 7),
                                Expanded(
                                  child: Text(prediction.description ?? ""),
                                ),
                              ],
                            ),
                          );
                        },
                        seperatedBuilder: Divider(),
                        placeType: PlaceType.geocode,
                        isLatLngRequired: true,
                      ),
                      16.verticalSpace,
                      if (hasDetails) ...[
                        MyAccountTextField(
                          textInputAction: TextInputAction.next,
                          labelTextSize: 14,
                          focusNode: unitNumberFocusNode,
                          hasError:
                          state.addPropertyData!.unitNumberError !=
                              null &&
                              state
                                  .addPropertyData!
                                  .unitNumberError!
                                  .isError,
                          controller: unitNumberController,
                          isEnabled: state.addPropertyData!.unitNumberIsDisabled == false,
                          labelText: AppLocalizations.of(context).addPropertyUnitNumber,
                          onChanged: (value) {
                            context
                                .read<EventSchedulingCubit>()
                                .onUnitNumberChanged(value);
                          },
                        ),
                        24.verticalSpace,
                      ],
                      // if (hasDetails) ...[
                      //   MyAccountTextField(
                      //     textInputAction: TextInputAction.next,
                      //     labelTextSize: 14,
                      //     hasError:
                      //         state.addPropertyData!.streetAddressError !=
                      //             null &&
                      //         state
                      //             .addPropertyData!
                      //             .streetAddressError!
                      //             .isError,
                      //     controller: streetAddressController,
                      //     isEnabled:
                      //         state.addPropertyData!.streetAddressIsDisabled ==
                      //         false,
                      //     labelWidget: RichText(
                      //       text: TextSpan(
                      //         text: "Street Address",
                      //         style: AppTextStyleSU.regular14(
                      //           AppColors.lightText,
                      //         ),
                      //         children: [
                      //           TextSpan(
                      //             text: " (e.g., 123 Maple Street)",
                      //             style: AppTextStyleSU.regular14(
                      //               AppColors.lightText,
                      //             ).copyWith(fontStyle: FontStyle.italic),
                      //           ),
                      //         ],
                      //       ),
                      //     ),
                      //     onChanged: (value) {
                      //       context
                      //           .read<EventSchedulingCubit>()
                      //           .onStreetAddressChanged(value);
                      //     },
                      //   ),
                      //   16.verticalSpace,
                      //   Row(
                      //     children: [
                      //       Expanded(
                      //         child: MyAccountTextField(
                      //           textInputAction: TextInputAction.next,
                      //           labelTextSize: 14,
                      //           hasError:
                      //           state.addPropertyData!.unitNumberError !=
                      //               null &&
                      //               state
                      //                   .addPropertyData!
                      //                   .unitNumberError!
                      //                   .isError,
                      //           controller: unitNumberController,
                      //           isEnabled: state.addPropertyData!.unitNumberIsDisabled == false,
                      //           labelText: "Unit number",
                      //           onChanged: (value) {
                      //             context
                      //                 .read<EventSchedulingCubit>()
                      //                 .onUnitNumberChanged(value);
                      //           },
                      //         ),
                      //       ),
                      //
                      //       16.horizontalSpace,
                      //       Expanded(
                      //         child: MyAccountTextField(
                      //           textInputAction: TextInputAction.next,
                      //           labelTextSize: 14,
                      //           hasError:
                      //           state.addPropertyData!.cityError != null &&
                      //               state.addPropertyData!.cityError!.isError,
                      //           controller: cityController,
                      //           isEnabled:
                      //           state.addPropertyData!.cityIsDisabled ==
                      //               false,
                      //           labelText: "City",
                      //           onChanged: (value) {
                      //             context
                      //                 .read<EventSchedulingCubit>()
                      //                 .onCityChanged(value);
                      //           },
                      //         ),
                      //       ),
                      //     ],
                      //   ),
                      //   16.verticalSpace,
                      //   MyAccountTextField(
                      //     textInputAction: TextInputAction.next,
                      //     labelTextSize: 14,
                      //     hasError:
                      //         state.addPropertyData!.postalCodeError != null &&
                      //         state.addPropertyData!.postalCodeError!.isError,
                      //     controller: postalCodeController,
                      //     isEnabled:
                      //         state.addPropertyData!.postalCodeIsDisabled ==
                      //         false,
                      //     labelWidget: RichText(
                      //       text: TextSpan(
                      //         text: "Postal Code",
                      //         style: AppTextStyleSU.regular12(
                      //           AppColors.lightText,
                      //         ),
                      //         children: [
                      //           TextSpan(
                      //             text: " (Format: A1A 1A1)",
                      //             style: AppTextStyleSU.regular12(
                      //               AppColors.lightText,
                      //             ).copyWith(fontStyle: FontStyle.italic),
                      //           ),
                      //         ],
                      //       ),
                      //     ),
                      //     onChanged: (value) {
                      //       context
                      //           .read<EventSchedulingCubit>()
                      //           .onPostalCodeChanged(value);
                      //     },
                      //   ),
                      //   16.verticalSpace,
                      //   Row(
                      //     children: [
                      //       Expanded(
                      //         child: MyAccountTextField(
                      //           textInputAction: TextInputAction.next,
                      //           labelTextSize: 14,
                      //           hasError:
                      //           state.addPropertyData!.provinceError !=
                      //               null &&
                      //               state
                      //                   .addPropertyData!
                      //                   .provinceError!
                      //                   .isError,
                      //           controller: provinceController,
                      //           isEnabled:
                      //           state.addPropertyData!.provinceIsDisabled ==
                      //               false,
                      //           labelText: "Province / Territory",
                      //           onChanged: (value) {
                      //             context
                      //                 .read<EventSchedulingCubit>()
                      //                 .onProvinceChanged(value);
                      //           },
                      //         ),
                      //       ),
                      //       16.horizontalSpace,
                      //       Expanded(
                      //         child: MyAccountTextField(
                      //           textInputAction: TextInputAction.next,
                      //           labelTextSize: 14,
                      //           hasError:
                      //               state.addPropertyData!.countryError != null &&
                      //               state.addPropertyData!.countryError!.isError,
                      //           controller: countryController,
                      //           isEnabled:
                      //               state.addPropertyData!.countryIsDisabled == false,
                      //           labelText: "Country",
                      //           onChanged: (value) {
                      //             context
                      //                 .read<EventSchedulingCubit>()
                      //                 .onCountryChanged(value);
                      //           },
                      //         ),
                      //       ),
                      //     ],
                      //   ),
                      //   24.verticalSpace,
                      // ],
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16.r),
                        child: SizedBox(
                          height: hasDetails ? 346.h : 466.h,
                          width: double.infinity,
                          child: GoogleMap(
                            mapType: MapType.normal,
                            initialCameraPosition: CameraPosition(
                              target: LatLng(
                                double.parse(
                                  state.addPropertyData?.lat ??
                                      "43.6532", // Default to Toronto
                                ),
                                double.parse(
                                  state.addPropertyData?.lng ??
                                      "-79.3832", // Default to Toronto
                                ),
                              ),
                              zoom: 15, // Increased zoom for better visibility
                            ),
                            onMapCreated: (controller) async {
                              debugPrint("GoogleMap.onMapCreated called");

                              setState(() {
                                _mapController = controller;
                              });

                              // Set marker when map is created
                              if (state.addPropertyData?.lat != null &&
                                  state.addPropertyData?.lng != null) {
                                // Use our helper method to update the map
                                _updateMapMarkerAndPosition(
                                  state.addPropertyData!.lat!,
                                  state.addPropertyData!.lng!,
                                );
                              }
                            },
                            markers: markers,
                            compassEnabled: true,
                            myLocationEnabled: true,
                            zoomControlsEnabled: true,
                            mapToolbarEnabled: false,
                            myLocationButtonEnabled: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                16.verticalSpace,
                Builder(
                  builder: (context) {
                    bool isDisabled() {
                      return state.addPropertyData?.streetAddress == null ||
                          state.addPropertyData!.streetAddress!.isEmpty ||
                          // state.addPropertyData?.city == null ||
                          // state.addPropertyData!.city!.isEmpty ||
                          // state.addPropertyData?.province == null ||
                          // state.addPropertyData!.province!.isEmpty ||
                          // state.addPropertyData?.postalCode == null ||
                          // state.addPropertyData!.postalCode!.isEmpty ||
                          // state.addPropertyData?.country == null ||
                          // state.addPropertyData!.country!.isEmpty ||
                          controller.text.isEmpty;
                    }
                    print("isDisabled ===> ${isDisabled()}");
                    return AppCommonButtonContainer(
                      text: AppLocalizations.of(context).addPropertyContinue,
                      isDisabled: controller.text.isEmpty,
                      onPressed: () async {
                        Future.delayed(Duration(seconds: 3),() => NavigationService.goBack,);
                        await showDialog(context: NavigationService.context, builder: (context) => GifLoadingDialogWidget(),
                          barrierColor: Colors.transparent,);
                        context
                            .read<EventSchedulingCubit>()
                            .onAddPropertyContinue();
                      },
                      borderRadius: BorderRadius.circular(16.r),
                    );
                  },
                ),
                16.verticalSpace,
                StepIndicator(index: 4, totalSteps: 6),
                24.verticalSpace,
              ],
            ),
          );
        },
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(
                focusNodes: [locationFocusNode, unitNumberFocusNode],
              ),
            ),
        ],
      ),
    );
  }
}
