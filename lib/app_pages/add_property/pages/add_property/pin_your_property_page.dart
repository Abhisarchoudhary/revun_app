import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/place_type.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';
import 'package:revun/app_pages/event_scheduling/screens/add_property/add_property_view.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class PinYourPropertyPage extends StatefulWidget {
  /// Whether to show the Apt/Unit number field (for Room, Condo, Apartment, Laneway/Coach)
  final bool showUnitNumberField;

  /// When true, shows "Save" button and pops back instead of continuing flow
  final bool isEditMode;

  const PinYourPropertyPage({
    super.key,
    this.showUnitNumberField = false,
    this.isEditMode = false,
  });

  @override
  State<PinYourPropertyPage> createState() => _PinYourPropertyPageState();
}

class _PinYourPropertyPageState extends State<PinYourPropertyPage> {
  final TextEditingController controller = TextEditingController();
  final TextEditingController streetAddressController = TextEditingController();
  final TextEditingController unitNumberController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController provinceController = TextEditingController();
  final TextEditingController postalCodeController = TextEditingController();
  final TextEditingController countryController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final FocusNode _unitNumberFocusNode = FocusNode();
  GoogleMapController? _mapController;
  Set<Marker> markers = {};
  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus =
        _searchFocusNode.hasFocus || _unitNumberFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(_updateKeyboardVisibility);
    _unitNumberFocusNode.addListener(_updateKeyboardVisibility);

    if (widget.isEditMode) {
      // Pre-populate controllers from existing cubit state
      final state = context.read<AddPropertyCubit>().state;
      final data = state.addPropertyData;
      if (data != null) {
        if (data.streetAddress != null) {
          streetAddressController.text = data.streetAddress!;
          // Build full address for the search field
          final parts = [
            data.streetAddress,
            data.city,
            data.province,
            data.postalCode,
            data.country,
          ].where((p) => p != null && p.isNotEmpty);
          controller.text = parts.join(', ');
        }
        if (data.city != null) cityController.text = data.city!;
        if (data.province != null) provinceController.text = data.province!;
        if (data.postalCode != null)
          postalCodeController.text = data.postalCode!;
        if (data.country != null) countryController.text = data.country!;
        if (data.unitNumber != null)
          unitNumberController.text = data.unitNumber!;
      }
    } else {
      context.read<AddPropertyCubit>().initPinYourProperty();
    }

