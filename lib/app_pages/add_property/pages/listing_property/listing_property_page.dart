import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:revun/app_pages/add_property/pages/listing_property/feature_accordion_item.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/app_pages/add_property/pages/listing_success/listing_success_page.dart';

class ListingPropertyPage extends StatefulWidget {
  const ListingPropertyPage({super.key});

  @override
  State<ListingPropertyPage> createState() => _ListingPropertyPageState();
}

class _ListingPropertyPageState extends State<ListingPropertyPage> {
  bool _expanded = false; // Note: This might conflict with local state in widgets if not careful, but looks unused here or used for something else?
  // Ah, the FeatureAccordionItem has its own state if not provided.
  // The variables below are for the section expansions (Show More).
  bool _showAllUnitFeatures = false;
  bool _showAllBuildingFeatures = false;

  @override
  void initState() {
    super.initState();
    _loadMarker();
  }
  GoogleMapController? _mapController;
  Set<Marker> markers = {};
  final LatLng _center = const LatLng(43.6532, -79.3832);

  Future<Uint8List> _getResizedMarkerIcon(String assetPath, double width, double height) async {
    final ByteData byteData = await rootBundle.load(assetPath);
    final codec = await ui.instantiateImageCodec(
      byteData.buffer.asUint8List(),
      targetWidth: width.toInt(),
      targetHeight: height.toInt(),
    );
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final byteDataResized = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteDataResized!.buffer.asUint8List();
  }

  /// Creates a custom marker with property image inside a rounded square container (50x50)
  Future<Uint8List> _createPropertyImageMarker(String imagePath) async {
    // Load the property image
    final ByteData byteData = await rootBundle.load(imagePath);
    final ui.Codec codec = await ui.instantiateImageCodec(
      byteData.buffer.asUint8List(),
      targetWidth: 150,
      targetHeight: 150,
    );
    final ui.FrameInfo frameInfo = await codec.getNextFrame();
    final ui.Image propertyImage = frameInfo.image;

    // Canvas dimensions for the marker (50x50 as per Figma)
    const double markerSize = 60; // Slightly larger for better visibility on map
    const double imageSize = 50;
    const double borderWidth = 3;
    const double cornerRadius = 16; // More rounded corners

    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);

    // Position for centered image
    const double left = (markerSize - imageSize) / 2;
    const double top = (markerSize - imageSize) / 2;

