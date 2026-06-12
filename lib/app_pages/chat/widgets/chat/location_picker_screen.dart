import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

/// Location data returned from the picker
class LocationPickerResult {
  final double latitude;
  final double longitude;
  final String? address;
  final String? placeName;
  final bool isLiveLocation;

  LocationPickerResult({
    required this.latitude,
    required this.longitude,
    this.address,
    this.placeName,
    this.isLiveLocation = false,
  });

  Map<String, dynamic> toMap() => {
    'latitude': latitude,
    'longitude': longitude,
    'address': address,
    'place_name': placeName,
    'is_live_location': isLiveLocation,
  };
}

/// Screen for picking a location to share in chat
class LocationPickerScreen extends StatefulWidget {
  /// User's avatar URL for display on map
  final String? userAvatarUrl;

  /// User's name for initials if no avatar
  final String? userName;

  const LocationPickerScreen({super.key, this.userAvatarUrl, this.userName});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  GoogleMapController? _mapController;
  Position? _currentPosition;
  LatLng? _selectedPosition; // The position at map center (for sending)
  bool _isLoading = true;
  String? _errorMessage;
  int _selectedTabIndex = 0; // 0 = Upcoming Events, 1 = My Properties

  // Default position (Toronto area based on screenshot)
  static const LatLng _defaultPosition = LatLng(43.6905, -79.3832);

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Check if location services are enabled
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _isLoading = false;
          _errorMessage =
              AppLocalizations.of(context).locationPickerServicesDisabled;
        });
        return;
      }

      // Check and request permission
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _isLoading = false;
            _errorMessage =
                AppLocalizations.of(context).locationPickerPermissionDenied;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _isLoading = false;
          _errorMessage = AppLocalizations.of(
            context,
          ).locationPickerPermissionPermanentlyDenied;
        });
        return;
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      setState(() {
        _currentPosition = position;
        _selectedPosition = LatLng(position.latitude, position.longitude);
        _isLoading = false;
      });

      // Animate camera to current position
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(position.latitude, position.longitude),
          15,
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to get location: ${e.toString()}';
      });
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;

    // If we already have position, move to it
    if (_currentPosition != null) {
      controller.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          15,
        ),
      );
    }
  }

  /// Called when camera stops moving - update selected position to map center
  void _onCameraIdle() async {
    if (_mapController == null) return;

    final visibleRegion = await _mapController!.getVisibleRegion();
    final centerLat =
        (visibleRegion.northeast.latitude + visibleRegion.southwest.latitude) /
        2;
    final centerLng =
        (visibleRegion.northeast.longitude +
            visibleRegion.southwest.longitude) /
        2;

    setState(() {
      _selectedPosition = LatLng(centerLat, centerLng);
    });
  }

  void _sendLiveLocation() {
    final position = _selectedPosition;
    if (position == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).locationPickerUnableToGetLocation,
          ),
        ),
      );
      return;
    }

    Navigator.of(context).pop(
      LocationPickerResult(
        latitude: position.latitude,
        longitude: position.longitude,
        placeName: 'Live Location',
        isLiveLocation: true,
      ),
    );
  }

  void _sendCurrentLocation() {
    final position = _selectedPosition;
    if (position == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).locationPickerUnableToGetLocation,
          ),
        ),
      );
      return;
    }

    Navigator.of(context).pop(
      LocationPickerResult(
        latitude: position.latitude,
        longitude: position.longitude,
        placeName: 'Current Location',
        isLiveLocation: false,
      ),
    );
  }

  /// Move camera back to user's current location
  void _goToMyLocation() {
    if (_currentPosition != null && _mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          15,
        ),
      );
    }
  }

  String _getInitials(String? name) {
    if (name == null || name.isEmpty) return 'U';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Google Map (no markers - we use overlay instead)
          GoogleMap(
            onMapCreated: _onMapCreated,
            onCameraIdle: _onCameraIdle,
            initialCameraPosition: CameraPosition(
              target:
                  _currentPosition != null
                      ? LatLng(
                        _currentPosition!.latitude,
                        _currentPosition!.longitude,
                      )
                      : _defaultPosition,
              zoom: 14,
            ),
            myLocationEnabled: false,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            // No markers - we use a fixed overlay marker instead
            markers: {
              Marker(
                markerId: MarkerId('user'),
                position: LatLng(
                  _currentPosition!.latitude,
                  _currentPosition!.longitude,
                ),
              ),
            },
          ),

          // Back button
          Positioned(
            top: MediaQuery.of(context).padding.top + 8.h,
            left: 16.w,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  color: Colors.grey.shade600.withValues(alpha: 0.8),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_back_ios_new,
                  color: Colors.white,
                  size: 20.sp,
                ),
              ),
            ),
          ),

          // My location button
          if (_currentPosition != null && !_isLoading)
            Positioned(
              top: MediaQuery.of(context).padding.top + 8.h,
              right: 16.w,
              child: GestureDetector(
                onTap: _goToMyLocation,
                child: Container(
                  width: 44.r,
                  height: 44.r,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.my_location,
                    color: AppColors.primaryColor,
                    size: 22.sp,
                  ),
                ),
              ),
            ),

          // Loading indicator
          if (_isLoading) const Center(child: CircularProgressIndicator()),

          // Error message
          if (_errorMessage != null && !_isLoading)
            Center(
              child: Container(
                margin: EdgeInsets.all(16.r),
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_off,
                      size: 48.sp,
                      color: AppColors.errorColor,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: AppTextStyleSU.medium14(AppColors.primaryText),
                    ),
                    SizedBox(height: 16.h),
                    ElevatedButton(
                      onPressed: _getCurrentLocation,
                      child: Text(AppLocalizations.of(context).retry),
                    ),
                  ],
                ),
              ),
            ),

          // Bottom sheet
          _buildBottomSheet(),
        ],
      ),
    );
  }

  Widget _buildUserAvatarMarker() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 60.r,
          height: 60.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.verifyColor, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipOval(
            child:
                widget.userAvatarUrl != null
                    ? CachedNetworkImage(
                      imageUrl: widget.userAvatarUrl!,
                      fit: BoxFit.cover,
                      placeholder:
                          (context, url) => Container(
                            color: AppColors.searchFieldBGColor,
                            child: Center(
                              child: Text(
                                _getInitials(widget.userName),
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.primaryColor,
                                ),
                              ),
                            ),
                          ),
                      errorWidget:
                          (context, url, error) => Container(
                            color: AppColors.searchFieldBGColor,
                            child: Center(
                              child: Text(
                                _getInitials(widget.userName),
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.primaryColor,
                                ),
                              ),
                            ),
                          ),
                    )
                    : Container(
                      color: AppColors.searchFieldBGColor,
                      child: Center(
                        child: Text(
                          _getInitials(widget.userName),
                          style: AppTextStyleSU.semiBold18(
                            AppColors.primaryColor,
                          ),
                        ),
                      ),
                    ),
          ),
        ),
        // Pin pointer below avatar
        CustomPaint(
          size: Size(20.w, 10.h),
          painter: _TrianglePainter(color: AppColors.verifyColor),
        ),
      ],
    );
  }

  Widget _buildBottomSheet() {
    return DraggableScrollableSheet(
      initialChildSize: 0.35,
      minChildSize: 0.2,
      maxChildSize: 0.7,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: ListView(
            controller: scrollController,
            padding: EdgeInsets.zero,
            children: [
              // Drag handle
              Center(
                child: Container(
                  margin: EdgeInsets.only(top: 12.h, bottom: 16.h),
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),

              // Live location option
              _buildLocationOption(
                icon: Icons.wifi_tethering,
                title: AppLocalizations.of(context).locationPickerLiveLocation,
                onTap: _sendLiveLocation,
              ),

              // Current location option
              _buildLocationOption(
                icon: Icons.location_on_outlined,
                title:
                    AppLocalizations.of(context).locationPickerCurrentLocation,
                onTap: _sendCurrentLocation,
              ),

              SizedBox(height: 16.h),

              // Tabs
              _buildTabs(),

              SizedBox(height: 16.h),

              // Content based on selected tab
              _buildTabContent(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLocationOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primaryText, size: 24.sp),
            SizedBox(width: 16.w),
            Text(title, style: AppTextStyleSU.medium16(AppColors.primaryText)),
          ],
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          _buildTab(
            AppLocalizations.of(context).locationPickerUpcomingEvents,
            0,
          ),
          SizedBox(width: 24.w),
          _buildTab(AppLocalizations.of(context).locationPickerMyProperties, 1),
        ],
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    final isSelected = _selectedTabIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTabIndex = index;
        });
      },
      child: Column(
        children: [
          Text(
            title,
            style:
                isSelected
                    ? AppTextStyleSU.semiBold16(AppColors.primaryText)
                    : AppTextStyleSU.medium16(AppColors.secondaryText),
          ),
          SizedBox(height: 8.h),
          Container(
            height: 2.h,
            width: title.length * 8.0.w,
            color: isSelected ? AppColors.primaryColor : Colors.transparent,
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        children: [
          Container(
            height: 100.h,
            decoration: BoxDecoration(
              color: AppColors.searchFieldBGColor,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Center(
              child: Text(
                _selectedTabIndex == 0
                    ? AppLocalizations.of(context).locationPickerNoUpcomingEvents
                    : AppLocalizations.of(context).locationPickerNoProperties,
                style: AppTextStyleSU.regular14(AppColors.secondaryText),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter for triangle pointer below avatar
class _TrianglePainter extends CustomPainter {
  final Color color;

  _TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.fill;

    final path =
        Path()
          ..moveTo(size.width / 2, size.height)
          ..lineTo(0, 0)
          ..lineTo(size.width, 0)
          ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
