import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/place_type.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:revun/app_pages/account_details/cubit/account_details_cubit.dart';
import 'package:revun/app_pages/current_residence/cubit/current_residence_cubit.dart';
import 'package:revun/app_pages/current_residence/cubit/current_residence_state.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart' show googleApiKey;
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:widget_to_marker/widget_to_marker.dart';

class AddLocationView extends StatefulWidget {
  /// When true the screen opens in edit mode (from the address summary's
  /// "Update address"): the location field is pre-filled from the saved
  /// residence and pressing Next saves the address via API before continuing
  /// to the housing-status step — the same behaviour the old multi-field edit
  /// screen had, but on this single-field page.
  final bool isEditMode;

  const AddLocationView({super.key, this.isEditMode = false});

  @override
  State<AddLocationView> createState() => _AddLocationViewState();
}

class _AddLocationViewState extends State<AddLocationView> {
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _aptOrUnitController = TextEditingController();
  late FocusNode _googlePlacesFocusNode;
  final FocusNode _aptOrUnitFocusNode = FocusNode();
  bool _isKeyboardVisible = false;
  GoogleMapController? _mapController;
  final LatLng _defaultLatLng = const LatLng(43.6668, -79.3852);
  late LatLng _selectedLatLng;
  final Set<Marker> _markers = {};
  bool _hasSelectedLocation = false;
  String? _selectedLocationDescription;

  // Check if Apt/Unit field should be shown
  bool _shouldShowAptOrUnit(CurrentResidenceState state) {
    // Hide if Detached + Full House
    if (state.selectedPropertyType == "Detached" &&
        state.selectedPropertyType2 == "Full House") {
      return false;
    }
    // Show for all other cases
    return true;
  }

  // Check if Apt/Unit is required (mandatory)
  bool _isAptOrUnitRequired(CurrentResidenceState state) {
    // Required for all cases except Detached + Full House
    return _shouldShowAptOrUnit(state);
  }

  bool _isSaveEnabled(CurrentResidenceState state) {
    final locationValid =
        _hasSelectedLocation && _locationController.text.trim().isNotEmpty;

    // In edit mode the property type isn't known, so only require a location;
    // the user is just updating their existing address.
    if (widget.isEditMode) {
      return locationValid;
    }

    // If Apt/Unit is required, check if it's filled
    if (_isAptOrUnitRequired(state)) {
      final aptOrUnitValid = _aptOrUnitController.text.trim().isNotEmpty;
      return locationValid && aptOrUnitValid;
    }

    return locationValid;
  }

  void _updateKeyboardVisibility() {
    final hasFocus =
        _googlePlacesFocusNode.hasFocus || _aptOrUnitFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void initState() {
    super.initState();
    _googlePlacesFocusNode = FocusNode();
    _googlePlacesFocusNode.addListener(_updateKeyboardVisibility);
    _aptOrUnitFocusNode.addListener(_updateKeyboardVisibility);
    _selectedLatLng = _defaultLatLng;
    _initializeMarker();
    _locationController.addListener(_onLocationTextChanged);
    _aptOrUnitController.addListener(_onAptOrUnitTextChanged);

    // Pre-fill the address from the saved residence whenever data exists — not
    // only in "Update address" edit mode — so opening the flow from account
    // details shows the current address. (No-op for a fresh add.)
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _prefillFromSavedResidence(),
    );
  }

  void _prefillFromSavedResidence() {
    if (!mounted) return;
    final cubit = context.read<CurrentResidenceCubit>();
    // Blank "Add Residence" flow → keep the field empty, don't pull the saved one.
    if (cubit.startFreshAdd) return;
    // Populate the cubit from the saved API residence first (same pattern the
    // later detail pages use), then read it back to fill the fields.
    final saved = context.read<AccountDetailsCubit>().getCurrentResidence();
    if (saved != null) {
      cubit.autoFillCurrentResidence(saved);
    }
    final state = cubit.state;
    final parts = <String>[
      if (state.streetAddress?.isNotEmpty == true) state.streetAddress!,
      if (state.city?.isNotEmpty == true) state.city!,
      if (state.province?.isNotEmpty == true) state.province!,
      if (state.country?.isNotEmpty == true) state.country!,
    ];
    // Nothing saved → leave the page empty (fresh add).
    if (parts.isEmpty && (state.aptOrUnit?.isNotEmpty != true)) return;

    if (parts.isNotEmpty) {
      _locationController.text = parts.join(', ');
      _selectedLocationDescription = _locationController.text;
    }
    if (state.aptOrUnit?.isNotEmpty == true) {
      _aptOrUnitController.text = state.aptOrUnit!;
    }
    setState(() {
      // Treat the saved address as a valid selection so Next is enabled even
      // if the user keeps the same address.
      _hasSelectedLocation = true;
    });
  }

