import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/place_type.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:intl/intl.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/app_pages/my_stays/current_stay_view.dart';
import 'package:revun/app_pages/my_stays/give_notice/choose_notice_type_view.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/my_stays/leave_notice_request.dart';
import 'package:revun/models/offer/offer.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart' show googleApiKey;
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:widget_to_marker/widget_to_marker.dart';

class ForwardMailView extends StatefulWidget {
  final NoticeType noticeType;
  final DateTime terminationDate;
  final Offer? offer;
  final String? reasonForLeaving;
  final String? writeReason;

  const ForwardMailView({
    super.key,
    required this.noticeType,
    required this.terminationDate,
    this.offer,
    this.reasonForLeaving,
    this.writeReason,
  });

  @override
  State<ForwardMailView> createState() => _ForwardMailViewState();
}

class _ForwardMailViewState extends State<ForwardMailView> {
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _unitController = TextEditingController();
  final FocusNode _addressFocusNode = FocusNode();
  final FocusNode _unitFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  GoogleMapController? _mapController;
  final LatLng _defaultLatLng = const LatLng(43.6668, -79.3852);
  late LatLng _selectedLatLng;
  final Set<Marker> _markers = {};
  bool _hasSelectedLocation = false;
  bool _isSubmitting = false;

  bool get _hasAddress =>
      _hasSelectedLocation && _addressController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _selectedLatLng = _defaultLatLng;
    _initializeMarker();
    _addressController.addListener(() => setState(() {}));
    _addressFocusNode.addListener(_onFocusChanged);
    _unitFocusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    final hasFocus = _addressFocusNode.hasFocus || _unitFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _unitController.dispose();
    _addressFocusNode.removeListener(_onFocusChanged);
    _unitFocusNode.removeListener(_onFocusChanged);
    _addressFocusNode.dispose();
    _unitFocusNode.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _initializeMarker() async {
    final marker = await _createMarker(_defaultLatLng);
    if (mounted) {
      setState(() => _markers.add(marker));
    }
  }

