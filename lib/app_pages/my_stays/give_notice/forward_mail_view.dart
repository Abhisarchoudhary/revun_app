import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/place_type.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:intl/intl.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/app_pages/my_stays/give_notice/choose_notice_type_view.dart';
import 'package:revun/app_pages/my_stays/give_notice/leave_notice_signing_view.dart';
import 'package:revun/app_pages/my_stays/give_notice/notice_submitted_dialog.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/my_stays/leave_notice_request.dart';
import 'package:revun/models/offer/offer.dart';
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
    setState(() => _isSubmitting = true);

    final offer = widget.offer;
    final isN9 = widget.noticeType == NoticeType.n9;

    final request = LeaveNoticeRequest(
      // The stay id is the upsert key; the backend derives property/owner from it.
      tenantStayId: offer?.id ?? '',
      tenantId: offer?.tenantId,
      propertyId: offer?.propertyId,
      ownerId: offer?.ownerId,
      address: _hasAddress ? _addressController.text.trim() : null,
      aptUnit: _hasAddress ? _unitController.text.trim() : null,
      moveOutDate: DateFormat('yyyy-MM-dd').format(widget.terminationDate),
      reasonForLeaving: widget.reasonForLeaving ?? '',
      writeReason: widget.writeReason,
      noticeType: isN9 ? 'N9' : 'N11',
      status: 'PENDING',
      isN9FormSigned: isN9,
      isN11FormSigned: !isN9,
    );

    Map<String, dynamic>? response;
    try {
      response = await MyStaysService.submitLeaveNotice(request);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }

    if (!mounted) return;

    final created = response != null &&
        (response['success'] == true ||
            response['status'] == true ||
            response['data'] != null ||
            (response['statusCode'] is int &&
                response['statusCode'] >= 200 &&
                response['statusCode'] < 300));

    // The backend auto-creates a LEAVE_NOTICE signable document — take the
    // tenant straight into the signing flow. Without a stay (offer) we can't
    // drive signing, so fall back to the plain confirmation dialog.
    if (created && offer != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => LeaveNoticeSigningView(
            offer: offer,
            formLabel: isN9 ? 'N9 Form' : 'N11 Form',
            documentId: _extractSigningDocumentId(response),
          ),
        ),
      );
    } else {
      NoticeSubmittedDialog.show(
        context,
        noticeType: widget.noticeType,
        terminationDate: widget.terminationDate,
      );
    }
  }

  /// Pull the freshly-created notice's signing document id out of the create
  /// response (key name varies), so the signing screen can skip re-resolving it.
  String? _extractSigningDocumentId(Map<String, dynamic>? response) {
    if (response == null) return null;
    final candidates = <dynamic>[
      response['signing_document_id'],
      response['document_id'],
    ];
    final data = response['data'];
    if (data is Map<String, dynamic>) {
      candidates..add(data['signing_document_id'])..add(data['document_id']);
      final doc = data['signing_document'] ?? data['document'];
      if (doc is Map<String, dynamic>) candidates.add(doc['id']);
    }
    for (final c in candidates) {
      if (c != null && c.toString().isNotEmpty) return c.toString();
    }
    return null;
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
                          backgroundColor:
                              _isSubmitting
                                  ? AppColors.newPrimaryColor
                                  : AppColors.disableButtonColor,
                          isDisabled: _isSubmitting,
                          onPressed: () {
                            if (!_isSubmitting) _onSubmit();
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
