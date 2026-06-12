import 'dart:async';
import 'dart:ui' as ui;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/place_type.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/pages/terms_and_conditions/terms_and_conditions_page.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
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

class CompanyLocationPage extends StatefulWidget {
  const CompanyLocationPage({super.key});

  @override
  State<CompanyLocationPage> createState() => _CompanyLocationPageState();
}

class _CompanyLocationPageState extends State<CompanyLocationPage> {
  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();
  late TextEditingController _searchController;
  final FocusNode _searchFocusNode = FocusNode();
  GoogleMapController? _mapController;
  Set<Marker> markers = {};
  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus = _searchFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  // Initial position (Toronto default)
  static const CameraPosition _kGooglePlex = CameraPosition(
    target: LatLng(43.6532, -79.3832),
    zoom: 14.4746,
  );

  LatLng? _pickedLocation;

  @override
  void initState() {
    super.initState();
    final state = context.read<AddPropertyCubit>().state.companyDetailsState;
    _searchController = TextEditingController(text: state?.companyAddress);
    if (state?.companyLat != null && state?.companyLng != null) {
      _pickedLocation = LatLng(state!.companyLat!, state.companyLng!);
      // We need to defer map update until map is created, but we can set markers
    }
    _searchFocusNode.addListener(_updateKeyboardVisibility);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.removeListener(_updateKeyboardVisibility);
    _searchFocusNode.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  void _onNext() {
    context.read<AddPropertyCubit>().updateCompanyDetails(
          companyAddress: _searchController.text,
          companyLat: _pickedLocation?.latitude,
          companyLng: _pickedLocation?.longitude,
        );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const TermsAndConditionsPage(),
      ),
    );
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
        _pickedLocation = newPosition;
        markers = {
          Marker(
            markerId: const MarkerId('picked'),
            icon: BitmapDescriptor.bytes(markerIcon),
            position: newPosition,
            draggable: true,
            onDragEnd: (LatLng newPos) async {
               debugPrint("Marker dragged to: $newPos");
               setState(() {
                 _pickedLocation = newPos;
               });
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
        
        if (formattedAddress != null && formattedAddress.isNotEmpty) {
          // Clear first to force the text field to update
          _searchController.clear();
          // Use post frame callback to ensure widget is updated
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              // Update UI Controllers
              _searchController.text = formattedAddress;
              _searchController.selection = TextSelection.fromPosition(
                TextPosition(offset: formattedAddress.length),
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
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyCompanyDetail,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      24.verticalSpace,
                      _buildLabel(
                        AppLocalizations.of(context).addPropertyCompanyLocation,
                      ),
                      8.verticalSpace,
                      _buildSearchField(),
                      4.verticalSpace,
                      _buildHelperText(
                        AppLocalizations.of(context)
                            .addPropertyCompanyAddressHelper,
                      ),
                      16.verticalSpace,
                      Expanded(child: _buildMap()),
                      16.verticalSpace,
                    ],
                  ),
                ),
              ),
              _buildBottomSection(),
            ],
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(focusNodes: [_searchFocusNode]),
            ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: AppTextStyleSU.regular16(
        const Color(0xFF6A7282),
        textHeight: 16 / 16,
      ),
    );
  }

  Widget _buildHelperText(String text) {
    return Text(
      text,
      style: AppTextStyleSU.regular14(
        const Color(0xFF6A7282),
        textHeight: 17 / 14,
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      height: 50.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
      ),
      child: GooglePlaceAutoCompleteTextField(
        focusNode: _searchFocusNode,
        textEditingController: _searchController,
        googleAPIKey: googleApiKey,
        inputDecoration: InputDecoration(
          hintText: "",
          border: InputBorder.none,
          focusedBorder: InputBorder.none,
          enabledBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: const Color(0xFFF3F4F6),
            width: 1.5,
          ),
        ),
        itemClick: (Prediction prediction) {
          _searchController.text = prediction.description ?? '';
          _searchController.selection = TextSelection.fromPosition(
            TextPosition(offset: _searchController.text.length),
          );
          if (prediction.lat != null && prediction.lng != null) {
            _updateMapMarkerAndPosition(prediction.lat!, prediction.lng!);
          } else {
             // Fallback or just search text
             // Ideally we should use getPlaceDetailWithLatLng logic
          }
          FocusManager.instance.primaryFocus?.unfocus();
        },
        getPlaceDetailWithLatLng: (Prediction prediction) {
           if (prediction.lat != null && prediction.lng != null) {
            _updateMapMarkerAndPosition(prediction.lat!, prediction.lng!);
          }
          FocusManager.instance.primaryFocus?.unfocus();
        },
        itemBuilder: (context, index, Prediction prediction) {
          return Container(
            padding: EdgeInsets.all(10),
            child: Row(
              children: [
                Icon(Icons.location_on, color: AppColors.primaryColor),
                SizedBox(width: 7),
                Expanded(
                  child: Text(
                    prediction.description ?? "",
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                ),
              ],
            ),
          );
        },
        seperatedBuilder: Divider(),
        placeType: PlaceType.geocode,
        isLatLngRequired: true,
      ),
    );
  }

  Widget _buildMap() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: GoogleMap(
        mapType: MapType.normal,
        initialCameraPosition: _pickedLocation != null
            ? CameraPosition(target: _pickedLocation!, zoom: 14.4746)
            : _kGooglePlex,
        onMapCreated: (GoogleMapController controller) {
          _controller.complete(controller);
          setState(() {
            _mapController = controller;
          });
          if (_pickedLocation != null) {
            _updateMapMarkerAndPosition(
              _pickedLocation!.latitude.toString(),
              _pickedLocation!.longitude.toString(),
            );
          }
        },
        onTap: (pos) async {
          setState(() {
            _pickedLocation = pos;
          });
          _updateMapMarkerAndPosition(pos.latitude.toString(), pos.longitude.toString());
          await _fetchAddressFromLatLng(pos.latitude, pos.longitude);
        },
        markers: markers,
        myLocationEnabled: true,
        myLocationButtonEnabled: false,
        zoomControlsEnabled: true,
      ),
    );
  }

  Widget _buildBottomSection() {
    bool isEnabled = _searchController.text.isNotEmpty && _pickedLocation != null;

    return Container(
      height: 110.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        children: [
          12.verticalSpace,
          AppCommonButtonContainer(
            text: AppLocalizations.of(context).next,
            height: 50.h,
            onPressed: isEnabled ? _onNext : () {},
            isDisabled: !isEnabled,
            borderRadius: BorderRadius.circular(16.r),
            borderColor: Colors.transparent,
            backgroundColor: isEnabled ? AppColors.primaryColor : AppColors.disableButtonColor,
            textColor: Colors.white,
          ),
        ],
      ),
    );
  }
}
