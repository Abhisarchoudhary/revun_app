import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/place_type.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:revun/api/api_service/account_details.dart';
import 'package:revun/app_pages/signup_with_resume/resume_parsed_data_store.dart';
import 'package:revun/common_widget/app_bar_common.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart' show googleApiKey;
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:widget_to_marker/widget_to_marker.dart';

class ResumeCurrentResidence extends StatefulWidget {
  const ResumeCurrentResidence({super.key});

  @override
  State<ResumeCurrentResidence> createState() => _ResumeCurrentResidenceState();
}

class _ResumeCurrentResidenceState extends State<ResumeCurrentResidence> {
  final TextEditingController _locationController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  GoogleMapController? _mapController;
  final LatLng _defaultLatLng = const LatLng(43.6668, -79.3852);
  late LatLng _selectedLatLng;
  final Set<Marker> _markers = {};
  bool _hasSelectedLocation = false;
  bool _isKeyboardVisible = false;
  final ValueNotifier<bool> _isLoading = ValueNotifier(false);
  String? _addressLine1;
  String? _city;
  String? _province;
  String? _postalCode;
  String? _country;

  @override
  void initState() {
    super.initState();
    _selectedLatLng = _defaultLatLng;
    final parsedLocation = ResumeParsedDataStore.data?.currentLocation ?? '';
    if (parsedLocation.isNotEmpty) {
      _locationController.text = parsedLocation;
    }
    _initializeMarker();
    _locationController.addListener(_onLocationTextChanged);
    _searchFocusNode.addListener(_updateKeyboardVisibility);
  }