    // Listen to focus changes to trigger rebuild
    _searchFocusNode.addListener(() {
      if (!_searchFocusNode.hasFocus) {
        // Trigger rebuild when focus is lost
        setState(() {});
      }
    });
  }

  List<FocusNode> get _activeFocusNodes {
    final showUnit =
        widget.showUnitNumberField &&
        controller.text.isNotEmpty &&
        context.read<AddPropertyCubit>().state.addPropertyData?.lat != null;
    return [_searchFocusNode, if (showUnit) _unitNumberFocusNode];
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
            draggable: true,
            onDragEnd: (LatLng newPos) async {
              debugPrint("Marker dragged to: $newPos");
              context.read<AddPropertyCubit>().onMapLocationChanged(
                newPos.latitude,
                newPos.longitude,
              );
              // Fetch and update the address field
              await _fetchAddressFromLatLng(newPos.latitude, newPos.longitude);
            },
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

  /// Fetch address from lat/lng using Google Geocoding API and update the location field
  Future<void> _fetchAddressFromLatLng(double lat, double lng) async {
    try {
      final res = await Dio().get(
        'https://maps.googleapis.com/maps/api/geocode/json',
        queryParameters: {'latlng': '$lat,$lng', 'key': googleApiKey},
      );
      final results = res.data['results'];
      debugPrint('=== Fetching address from lat/lng ===');

      if (results is List && results.isNotEmpty) {
        final result = results.first;
        // Get the formatted address
        final formattedAddress = result['formatted_address'] as String?;

        // Parse address components
        String? streetNumber;
        String? route;
        String? city;
        String? province;
        String? postalCode;
        String? country;

        final comps = result['address_components'];
        if (comps is List) {
          for (final comp in comps) {
            final types = (comp['types'] as List?)?.cast<String>() ?? const [];
            final longName = comp['long_name'] as String?;

            if (types.contains('street_number')) {
              streetNumber = longName;
            } else if (types.contains('route')) {
              route = longName;
            } else if (types.contains('locality')) {
              city = longName;
            } else if (types.contains('administrative_area_level_1')) {
              province = longName;
            } else if (types.contains('postal_code')) {
              postalCode = longName;
            } else if (types.contains('country')) {
              country = longName;
            }
          }
        }

        String? streetAddress;
        if (streetNumber != null && route != null) {
          streetAddress = "$streetNumber $route";
        } else if (route != null) {
          streetAddress = route;
        }

        if (formattedAddress != null && formattedAddress.isNotEmpty) {
          // Clear first to force the text field to update
          controller.clear();
          // Use post frame callback to ensure widget is updated
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              // Update UI Controllers
              controller.text = formattedAddress;
              controller.selection = TextSelection.fromPosition(
                TextPosition(offset: formattedAddress.length),
              );

              if (streetAddress != null)
                streetAddressController.text = streetAddress;
              if (city != null) cityController.text = city;
              if (province != null) provinceController.text = province;
              if (postalCode != null) postalCodeController.text = postalCode;
              if (country != null) countryController.text = country;

              // Update Cubit State
              context.read<AddPropertyCubit>().setAddressDetails(
                streetAddress: streetAddress,
                city: city,
                province: province,
                postalCode: postalCode,
                country: country,
                lat: lat.toString(),
                lng: lng.toString(),
              );

              setState(() {});
              debugPrint('✓ Address updated: $formattedAddress');
            }
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching address from lat/lng: $e');
    }
  }

  @override
  void dispose() {
    controller.dispose();
    streetAddressController.dispose();
    cityController.dispose();
    unitNumberController.dispose();
    provinceController.dispose();
    postalCodeController.dispose();
    countryController.dispose();
    _searchFocusNode.removeListener(_updateKeyboardVisibility);
    _unitNumberFocusNode.removeListener(_updateKeyboardVisibility);
    _searchFocusNode.dispose();
    _unitNumberFocusNode.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40,
        titleText: AppLocalizations.of(context).addPropertyTitle,
      ),
      body: BlocConsumer<AddPropertyCubit, AddPropertyState>(
        listenWhen: (previous, current) {
          // Return true when coordinates change to update map
          return previous.addPropertyData?.lat !=
                  current.addPropertyData?.lat ||
              previous.addPropertyData?.lng != current.addPropertyData?.lng;
        },
        listener: (context, state) async {
          debugPrint("BlocListener triggered - updating map");

          // Update the map when coordinates change
          if (state.addPropertyData?.lat != null &&
              state.addPropertyData?.lng != null) {
            _updateMapMarkerAndPosition(
              state.addPropertyData!.lat!,
              state.addPropertyData!.lng!,
            );
          } else {
            debugPrint("No valid coordinates to update map");
          }
        },
        builder: (context, state) {
          var border = OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: BorderSide(
              color:
                  state.addPropertyData?.locationError != null
                      ? AppColors.errorColor
                      : AppColors.backButtonBorderColor,
              width: 1,
            ),
          );
          return Stack(
            children: [
              GestureDetector(
                onTap: () {
                  // Dismiss keyboard and any overlays when tapping outside
                  FocusManager.instance.primaryFocus?.unfocus();
                },
                behavior: HitTestBehavior.translucent,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  8.verticalSpace,
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text:
                              AppLocalizations.of(
                                context,
                              ).addPropertyLetsPinYourPrefix,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.primaryText,
                            textHeight: 32 / 24,
                          ),
                        ),
                        TextSpan(
                          text: AppLocalizations.of(context).addPropertyProperty,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.blueSegment,
                            textHeight: 32 / 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                  16.verticalSpace,
                  Text(
                    AppLocalizations.of(context).addPropertyYourLocation,
                    style: AppTextStyleSU.regular14(AppColors.lightText),
                  ),
                  4.verticalSpace,
                  GooglePlaceAutoCompleteTextField(
                    focusNode: _searchFocusNode,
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
                    // textInputAction: TextInputAction.none, // Removed to fix double-tap crash
                    itemClick: (Prediction prediction) {
                      final selectedText = prediction.description ?? '';
                      // Store selection, clear, then restore to force overlay close
                      controller.clear();
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        controller.text = selectedText;
                        controller.selection = TextSelection.fromPosition(
                          TextPosition(offset: selectedText.length),
                        );
                        context.read<AddPropertyCubit>().onSelectGooglePlace(
                          prediction,
                        );
                        FocusManager.instance.primaryFocus?.unfocus();
                      });
                    },
                    getPlaceDetailWithLatLng: (Prediction prediction) {
                      context.read<AddPropertyCubit>().onSelectGooglePlace(
                        prediction,
                      );
                      FocusManager.instance.primaryFocus?.unfocus();
                    },
                    itemBuilder: (context, index, Prediction prediction) {
                      return Container(
                        padding: EdgeInsets.all(10),
                        child: Row(
                          children: [
                            Icon(Icons.location_on),
                            SizedBox(width: 7),
                            Expanded(child: Text(prediction.description ?? "")),
                          ],
                        ),
                      );
                    },
                    seperatedBuilder: Divider(),
                    placeType: PlaceType.geocode,
                    isLatLngRequired: true,
                  ),
                  // Animated Apt/Unit number field - appears when location is selected
                  if (widget.showUnitNumberField)
                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      alignment: Alignment.topCenter,
                      child:
                          controller.text.isNotEmpty &&
                                  state.addPropertyData?.lat != null
                              ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  16.verticalSpace,
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    ).addPropertyAptUnitNumber,
                                    style: AppTextStyleSU.regular14(
                                      AppColors.lightText,
                                    ),
                                  ),
                                  4.verticalSpace,
                                  TextFormField(
                                    controller: unitNumberController,
                                    focusNode: _unitNumberFocusNode,
                                    textInputAction: TextInputAction.done,
                                    decoration: InputDecoration(
                                      hintText: "",
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                          12.r,
                                        ),
                                        borderSide: BorderSide(
                                          color: const Color(0xFFE5E7EB),
                                          width: 1,
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                          12.r,
                                        ),
                                        borderSide: BorderSide(
                                          color: const Color(0xFFE5E7EB),
                                          width: 1,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                          12.r,
                                        ),
                                        borderSide: BorderSide(
                                          color: const Color(0xFFE5E7EB),
                                          width: 1,
                                        ),
                                      ),
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 16.w,
                                        vertical: 16.h,
                                      ),
                                    ),
                                    onChanged: (value) {
                                      setState(() {});
                                      context
                                          .read<AddPropertyCubit>()
                                          .onUnitNumberChanged(value);
                                    },
                                  ),
                                ],
                              )
                              : const SizedBox.shrink(),
                    ),
                  16.verticalSpace,
                  // Map fills remaining space
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16.r),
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
                        scrollGesturesEnabled: true,
                        zoomGesturesEnabled: true,
                        tiltGesturesEnabled: true,
                        rotateGesturesEnabled: true,
                        onTap: (LatLng latLng) async {
                          debugPrint("Map tapped at: $latLng");
                          // Update cubit with new location
                          context.read<AddPropertyCubit>().onMapLocationChanged(
                            latLng.latitude,
                            latLng.longitude,
                          );
                          // Fetch address and update the text field
                          await _fetchAddressFromLatLng(
                            latLng.latitude,
                            latLng.longitude,
                          );
                        },
                        onLongPress: (LatLng latLng) async {
                          debugPrint("Map long pressed at: $latLng");
                          // Update cubit with new location
                          context.read<AddPropertyCubit>().onMapLocationChanged(
                            latLng.latitude,
                            latLng.longitude,
                          );
                          // Fetch address and update the text field
                          await _fetchAddressFromLatLng(
                            latLng.latitude,
                            latLng.longitude,
                          );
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
                      16.verticalSpace,
                      Builder(
                        builder: (context) {
                          bool isDisabled() {
                            // Enable Save when a location is selected (has coordinates and text)
                            bool baseCondition =
                                controller.text.isEmpty ||
                                state.addPropertyData?.lat == null ||
                                state.addPropertyData?.lng == null;

                            // If unit number field is shown and location is selected, also require unit number
                            if (widget.showUnitNumberField &&
                                controller.text.isNotEmpty &&
                                state.addPropertyData?.lat != null) {
                              return baseCondition ||
                                  unitNumberController.text.isEmpty;
                            }

                            return baseCondition;
                          }

                          return AppCommonButtonContainer(
                            text:
                                widget.isEditMode
                                    ? AppLocalizations.of(context).save
                                    : AppLocalizations.of(context).next,
                            isDisabled: isDisabled(),
                            onPressed: () {
                              context.read<AddPropertyCubit>().onAddPropertySave(
                                isEditMode: widget.isEditMode,
                              );
                            },
                            borderRadius: BorderRadius.circular(16.r),
                          );
                        },
                      ),
                      16.verticalSpace,
                      if (!widget.isEditMode) ...[
                        PercentageStepIndicator(
                          currentStep: 1,
                          totalSteps: 5,
                          percentageCompleted: 100,
                        ),
                      ],
                      24.verticalSpace,
                    ],
                  ),
                ),
              ),
              if (_isKeyboardVisible)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  child: KeyboardToolbar(focusNodes: _activeFocusNodes),
                ),
            ],
          );
        },
      ),
    );
  }
}