  Future<BitmapDescriptor> _createCustomMarkerIcon() async {
    return await Container(
      decoration: const BoxDecoration(),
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
    _addressController.text = description;
    _addressController.selection = TextSelection.fromPosition(
      TextPosition(offset: description.length),
    );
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
    _addressController.clear();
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

  Future<void> _onSubmit() async {
    if (_isSubmitting) return;

    // The offer is the live one threaded through the give-notice flow — no
    // static data. Its id is the tenant_stay_id the leave-notice endpoint keys
    // off of (property/owner are derived from it server-side).
    final offer = widget.offer;
    final tenantStayId = offer?.id;
    if (offer == null || tenantStayId == null || tenantStayId.isEmpty) {
      ShowAppMessage.showToast(
        'Missing stay details — cannot submit notice.',
        type: ToastType.error,
      );
      return;
    }

    final isN9 = widget.noticeType == NoticeType.n9;
    final address = _addressController.text.trim();
    final aptUnit = _unitController.text.trim();

    setState(() => _isSubmitting = true);

    // The notice is signed in the previous step before reaching this screen,
    // so the relevant form-signed flag is always true here.
    final response = await MyStaysService.submitLeaveNotice(
      LeaveNoticeRequest(
        tenantStayId: tenantStayId,
        tenantId: offer.tenantId,
        propertyId: offer.propertyId,
        ownerId: offer.ownerId,
        address: address.isEmpty ? null : address,
        aptUnit: aptUnit.isEmpty ? null : aptUnit,
        moveOutDate: DateFormat('yyyy-MM-dd').format(widget.terminationDate),
        reasonForLeaving: widget.reasonForLeaving ?? '',
        writeReason: widget.writeReason,
        noticeType: isN9 ? 'N9' : 'N11',
        isN9FormSigned: isN9,
        isN11FormSigned: !isN9,
      ),
    );

    final success = response != null &&
        (response['success'] == true ||
            response['status'] == true ||
            response['data'] != null ||
            (response['statusCode'] is int &&
                response['statusCode'] >= 200 &&
                response['statusCode'] < 300));

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!success) {
      ShowAppMessage.showToast(
        response?['message']?.toString() ?? 'Failed to submit notice.',
        type: ToastType.error,
      );
      return;
    }

    // Go back to the stay the notice was given on and surface the
    // notice-submitted confirmation dialog there.
    Navigator.of(context).pushAndRemoveUntil(
      CurrentStayView.route(
        offer,
        showNoticeSubmittedDialog: true,
        noticeType: widget.noticeType,
        terminationDate: widget.terminationDate,
      ),
      (route) => route.settings.name == AppRoutes.myStaysView,
    );
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: const BorderSide(
        color: AppColors.backButtonBorderColor,
        width: 1.5,
      ),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).forwardMailNewResidence,
      ),
      bottomNavigationBar:
          _isKeyboardVisible
              ? KeyboardToolbar(focusNodes: [_addressFocusNode, _unitFocusNode])
              : SafeArea(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: 102.w,
                        height: 50.h,
                        child: Center(
                          child: GestureDetector(
                            onTap:
                                (_hasAddress || _isSubmitting)
                                    ? null
                                    : _onSubmit,
                            child: Text(
                              AppLocalizations.of(context).skip,
                              style: AppTextStyleSU.regular18(
                                (_hasAddress || _isSubmitting)
                                    ? const Color(0xFFE5E7EB)
                                    : AppColors.newPrimaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 243.w,
                        child: AppCommonButton(
                          text: AppLocalizations.of(context).continueButton,
                          backgroundColor: AppColors.newPrimaryColor,
                          isDisabled: !_hasAddress || _isSubmitting,
                          isLoading: _isSubmitting,
                          onPressed: () {
                            if (_hasAddress && !_isSubmitting) _onSubmit();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  8.verticalSpace,
                  RichText(
                    text: TextSpan(
                      text: AppLocalizations.of(context).forwardMailForwardYour,
                      style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(context).forwardMailMail,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.newPrimaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  24.verticalSpace,
                  Text(
                    AppLocalizations.of(context).forwardMailNewLocation,
                    style: AppTextStyleSU.regular16(
                      AppColors.subTextColor,
                    ).copyWith(letterSpacing: 0.32),
                  ),
                  8.verticalSpace,
                  GooglePlaceAutoCompleteTextField(
                    focusNode: _addressFocusNode,
                    showError: false,
                    clearData: () => _resetLocationSelection(),
                    textEditingController: _addressController,
                    googleAPIKey: googleApiKey,
                    textStyle: AppTextStyleSU.regular18(AppColors.primaryText),
                    inputDecoration: InputDecoration(
                      hintText: "",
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
                          _addressController.text.isNotEmpty
                              ? IconButton(
                                onPressed: () {
                                  _addressController.clear();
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
                    seperatedBuilder: const Divider(height: 0, thickness: 0.5),
                    placeType: PlaceType.geocode,
                    isLatLngRequired: true,
                    isCrossBtnShown: false,
                  ),
                  if (_hasAddress) ...[
                    24.verticalSpace,
                    Text(
                      AppLocalizations.of(context).forwardMailAptUnitNumber,
                      style: AppTextStyleSU.regular16(
                        AppColors.subTextColor,
                      ).copyWith(letterSpacing: 0.32),
                    ),
                    8.verticalSpace,
                    TextField(
                      controller: _unitController,
                      focusNode: _unitFocusNode,
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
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
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 16.h,
                        ),
                      ),
                    ),
                  ],
                  24.verticalSpace,
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16.r),
                      child: Container(
                        decoration:
                            _hasAddress
                                ? BoxDecoration(
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: AppColors.fieldBorderColor,
                                    width: 1.5,
                                  ),
                                )
                                : null,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16.r),
                          child: GoogleMap(
                            initialCameraPosition: CameraPosition(
                              target: _selectedLatLng,
                              zoom: 14.7,
                            ),
                            markers: _markers,
                            onMapCreated:
                                (controller) => _mapController = controller,
                            myLocationButtonEnabled: false,
                            zoomControlsEnabled: false,
                            compassEnabled: false,
                            mapToolbarEnabled: false,
                            tiltGesturesEnabled: false,
                          ),
                        ),
                      ),
                    ),
                  ),
                  16.verticalSpace,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