  void _updateKeyboardVisibility() {
    final hasFocus = _searchFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  void _onLocationTextChanged() {
    setState(() {});
  }

  Future<void> _initializeMarker() async {
    final marker = await _createMarker(_defaultLatLng);
    if (mounted) {
      setState(() {
        _markers.add(marker);
      });
    }
  }

  Future<BitmapDescriptor> _createCustomMarkerIcon() async {
    return await Container(
      decoration: const BoxDecoration(),
      child: SvgPicture.string(
        '''<svg width="33" height="48" viewBox="0 0 33 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<ellipse cx="16.5" cy="43.5" rx="16.5" ry="4.5" fill="#20364D" fill-opacity="0.2"/>
<path d="M29.3493 8.08346C29.3493 8.08346 29.2846 7.9493 29.2846 7.91576L29.1551 7.68097C27.3426 4.36037 24.365 1.87832 20.8371 0.704368H20.8047C19.4453 0.268331 17.9888 0 16.5 0C12.0658 0 8.08482 2.07956 5.39844 5.36661C3.29464 7.9493 2 11.337 2 15.0265C2 17.8105 2.55022 20.0913 3.42411 22.1708H3.45647C4.94531 25.592 7.4375 28.376 9.99442 31.8643H10.0268C10.8359 32.9711 11.6451 34.1451 12.4866 35.4867C15.3996 40.1825 14.5904 43 16.5 43C18.4096 43 17.5681 40.1825 20.5134 35.4867C25.3359 27.6716 31 24.0827 31 15.0265C31 12.5109 30.385 10.1966 29.3493 8.08346ZM16.4676 20.8627C13.3605 20.8627 10.8359 18.2465 10.8359 14.993C10.8359 11.7395 13.3605 9.12325 16.4676 9.12325C19.5748 9.12325 22.1317 11.773 22.1317 14.993C22.1317 18.2129 19.6071 20.8627 16.4676 20.8627Z" fill="#176FEB"/>
</svg>
''',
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
    _parseAddressComponents(prediction);
    setState(() {
      _hasSelectedLocation = false;
    });
  }

  void _parseAddressComponents(Prediction prediction) {
    _addressLine1 = null;
    _city = null;
    _province = null;
    _postalCode = null;
    _country = null;

    final terms = prediction.terms ?? [];
    final values = terms
        .map((t) => (t.value ?? '').trim())
        .where((v) => v.isNotEmpty)
        .toList();

    if (values.isEmpty) {
      _addressLine1 = prediction.description?.trim();
      return;
    }

    // Last term is country
    _country = values.removeLast();

    // Next term may contain "province postal_code" (e.g., "ON M5V 2M9")
    if (values.isNotEmpty) {
      final provincePart = values.removeLast();
      final postalMatch = RegExp(
        r'[A-Za-z]\d[A-Za-z]\s?\d[A-Za-z]\d',
      ).firstMatch(provincePart);
      if (postalMatch != null) {
        _postalCode = postalMatch.group(0)?.toUpperCase();
        final province = provincePart
            .replaceAll(postalMatch.group(0)!, '')
            .trim();
        _province = province.isNotEmpty ? province : null;
      } else {
        _province = provincePart;
      }
    }

    // Next term is city
    if (values.isNotEmpty) {
      _city = values.removeLast();
    }

    // Whatever remains becomes street/address line 1
    if (values.isNotEmpty) {
      _addressLine1 = values.join(', ');
    } else {
      _addressLine1 = _city ?? prediction.description?.trim();
    }
  }

  void _handlePlaceDetail(Prediction prediction) {
    final lat = double.tryParse(prediction.lat ?? '');
    final lng = double.tryParse(prediction.lng ?? '');
    if (lat != null && lng != null) {
      _updateSelectedLocation(LatLng(lat, lng));
    }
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
    _addressLine1 = null;
    _city = null;
    _province = null;
    _postalCode = null;
    _country = null;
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

  Future<void> _onNext() async {
    if (!_hasSelectedLocation || _isLoading.value) return;
    FocusManager.instance.primaryFocus?.unfocus();

    _isLoading.value = true;
    final data = <String, dynamic>{
      'address_line_1':
          (_addressLine1?.isNotEmpty ?? false)
              ? _addressLine1
              : _locationController.text.trim(),
    };
    if (_city?.isNotEmpty ?? false) data['city'] = _city;
    if (_province?.isNotEmpty ?? false) data['province'] = _province;
    if (_postalCode?.isNotEmpty ?? false) data['postal_code'] = _postalCode;
    if (_country?.isNotEmpty ?? false) data['country'] = _country;

    final response = await AccountDetailsService.postAccountInfo({
      'type': 'CURRENT_RESIDENCE',
      'data': data,
    }, isShowMessage: false);
    if (!mounted) return;
    _isLoading.value = false;

    if (response == null || response['success'] != true) {
      ShowAppMessage.showToast(
        (response?['message'] as String?) ??
            AppLocalizations.of(context).currentResidenceSaveFailed,
        type: ToastType.error,
      );
      return;
    }

    Navigator.pushNamed(context, AppRoutes.resumeEmploymentHistory);
  }

  void _onSkip() {
    Navigator.pushNamed(context, AppRoutes.resumeEmploymentHistory);
  }

  @override
  void dispose() {
    _locationController.removeListener(_onLocationTextChanged);
    _locationController.dispose();
    _searchFocusNode.removeListener(_updateKeyboardVisibility);
    _searchFocusNode.dispose();
    _mapController?.dispose();
    _isLoading.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: const BorderSide(
        color: AppColors.fieldBorderColor,
        width: 1.5,
      ),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40.h,
        titleText: AppLocalizations.of(context).currentResidenceTitle,
        onSkip:
            () => Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.resumeJobBoard,
              (route) => false,
            ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                20.verticalSpace,
                Text(
                  AppLocalizations.of(context).currentResidenceYourLocation,
                  style: AppTextStyleSU.regular16(AppColors.subTextColor),
                ),
                8.verticalSpace,
                GooglePlaceAutoCompleteTextField(
                  focusNode: _searchFocusNode,
                  textInputAction: TextInputAction.done,
                  showError: false,
                  // ignore: void_checks
                  clearData: () {
                    _resetLocationSelection();
                  },
                  textEditingController: _locationController,
                  googleAPIKey: googleApiKey,
                  textStyle: AppTextStyleSU.regular18(AppColors.primaryText),
                  inputDecoration: InputDecoration(
                    hintText: AppLocalizations.of(context).currentResidenceSearchAddress,
                    hintStyle: AppTextStyleSU.regular16(AppColors.lightText),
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
                                  assetPath: ImagePath.googleMapPinIcon,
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
                      color: AppColors.fieldBorderColor,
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
                              prediction.description ?? '',
                              style: AppTextStyleSU.regular16(
                                AppColors.primaryText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  seperatedBuilder: const Divider(height: 0, thickness: 0.5),
                  placeType: PlaceType.geocode,
                  isLatLngRequired: true,
                  isCrossBtnShown: false,
                ),
                16.verticalSpace,
                ClipRRect(
                  borderRadius: BorderRadius.circular(16.r),
                  child: SizedBox(
                    height: getScreenHeight() * 0.60,
                    child: GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: _selectedLatLng,
                        zoom: 14.7,
                      ),
                      markers: _markers,
                      onMapCreated: (controller) => _mapController = controller,
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: false,
                      compassEnabled: false,
                      mapToolbarEnabled: false,
                      tiltGesturesEnabled: false,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          if (_isKeyboardVisible)
            KeyboardToolbar(
              focusNodes: [_searchFocusNode],
              onDone: () {
                FocusManager.instance.primaryFocus?.unfocus();
              },
              doneLabel: AppLocalizations.of(context).currentResidenceDone,
            )
          else ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _buildBottomBar(),
            ),
            42.verticalSpace,
          ],
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    final isEnabled = _hasSelectedLocation;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        GestureDetector(
          onTap: _onSkip,
          child: Container(
            width: 167,
            alignment: Alignment.center,
            child: Text(
              AppLocalizations.of(context).currentResidenceSkip,
              style: AppTextStyleSU.semiBold16(AppColors.newPrimaryColor),
            ),
          ),
        ),
        16.horizontalSpace,
        Expanded(
          child: ValueListenableBuilder<bool>(
            valueListenable: _isLoading,
            builder: (_, isLoading, __) {
              final tappable = isEnabled && !isLoading;
              return GestureDetector(
                onTap: tappable ? _onNext : null,
                child: Container(
                  width: 167,
                  height: 50.h,
                  decoration: BoxDecoration(
                    color: tappable
                        ? AppColors.newPrimaryColor
                        : AppColors.disableButtonColor,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  alignment: Alignment.center,
                  child: isLoading
                      ? SizedBox(
                          width: 20.w,
                          height: 20.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          AppLocalizations.of(context).currentResidenceNext,
                          style: AppTextStyleSU.semiBold18(
                            tappable
                                ? Colors.white
                                : AppColors.disableButtonTextColor,
                          ),
                        ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