  void _onAptOrUnitTextChanged() {
    final cubit = context.read<CurrentResidenceCubit>();
    final state = cubit.state;

    // If field should be hidden, clear the value
    if (!_shouldShowAptOrUnit(state)) {
      cubit.onAptOrUnitChanged('');
      _aptOrUnitController.clear();
      return;
    }

    final value = _aptOrUnitController.text.trim();
    cubit.onAptOrUnitChanged(value);
  }

  Future<void> _initializeMarker() async {
    final marker = await _createMarker(_defaultLatLng);
    if (mounted) {
      setState(() {
        _markers.add(marker);
      });
    }
  }

  void _onLocationTextChanged() {
    setState(() {});
  }

  Future<BitmapDescriptor> _createCustomMarkerIcon() async {
    return await Container(
      // width: 50,
      // height: 50,
      decoration: BoxDecoration(
        // color: AppColors.primaryColor,
        // shape: BoxShape.circle,
        // border: Border.all(color: Colors.white, width: 3),
        // boxShadow: [
        //   BoxShadow(
        //     color: Colors.black.withOpacity(0.3),
        //     blurRadius: 4,
        //     offset: const Offset(0, 2),
        //   ),
        // ],
      ),
      child: Icon(
        Icons.location_on,
        color: AppColors.newPrimaryColor,
        size: 50.sp,
      ),
    ).toBitmapDescriptor(
      logicalSize: const Size(50, 50),
      imageSize: const Size(150, 150),
    );
  }

  Future<Marker> _createMarker(LatLng position) async {
    final icon = await _createCustomMarkerIcon();
    return Marker(
      markerId: const MarkerId('selected-location'),
      position: position,
      icon: icon,
    );
  }

  void _handlePredictionSelection(Prediction prediction) {
    final description = prediction.description ?? '';
    _locationController.text = description;
    _locationController.selection = TextSelection.fromPosition(
      TextPosition(offset: description.length),
    );
    _selectedLocationDescription = description;
    context.read<CurrentResidenceCubit>().onSelectGooglePlace(prediction);
    setState(() {
      _hasSelectedLocation = false;
    });
  }

  void _handlePlaceDetail(Prediction prediction) {
    final latLng = _extractLatLng(prediction);
    if (latLng != null) {
      _updateSelectedLocation(latLng);
    }
  }

  LatLng? _extractLatLng(Prediction prediction) {
    final lat = double.tryParse(prediction.lat ?? '');
    final lng = double.tryParse(prediction.lng ?? '');
    if (lat != null && lng != null) {
      return LatLng(lat, lng);
    }
    return null;
  }

  Future<void> _updateSelectedLocation(LatLng nextLatLng) async {
    final marker = await _createMarker(nextLatLng);
    if (mounted) {
      setState(() {
        _selectedLatLng = nextLatLng;
        _markers
          ..clear()
          ..add(marker);
        _hasSelectedLocation = true;
      });
      _mapController?.animateCamera(CameraUpdate.newLatLngZoom(nextLatLng, 15));
    }
  }