    // Draw shadow first (behind everything)
    final Paint shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.25)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 4);
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left + 1, top + 2, imageSize, imageSize),
        const Radius.circular(cornerRadius),
      ),
      shadowPaint,
    );

    // Draw white border/background
    final Paint borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left - borderWidth, top - borderWidth, imageSize + borderWidth * 2, imageSize + borderWidth * 2),
        const Radius.circular(cornerRadius + 2),
      ),
      borderPaint,
    );

    // Clip and draw the property image
    final Rect imageRect = Rect.fromLTWH(left, top, imageSize, imageSize);
    
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(
      imageRect,
      const Radius.circular(cornerRadius),
    ));
    
    // Draw the property image scaled to fit
    final Rect srcRect = Rect.fromLTWH(
      0, 0,
      propertyImage.width.toDouble(),
      propertyImage.height.toDouble(),
    );
    canvas.drawImageRect(propertyImage, srcRect, imageRect, Paint());
    canvas.restore();

    // Convert to image
    final ui.Image finalImage = await recorder.endRecording().toImage(
      markerSize.toInt(),
      markerSize.toInt(),
    );
    final ByteData? finalByteData = await finalImage.toByteData(
      format: ui.ImageByteFormat.png,
    );
    return finalByteData!.buffer.asUint8List();
  }

  void _loadMarker() async {
    try {
      // Create custom marker with property image
      final icon = await _createPropertyImageMarker(ImagePath.modernHouse);

      setState(() {
        markers = {
          Marker(
            markerId: const MarkerId('property-location'),
            icon: BitmapDescriptor.bytes(icon),
            position: _center,
            anchor: const Offset(0.5, 1.0), // Anchor at bottom center
          ),
        };
      });
    } catch (e) {
      debugPrint("Error loading marker: $e");
      // Fallback to simple pin if custom marker fails
      try {
        final fallbackIcon = await _getResizedMarkerIcon(ImagePath.addPropertyPin, 100, 140);
        setState(() {
          markers = {
            Marker(
              markerId: const MarkerId('property-location'),
              icon: BitmapDescriptor.bytes(fallbackIcon),
              position: _center,
            ),
          };
        });
      } catch (_) {}
    }
  }
  
  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }


  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // SingleChildScrollView for content
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderImage(),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            24.verticalSpace,
                            _buildPriceSection(),
                            16.verticalSpace,
                            _buildAddressSection(),
                            24.verticalSpace,
                            _buildAmenitiesSection(),
                            24.verticalSpace,
                            _buildPropertyTypeSection(),
                            32.verticalSpace,
                            _buildUnitFeaturesSection(),
                            32.verticalSpace,
                            _buildBuildingFeaturesSection(),
                            32.verticalSpace,
                            _buildLocationSection(),
                            32.verticalSpace,
                            _buildDescriptionSection(),
                            40.verticalSpace, // Bottom padding for scrolling
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Bottom Button Container
              Container(
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 34.h),
                decoration: const BoxDecoration(
                  color: Colors.white,
                ),
                child: AppCommonButtonContainer(
                  text: AppLocalizations.of(context).listingPropertyListButton,
                  onPressed: () async {
                    final success = await context.read<AddPropertyCubit>().submitFullProperty();
                    if (success) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ListingSuccessPage(),
                        ),
                      );
                    }
                  },
                  height: 50.h,
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
            ],
          ),
          
          // Custom Back Button Overlay
          Positioned(
            top: 50.h,
            left: 16.w,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2), // Frosted look
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_back_ios_new,
                  color: Colors.white,
                  size: 20.w,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderImage() {
    return SizedBox(
      height: 400.h,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            ImagePath.modernHouse, // Using existing asset
            fit: BoxFit.cover,
          ),
          // Media Counter Badge
          Positioned(
            bottom: 16.h,
            right: 16.w,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1F2937),
                borderRadius: BorderRadius.circular(30.r),
              ),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                   SvgPicture.asset(
                    ImagePath.galleryIcon,
                    width: 20.w,
                    height: 20.w,
                    colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
                  ),
                  8.horizontalSpace,
                  Text(
                    "14",
                    style: AppTextStyleSU.semiBold16(Colors.white),
                  ),
                  16.horizontalSpace,
                  SvgPicture.asset(
                    ImagePath.videoIcon,
                    width: 20.w,
                    height: 20.w,
                    colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
                  ),
                  8.horizontalSpace,
                  Text(
                    "01",
                    style: AppTextStyleSU.semiBold16(Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSection() {
    return Text(
      "\$1650",
      style: TextStyle(
        fontSize: 32.sp,
        fontWeight: FontWeight.w800,
        color: AppColors.primaryColor,
        fontFamily: 'Helvetica', // Ensuring strong brand font
      ),
    );
  }

  Widget _buildAddressSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Icon(
                Icons.location_on_outlined,
                color: AppColors.primaryColor,
                size: 20.w,
              ),
            ),
            8.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "422 Cherry Street",
                    style: AppTextStyleSU.semiBold18(
                      AppColors.primaryColor,
                      textHeight: 1.3,
                    ).copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    "Mississauga, ON, M5V 2M9, Canada",
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryColor,
                       textHeight: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        12.verticalSpace,
         SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildAmenityPill(ImagePath.bedIcon, "3 Bedrooms + Den"),
              6.horizontalSpace,
              _buildAmenityPill(ImagePath.bathroomIcon, "2.5 Bathrooms"),
              6.horizontalSpace,
              _buildAmenityPill(ImagePath.parkingIcon, "2 Parking"),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAmenityPill(String iconPath, String text) {
     return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          iconPath,
          width: 20.w,
          height: 20.h,
          colorFilter: ColorFilter.mode(Colors.black, BlendMode.srcIn),
        ),
        6.horizontalSpace,
        Text(
          text,
          style: AppTextStyleSU.regular14(
            Colors.black,
          ),
        ),
      ],
    );
  }

  // Merged into Address section for better alignment with screenshot spacing
  Widget _buildAmenitiesSection() {
    return SizedBox.shrink(); 
  }

  Widget _buildPropertyTypeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Property Type",
          style: AppTextStyleSU.semiBold18(
            AppColors.primaryColor,
          ),
        ),
        16.verticalSpace,
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFF3F4F6)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              SvgPicture.asset(
                ImagePath.detachedHouseIcon,
                width: 32.w,
                height: 32.w,
                 colorFilter: ColorFilter.mode(AppColors.primaryColor, BlendMode.srcIn),
              ),
              12.horizontalSpace,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Detached House",
                    style: AppTextStyleSU.semiBold16(
                      AppColors.primaryColor,
                    ),
                  ),
                  4.verticalSpace,
                  Text(
                    "Full House",
                    style: AppTextStyleSU.regular14(
                      AppColors.lightText,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUnitFeaturesSection() {
    final allFeatures = [
      FeatureAccordionItem(
        title: "General Info",
        isExpanded: true,
        children: [
          FeatureRow(iconPath: ImagePath.availableDateIcon, title: "Available Date", subtitle: "Sep 1, 2025"),
          FeatureRow(iconPath: ImagePath.bedIcon, title: "Bedrooms", subtitle: "2 + Den"),
          FeatureRow(iconPath: ImagePath.bathroomIcon, title: "Bathrooms", subtitle: "3"),
          FeatureRow(iconPath: ImagePath.parkingIcon, title: "Parking garage", subtitle: "01"),
          FeatureRow(iconPath: ImagePath.unitLockerIcon, title: "Locker/Storage", subtitle: "01"),
          FeatureRow(iconPath: ImagePath.squareFeetIcon, title: "Square feet", subtitle: "1200 sqft."),
          FeatureRow(iconPath: ImagePath.propertyConditionIcon, title: "Property Condition", subtitle: "Great", isLast: true),
        ],
      ),
      FeatureAccordionItem(
        title: "Living Room",
        isPending: true,
        children: [], // Empty to show Pending
      ),
      FeatureAccordionItem(
        title: "Kitchen",
        isPending: true,
        children: [], // Empty to show Pending
      ),
       FeatureAccordionItem(title: "Bedrooms", isPending: true, children: []),
       FeatureAccordionItem(title: "Bathroom", isPending: true, children: [], isLast: true),
    ];

    final displayedFeatures = _showAllUnitFeatures ? allFeatures : allFeatures.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Unit Features",
          style: AppTextStyleSU.semiBold18(
            AppColors.primaryColor,
          ),
        ),
        16.verticalSpace,
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
            boxShadow: [
               BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              ...displayedFeatures,
              if (allFeatures.length > 3)
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _showAllUnitFeatures = !_showAllUnitFeatures;
                    });
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    child: Text(
                      _showAllUnitFeatures ? "Show Less" : "Show More",
                      style: AppTextStyleSU.semiBold14(Colors.black),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }



  Widget _buildBuildingFeaturesSection() {
    final allFeatures = [
      FeatureAccordionItem(
        title: "Property Info",
        isExpanded: true,
        children: [
          FeatureRow(iconPath: ImagePath.addressIcon, title: "Address", subtitle: "422 Cherry Street"),
          FeatureRow(iconPath: ImagePath.cityIcon, title: "City", subtitle: "Toronto"),
          FeatureRow(iconPath: ImagePath.provinceIcon, title: "Province", subtitle: "Ontario"),
          FeatureRow(iconPath: ImagePath.postalCodeZipIcon, title: "Postal/Zip Code", subtitle: "M5V 2M9"),
          FeatureRow(iconPath: ImagePath.countryIcon, title: "Country", subtitle: "Canada"),
          FeatureRow(iconPath: ImagePath.categoryIcon, title: "Category", subtitle: "Condominium"),
          FeatureRow(iconPath: ImagePath.dateOfConstructionIcon, title: "Date of Construction", subtitle: "2010"),
          FeatureRow(iconPath: ImagePath.numberOfFloorsIcon, title: "Number of Floors", subtitle: "06"),
          FeatureRow(iconPath: ImagePath.condoCorporationIcon, title: "Condo corporation", subtitle: "TSCC-135"),
          FeatureRow(iconPath: ImagePath.buildingNameIcon, title: "Building Name", subtitle: "SeventyFive"),
          FeatureRow(iconPath: ImagePath.buildingManagementIcon, title: "Building Management", subtitle: "Del Property Management", isLast: true),
        ],
      ),
      FeatureAccordionItem(
        title: "Included Utilities",
        isExpanded: true,
        children: [
          UtilityRow(iconPath: ImagePath.unitElectricityIcon, title: "Electricity", subtitle: "Provider Name", percentage: 0.85),
          UtilityRow(iconPath: ImagePath.unitWaterIcon, title: "Water", subtitle: "Provider Name", percentage: 0.50),
          UtilityRow(iconPath: ImagePath.unitGasIcon, title: "Gas", subtitle: "Provider Name", percentage: 0.60),
          UtilityRow(iconPath: ImagePath.unitHotWaterTankIcon, title: "Hot water tank", subtitle: "Provider Name", percentage: 0.80),
          UtilityRow(iconPath: ImagePath.unitInternetIcon, title: "Internet", subtitle: "Provider Name", percentage: 1.0),
          UtilityRow(iconPath: ImagePath.unitCableTVIcon, title: "Cable TV", subtitle: "Provider Name", percentage: 0.0, isLast: true),
        ],
      ),
      FeatureAccordionItem(title: "Parking & Transportation", isPending: true, children: []),
      FeatureAccordionItem(title: "Outdoor Amenities", isPending: true, children: []),
      FeatureAccordionItem(title: "Recreational Amenities", isPending: true, children: [], isLast: true),
    ];

    final displayedFeatures = _showAllBuildingFeatures ? allFeatures : allFeatures.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
         Text(
          "Building Features",
          style: AppTextStyleSU.semiBold18(
            AppColors.primaryColor,
          ),
        ),
        16.verticalSpace,
         Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
            boxShadow: [
               BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              ...displayedFeatures,
              if (allFeatures.length > 3)
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _showAllBuildingFeatures = !_showAllBuildingFeatures;
                    });
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    child: Text(
                      _showAllBuildingFeatures ? "Show Less" : "Show More",
                      style: AppTextStyleSU.semiBold14(Colors.black),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
  
  
  Widget _buildLocationSection() {
     return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Explore The Location",
          style: AppTextStyleSU.semiBold18(
            AppColors.primaryColor,
          ),
        ),
        16.verticalSpace,
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: SizedBox(
                height: 340.h,
                width: double.infinity,
                child: GoogleMap(
                  mapType: MapType.normal,
                  initialCameraPosition: CameraPosition(
                    target: _center,
                    zoom: 15,
                  ),
                  onMapCreated: (controller) {
                     _mapController = controller;
                  },
                  markers: markers,
                  compassEnabled: false,
                  myLocationEnabled: false,
                  zoomControlsEnabled: false,
                  mapToolbarEnabled: false,
                  myLocationButtonEnabled: false,
                  zoomGesturesEnabled: true,
                  scrollGesturesEnabled: true,
                  rotateGesturesEnabled: true,
                  tiltGesturesEnabled: true,
                ),
              ),
            ),
            // Expand icon overlay
            Positioned(
              top: 12.h,
              right: 12.w,
              child: Container(
                width: 36.w,
                height: 36.w,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.open_in_full,
                  color: Colors.white,
                  size: 18.w,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }


  Widget _buildDescriptionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Know The Place",
          style: AppTextStyleSU.semiBold18(
            AppColors.primaryColor,
          ),
        ),
        22.verticalSpace,
        Text(
          "Welcome to this 2-bedroom, 2-bath residence in a stunning bay-fronted limestone townhouse, ideally situated on the border of clinton hill and bedford-stuyvesant.",
          style: AppTextStyleSU.regular14(
            const Color(0xFF1F2937),
             textHeight: 1.5,
          ),
        ),
        16.verticalSpace,
        Text(
           "Step into a beautifully designed, south-facing kitchen, bathed in natural sunlight and equipped with top-of-the-line stainless steel appliances, ample counter space, and generous storage—perfect for everyday living and entertaining.",
           style: AppTextStyleSU.regular14(
            const Color(0xFF1F2937),
             textHeight: 1.5,
           ),
        ),
         20.verticalSpace,
         Center(
          child: Text(
            "Show More",
            style: AppTextStyleSU.semiBold14(
              AppColors.primaryColor,
            ).copyWith(decoration: TextDecoration.underline),
          ),
        ),
      ],
    );
  }
}