  Future<void> _resetLocationSelection() async {
    _locationController.clear();
    final marker = await _createMarker(_defaultLatLng);
    if (mounted) {
      setState(() {
        _hasSelectedLocation = false;
        _selectedLatLng = _defaultLatLng;
        _markers
          ..clear()
          ..add(marker);
      });
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(_defaultLatLng, 14.7),
      );
    }
  }

  void _onSavePressed() {
    final cubit = context.read<CurrentResidenceCubit>();
    final state = cubit.state;

    if (!_isSaveEnabled(state)) return;
    FocusManager.instance.primaryFocus?.unfocus();

    if (widget.isEditMode) {
      // Persist the updated address via API and continue to the housing-status
      // step — same flow the old multi-field edit screen used.
      cubit.onNextButton1Pressed(context);
      return;
    }

    NavigationService.navigateTo(
      AppRoutes.currentResidenceView3,
      // arguments: {
      //   'selectedLocation':
      //       _selectedLocationDescription ?? _locationController.text,
      //   'fromAddLocationView':
      //       true, // Flag to indicate data is from AddLocationView
      //   'latitude': _selectedLatLng.latitude,
      //   'longitude': _selectedLatLng.longitude,
      // },
    );
  }

  @override
  void dispose() {
    _locationController.removeListener(_onLocationTextChanged);
    _aptOrUnitController.removeListener(_onAptOrUnitTextChanged);
    _googlePlacesFocusNode.removeListener(_updateKeyboardVisibility);
    _aptOrUnitFocusNode.removeListener(_updateKeyboardVisibility);
    _locationController.dispose();
    _aptOrUnitController.dispose();
    _googlePlacesFocusNode.dispose();
    _aptOrUnitFocusNode.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: const BorderSide(
        color: AppColors.backButtonBorderColor,
        width: 1.5,
      ),
    );

    return BlocBuilder<CurrentResidenceCubit, CurrentResidenceState>(
      builder: (context, state) {
        final shouldShowAptOrUnit = _shouldShowAptOrUnit(state);
        final isAptOrUnitRequired = _isAptOrUnitRequired(state);
        final isSaveEnabled = _isSaveEnabled(state);

        // Clear apt/unit field if it should be hidden
        if (!shouldShowAptOrUnit && _aptOrUnitController.text.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _aptOrUnitController.clear();
            context.read<CurrentResidenceCubit>().onAptOrUnitChanged('');
          });
        }

        return Scaffold(
          // backgroundColor: const Color(0xFFF5F6FA),
          resizeToAvoidBottomInset: false,
          appBar: CommonAppbar(
            title: AppLocalizations.of(context).currentResidenceTitle,
            onBackPressed: () => Navigator.of(context).maybePop(),
          ),
          body: Stack(
            children: [
              SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 18.h,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(
                                context,
                              ).currentResidenceYourLocationLabel,
                              style: AppTextStyleSU.regular16(
                                AppColors.subTextColor2,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            GooglePlaceAutoCompleteTextField(
                              focusNode: _googlePlacesFocusNode,

                              showError: false,
                              // ignore: void_checks
                              clearData: () {
                                _resetLocationSelection();
                              },
                              textEditingController: _locationController,
                              googleAPIKey: googleApiKey,
                              textStyle: AppTextStyleSU.regular18(
                                AppColors.primaryText,
                              ),
                              inputDecoration: InputDecoration(
                                hintText: "",

                                hintStyle: AppTextStyleSU.regular16(
                                  AppColors.lightText,
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                border: border,
                                disabledBorder: border,
                                focusedBorder: border,
                                enabledBorder: border,
                                errorBorder: border,
                                focusedErrorBorder: border,
                                suffixIcon:
                                    _locationController.text.isNotEmpty
                                        ? IconButton(
                                          onPressed: () {
                                            _locationController.clear();
                                            _resetLocationSelection();
                                          },
                                          icon: Icon(
                                            Icons.close,
                                            color: AppColors.lightText,
                                          ),
                                        )
                                        : SizedBox(
                                          height: 38.h,
                                          width: 38.w,
                                          child: Center(
                                            child: SvgIcon(
                                              assetPath:
                                                  ImagePath.googleMapPinIcon,
                                              height: 38.h,
                                              width: 38.w,
                                            ),
                                          ),
                                        ),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 16.h,
                                ),
                              ),
                              boxDecoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14.r),
                                border: Border.all(
                                  color: AppColors.backButtonBorderColor,
                                  width: 1,
                                ),
                              ),
                              itemClick: (prediction) {
                                _handlePredictionSelection(prediction);
                              },
                              getPlaceDetailWithLatLng: (prediction) {
                                _handlePredictionSelection(prediction);
                                _handlePlaceDetail(prediction);
                              },

                              itemBuilder: (context, index, prediction) {
                                return Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 10.h,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.location_on,
                                        color: AppColors.primaryColor,
                                      ),
                                      SizedBox(width: 8.w),
                                      Expanded(
                                        child: Text(
                                          prediction.description ?? "",
                                          style: AppTextStyleSU.regular16(
                                            AppColors.primaryText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              seperatedBuilder: const Divider(
                                height: 0,
                                thickness: 0.5,
                              ),
                              placeType: PlaceType.geocode,
                              isLatLngRequired: true,
                              isCrossBtnShown: false,
                            ),
                            SizedBox(height: 24.h),
                            if (shouldShowAptOrUnit) ...[
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).currentResidenceAptUnitNumberLabel,
                                style: AppTextStyleSU.regular16(
                                  AppColors.subTextColor2,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              TextField(
                                controller: _aptOrUnitController,
                                focusNode: _aptOrUnitFocusNode,
                                textInputAction: TextInputAction.done,
                                onSubmitted:
                                    (_) =>
                                        FocusManager.instance.primaryFocus
                                            ?.unfocus(),
                                decoration: InputDecoration(
                                  hintText: "",
                                  hintStyle: AppTextStyleSU.regular16(
                                    AppColors.lightText,
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: border,
                                  disabledBorder: border,
                                  focusedBorder: border,
                                  enabledBorder: border,
                                  errorBorder: border,
                                  focusedErrorBorder: border,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                    vertical: 16.h,
                                  ),
                                ),
                                style: AppTextStyleSU.regular18(
                                  AppColors.primaryText,
                                ),
                              ),
                              SizedBox(height: 24.h),
                            ],
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16.r),
                              child: Container(
                                height: 500.h,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                child: GoogleMap(
                                  initialCameraPosition: CameraPosition(
                                    target: _selectedLatLng,
                                    zoom: 14.7,
                                  ),
                                  markers: _markers,
                                  onMapCreated:
                                      (controller) =>
                                          _mapController = controller,
                                  myLocationButtonEnabled: false,
                                  zoomControlsEnabled: false,
                                  compassEnabled: false,
                                  mapToolbarEnabled: false,

                                  tiltGesturesEnabled: false,
                                ),
                              ),
                            ),
                            SizedBox(height: 24.h),
                          ],
                        ),
                      ),
                    ),

                    Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppCommonButtonContainer(
                            height: 50.h,
                            borderRadius: BorderRadius.circular(16.r),
                            onPressed: _onSavePressed,
                            isDisabled: !isSaveEnabled,
                            backgroundColor: AppColors.newPrimaryColor,
                            text:
                                AppLocalizations.of(
                                  context,
                                ).currentResidenceNextButton,
                            fontStyle: AppTextStyleSU.semiBold18(
                              isSaveEnabled
                                  ? AppColors.textWhiteColor
                                  : AppColors.buttonDisabledColor,
                            ),
                          ),
                          10.verticalSpace,
                          // HalfStepIndicator(index: 1, totalSteps: 10),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Pinned to the screen bottom; the toolbar lifts ITSELF above the
              // keyboard via inBottomNavigationBar (resizeToAvoidBottomInset is
              // false, so the body never shrinks).
              if (_isKeyboardVisible)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: KeyboardToolbar(
                    inBottomNavigationBar: true,
                    // Only the visible fields; when Apt/Unit is hidden the
                    // location field is the lone (last) field.
                    focusNodes:
                        shouldShowAptOrUnit
                            ? [_googlePlacesFocusNode, _aptOrUnitFocusNode]
                            : [_googlePlacesFocusNode],
                    // No Skip — a single "Next" that advances, then doubles as
                    // Done on the last field.
                    showSkip: false,
                    nextLabel:
                        AppLocalizations.of(context).currentResidenceNextButton,
                    doneLabel:
                        AppLocalizations.of(context).currentResidenceNextButton,
                    // Last-field Next runs the same action as the bottom CTA:
                    // save (edit mode) / advance to the housing-status step.
                    doneEnabled: isSaveEnabled,
                    onDone: _onSavePressed,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
