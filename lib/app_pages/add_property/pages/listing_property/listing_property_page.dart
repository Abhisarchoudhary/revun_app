import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/app_pages/add_property/add_property_cubit.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/app_pages/add_property/pages/listing_success/listing_success_page.dart';

class ListingPropertyPage extends StatefulWidget {
  const ListingPropertyPage({super.key});

  @override
  State<ListingPropertyPage> createState() => _ListingPropertyPageState();
}

class _ListingPropertyPageState extends State<ListingPropertyPage> {
  bool _expanded = false; // Note: This might conflict with local state in widgets if not careful, but looks unused here or used for something else?
  // Ah, the _FeatureAccordionItem has its own state if not provided.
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
                  text: "List Property",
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
                    "704-75 Portland St.",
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
      _FeatureAccordionItem(
        title: "General Info",
        isExpanded: true,
        children: [
          _FeatureRow(iconPath: ImagePath.availableDateIcon, title: "Available Date", subtitle: "Sep 1, 2025"),
          _FeatureRow(iconPath: ImagePath.bedIcon, title: "Bedrooms", subtitle: "2 + Den"),
          _FeatureRow(iconPath: ImagePath.bathroomIcon, title: "Bathrooms", subtitle: "3"),
          _FeatureRow(iconPath: ImagePath.parkingIcon, title: "Parking garage", subtitle: "01"),
          _FeatureRow(iconPath: ImagePath.unitLockerIcon, title: "Locker/Storage", subtitle: "01"),
          _FeatureRow(iconPath: ImagePath.squareFeetIcon, title: "Square feet", subtitle: "1200 sqft."),
          _FeatureRow(iconPath: ImagePath.propertyConditionIcon, title: "Property Condition", subtitle: "Great", isLast: true),
        ],
      ),
      _FeatureAccordionItem(
        title: "Living Room",
        isExpanded: true,
        children: [
          // Living room image banner
          _LivingRoomImageBanner(),
          16.verticalSpace,
          // Feature items
          _FeatureRow(iconPath: ImagePath.flooring, title: "Flooring", subtitle: "Hardwood"),
          _FeatureRow(iconPath: ImagePath.fireplaceIcon, title: "Fireplace", subtitle: "Electric Fireplace"),
          _FeatureRow(iconPath: ImagePath.unitBalconyIcon, title: "Balcony", subtitle: "Open Balcony"),
          _FeatureRow(iconPath: ImagePath.unitWindowIcon, title: "Window", subtitle: "Yes"),
          _FeatureRow(iconPath: ImagePath.windowCoverinIcon, title: "Window Cover", subtitle: "Roller Blinds"),
          // Nested Included Furniture accordion
          _NestedFurnitureAccordion(),
        ],
      ),
      _FeatureAccordionItem(
        title: "Kitchen",
        isExpanded: true,
        children: [
          // Kitchen image banner
          _KitchenImageBanner(),
          16.verticalSpace,
          // Feature items
          _FeatureRow(iconPath: ImagePath.counterTop, title: "Countertop", subtitle: "Marble"),
          _FeatureRow(iconPath: ImagePath.flooring, title: "Flooring", subtitle: "Hardwood"),
          _FeatureRow(iconPath: ImagePath.lastRenovated, title: "Last Renovated", subtitle: "2025"),
          _FeatureRow(iconPath: ImagePath.unitWindowIcon, title: "Windows", subtitle: "Yes"),
          _FeatureRow(iconPath: ImagePath.windowCoverinIcon, title: "Window covering", subtitle: "Included"),
          // Nested Included Furniture accordion
          _KitchenFurnitureAccordion(),
          18.verticalSpace, // Spacing matching FeatureRow bottom padding
          // Nested Kitchen Appliances accordion
          _KitchenAppliancesAccordion(),
        ],
      ),
       _FeatureAccordionItem(
        title: "Bedrooms",
        isExpanded: false,
        children: [
          // Bedroom 1 nested accordion
          _BedroomItemAccordion(bedroomNumber: 1),
          18.verticalSpace,
          // Bedroom 2 nested accordion
          _BedroomItemAccordion(bedroomNumber: 2),
        ],
      ),
      // Den section
      _FeatureAccordionItem(
        title: "Den",
        isExpanded: false,
        children: [
          // Den image banner (using bedroom image as proxy)
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: Image.asset(
              ImagePath.bedroomImage2,
              width: double.infinity,
              height: 120.h,
              fit: BoxFit.cover,
            ),
          ),
          16.verticalSpace,
          // Den feature rows
          _FeatureRow(iconPath: ImagePath.unitBedIcon, title: "Den as bedroom", subtitle: "Yes"),
          _FeatureRow(iconPath: ImagePath.flooring, title: "Flooring", subtitle: "Hardwood"),
          _FeatureRow(iconPath: ImagePath.closetsIcon, title: "Closets", subtitle: "Walk-In Closet"),
          _FeatureRow(iconPath: ImagePath.fireplace, title: "Fireplace", subtitle: "Wood-Burning Fireplace"),
          _FeatureRow(iconPath: ImagePath.unitWindowIcon, title: "Window", subtitle: "Yes"),
          _FeatureRow(iconPath: ImagePath.windowCoverinIcon, title: "Window Cover", subtitle: "Roller Blinds"),
          // Nested Included Furniture accordion
          _DenFurnitureAccordion(),
        ],
      ),
      // Bathrooms section (multiple bathrooms like bedrooms)
      _FeatureAccordionItem(
        title: "Bathrooms",
        isExpanded: false,
        children: [
          // Bathroom 1 nested accordion
          _BathroomItemAccordion(bathroomNumber: 1),
          18.verticalSpace,
          // Bathroom 2 nested accordion
          _BathroomItemAccordion(bathroomNumber: 2),
        ],
      ),
      // Laundry & HVAC section (matching Figma design)
      _FeatureAccordionItem(
        title: "Laundry & HVAC",
        isExpanded: false,
        children: [
          // Laundry & HVAC image banner
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: Image.asset(
              ImagePath.laundryImage,
              width: double.infinity,
              height: 120.h,
              fit: BoxFit.cover,
            ),
          ),
          16.verticalSpace,
          // Feature rows from Figma
          _FeatureRow(iconPath: ImagePath.unitAirConditioningIcon, title: "Central HVAC", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.unitHeatingIcon, title: "Heating & A/C Unit", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.unitHeatingIcon, title: "Heated Floors", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.unitDryerIcon, title: "Washer & Dryer", subtitle: "Included"),
          // Extra appliances nested accordion (6 items)
          _ExtraAppliancesAccordion(),
        ],
        isLast: true,
      ),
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
      _FeatureAccordionItem(
        title: "Property Info",
        isExpanded: true,
        children: [
          _FeatureRow(iconPath: ImagePath.addressIcon, title: "Address", subtitle: "75 Portland Street"),
          _FeatureRow(iconPath: ImagePath.cityIcon, title: "City", subtitle: "Toronto"),
          _FeatureRow(iconPath: ImagePath.provinceIcon, title: "Province", subtitle: "Ontario"),
          _FeatureRow(iconPath: ImagePath.postalCodeZipIcon, title: "Postal/Zip Code", subtitle: "M5V 2M9"),
          _FeatureRow(iconPath: ImagePath.countryIcon, title: "Country", subtitle: "Canada"),
          _FeatureRow(iconPath: ImagePath.categoryIcon, title: "Category", subtitle: "Condominium"),
          _FeatureRow(iconPath: ImagePath.dateOfConstructionIcon, title: "Date of Construction", subtitle: "2010"),
          _FeatureRow(iconPath: ImagePath.numberOfFloorsIcon, title: "Number of Floors", subtitle: "06"),
          _FeatureRow(iconPath: ImagePath.condoCorporationIcon, title: "Condo corporation", subtitle: "TSCC-135"),
          _FeatureRow(iconPath: ImagePath.buildingNameIcon, title: "Building Name", subtitle: "SeventyFive"),
          _FeatureRow(iconPath: ImagePath.buildingManagementIcon, title: "Building Management", subtitle: "Del Property Management", isLast: true),
        ],
      ),
      _FeatureAccordionItem(
        title: "Included Utilities",
        isExpanded: true,
        children: [
          _UtilityRow(iconPath: ImagePath.unitElectricityIcon, title: "Electricity", subtitle: "Provider Name", percentage: 0.85),
          _UtilityRow(iconPath: ImagePath.unitWaterIcon, title: "Water", subtitle: "Provider Name", percentage: 0.50),
          _UtilityRow(iconPath: ImagePath.unitGasIcon, title: "Gas", subtitle: "Provider Name", percentage: 0.60),
          _UtilityRow(iconPath: ImagePath.unitHotWaterTankIcon, title: "Hot water tank", subtitle: "Provider Name", percentage: 0.80),
          _UtilityRow(iconPath: ImagePath.unitInternetIcon, title: "Internet", subtitle: "Provider Name", percentage: 1.0),
          _UtilityRow(iconPath: ImagePath.unitCableTVIcon, title: "Cable TV", subtitle: "Provider Name", percentage: 0.0, isLast: true),
        ],
      ),
      // Parking & Transportation (10 items) - with count badge
      _FeatureAccordionItem(
        title: "Parking & Transportation",
        isExpanded: false,
        itemCount: 10,
        children: [
          // Parking image banner
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: Image.asset(
              ImagePath.parkingImage,
              width: double.infinity,
              height: 120.h,
              fit: BoxFit.cover,
            ),
          ),
          16.verticalSpace,
          // All 10 items from ParkingInfoState
          _FeatureRow(iconPath: ImagePath.remoteGarage, title: "Remote garage", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.buildingVisitorsParkingIcon, title: "Visitors parking", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.buildingParkingGarageIcon, title: "Parking garage", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.buildingSubwayAccessIcon, title: "Subway access", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.buildingBusTransitIcon, title: "Bus transit", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.buildingCarWashIcon, title: "Car wash", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.buildingEVChargingPointIcon, title: "EV charging station", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.buildingBikeStorageIcon, title: "Bike storage", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.buildingParkingSecurityIcon, title: "Parking security", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.wheelchairAccessIcon, title: "Wheelchair Access", subtitle: "Included"),
        ],
      ),
      // Outdoor Amenities (13 items) - with count badge
      _FeatureAccordionItem(
        title: "Outdoor Amenities",
        isExpanded: false,
        itemCount: 13,
        children: [
          // Outdoor amenities image banner
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: Image.asset(
              ImagePath.outdoorAmenitiesImage,
              width: double.infinity,
              height: 120.h,
              fit: BoxFit.cover,
            ),
          ),
          16.verticalSpace,
          // All 13 items from OutdoorAmenitiesState
          _FeatureRow(iconPath: ImagePath.barbecueAreaIcon, title: "Barbecue area", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.rooftopPatioIcon, title: "Rooftop Patio", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.outdoorPoolAmenitiesIcon, title: "Outdoor Pool", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.outdoorGames, title: "Outdoor Games", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.patioIcon, title: "Patio", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.childPlayAreaAmenitiesIcon, title: "Child Play Area", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.cabanasIcon, title: "Cabanas", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.buildingFirePitIcon, title: "Fire pit", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.buildingJacuzziIcon, title: "Jacuzzi", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.buildingGardenIcon, title: "Garden/Lawn", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.buildingSportsFacilitiesIcon, title: "Sports Facilities", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.buildingOutdoorLightIcon, title: "Outdoor Light", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.buildingFencingIcon, title: "Fencing", subtitle: "Included"),
        ],
      ),
      // Recreational Amenities (21 items) - with count badge
      _FeatureAccordionItem(
        title: "Recreational Amenities",
        isExpanded: false,
        itemCount: 21,
        children: [
          // Recreational amenities image banner
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: Image.asset(
              ImagePath.recreationalAmenitiesImage,
              width: double.infinity,
              height: 120.h,
              fit: BoxFit.cover,
            ),
          ),
          16.verticalSpace,
          // All 21 items from RecreationalAmenitiesState
          _FeatureRow(iconPath: ImagePath.meetingRoomIcon, title: "Meeting Room", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.gymIcon, title: "Gym", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.gamesRoomIcon, title: "Games Room", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.libraryIcon, title: "Library", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.billiardsRoomIcon, title: "Billiards Room", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.steamRoomIcon, title: "Steam Room", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.basketballIcon, title: "Basketball", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.indoorPoolIcon, title: "Indoor Pool", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.pianoLoungeIcon, title: "Piano Lounge", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.childPlayAreaAmenitiesIcon, title: "Child Play Area", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.golfRangeIcon, title: "Golf Range", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.yogaRoomIcon, title: "Yoga/Pilates Room", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.recRoomIcon, title: "Rec Room", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.partyRoomIcon, title: "Party Room", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.movieRoomIcon, title: "Movie Room", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.whirlpoolIcon, title: "Whirlpool", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.saunaIcon, title: "Sauna", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.outdoorPoolAmenitiesIcon, title: "Outdoor Pool", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.tennisCourtIcon, title: "Tennis", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.bowlingAlleyIcon, title: "Bowling Alley", subtitle: "Included"),
          _FeatureRow(iconPath: ImagePath.buildingMiniBarIcon, title: "Mini Bar", subtitle: "Included"),
        ],
        isLast: true,
      ),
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

class _FeatureAccordionItem extends StatefulWidget {
  final String title;
  final List<Widget> children;
  final bool isExpanded; // Initial state
  final VoidCallback? onToggle;
  final bool isLast;
  final bool isPending; // Shows "Pending" badge
  final int? itemCount; // Shows count badge next to arrow

  const _FeatureAccordionItem({
    required this.title,
    required this.children,
    this.isExpanded = false,
    this.onToggle,
    this.isLast = false,
    this.isPending = false,
    this.itemCount,
  });

  @override
  State<_FeatureAccordionItem> createState() => _FeatureAccordionItemState();
}

class _FeatureAccordionItemState extends State<_FeatureAccordionItem> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.isExpanded;
  }

  @override
  Widget build(BuildContext context) {
    // Build the content - either children or pending message
    Widget contentWidget;
    if (widget.children.isEmpty && widget.isPending) {
      // Show Pending message inside the accordion when no children
      contentWidget = Container(
        padding: EdgeInsets.all(16.w),
        margin: EdgeInsets.only(bottom: 8.h),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3CD), // Light orange/yellow background
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.hourglass_empty,
              color: const Color(0xFFD97706),
              size: 18.w,
            ),
            8.horizontalSpace,
            Text(
              "Pending",
              style: AppTextStyleSU.medium14(const Color(0xFFD97706)),
            ),
          ],
        ),
      );
    } else {
      contentWidget = Column(children: widget.children);
    }

    return AnimatedCrossFade(
      firstChild: _buildHeader(isExpanded: false),
      secondChild: Column(
        children: [
          _buildHeader(isExpanded: true),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: contentWidget,
          ),
          if (!widget.isLast) ...[
             24.verticalSpace,
          ] else ...[
             16.verticalSpace, 
          ]
        ],
      ),
      crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      duration: const Duration(milliseconds: 300),
    );
  }

  Widget _buildHeader({required bool isExpanded}) {
    return GestureDetector(
      onTap: () {
        if (widget.onToggle != null) {
          widget.onToggle!();
        } else {
          setState(() {
            _expanded = !_expanded;
          });
        }
      },
      child: Container(
        color: Colors.transparent, // Hit test
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              widget.title,
              style: AppTextStyleSU.medium16(AppColors.primaryColor).copyWith(fontSize: 16.sp),
            ),
            Row(
              children: [
                // Count badge (when itemCount is provided)
                if (widget.itemCount != null) ...[
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      widget.itemCount.toString().padLeft(2, '0'),
                      style: AppTextStyleSU.medium14(AppColors.primaryColor),
                    ),
                  ),
                  8.horizontalSpace,
                ],
                Icon(
                  isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: AppColors.primaryColor,
                  size: 24.w, 
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final String iconPath;
  final String title;
  final String subtitle;
  final bool isLast;

  const _FeatureRow({
    required this.iconPath,
    required this.title,
    required this.subtitle,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 18.h),
      child: Row(
        children: [
           // Icon Container
           SvgPicture.asset(
              iconPath,
              width: 24.w,
              height: 24.h,
              colorFilter: ColorFilter.mode(AppColors.primaryColor, BlendMode.srcIn),
           ),
           16.horizontalSpace,
           Expanded(
             child: Column(
               crossAxisAlignment: CrossAxisAlignment.start,
               children: [
                 Text(
                   title,
                   style: AppTextStyleSU.medium16(AppColors.primaryColor).copyWith(height: 1.25), 
                 ),
                 2.verticalSpace,
                 Text(
                   subtitle,
                   style: AppTextStyleSU.regular14(const Color(0xFF6A7282)).copyWith(height: 1.29),
                 ),
               ],
             ),
           )
        ],
      ),
    );
  }
}

class _UtilityRow extends StatelessWidget {
  final String iconPath;
  final String title;
  final String subtitle;
  final double percentage;
  final bool isLast;

  const _UtilityRow({
    required this.iconPath,
    required this.title,
    required this.subtitle,
    required this.percentage,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 24.h),
      child: Row(
        children: [
           // Icon Container
           SvgPicture.asset(
              iconPath,
              width: 24.w,
              height: 24.h,
              colorFilter: ColorFilter.mode(AppColors.primaryColor, BlendMode.srcIn),
           ),
           16.horizontalSpace,
           Expanded(
             child: Column(
               crossAxisAlignment: CrossAxisAlignment.start,
               children: [
                 Text(
                   title,
                   style: AppTextStyleSU.medium16(AppColors.primaryColor).copyWith(height: 1.25), 
                 ),
                 2.verticalSpace,
                 Text(
                   subtitle,
                   style: AppTextStyleSU.regular14(const Color(0xFF6A7282)).copyWith(height: 1.29),
                 ),
               ],
             ),
           ),
           CircularPercentIndicator(
              radius: 20.r,
              lineWidth: 3.0,
              percent: percentage,
              center: Text(
                "${(percentage * 100).toInt()}%",
                 style: AppTextStyleSU.semiBold10(AppColors.primaryColor), // Using small font for inside circle
              ),
              progressColor: AppColors.primaryColor,
              backgroundColor: const Color(0xFFF3F4F6),
              circularStrokeCap: CircularStrokeCap.round,
            ),
        ],
      ),
    );
  }
}

/// Living room image banner widget - shows room image at top of accordion
class _LivingRoomImageBanner extends StatelessWidget {
  const _LivingRoomImageBanner();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: Image.asset(
        ImagePath.livingroomImage,
        width: double.infinity,
        height: 120.h,
        fit: BoxFit.cover,
      ),
    );
  }
}

/// Nested accordion for furniture items inside Living Room
class _NestedFurnitureAccordion extends StatefulWidget {
  const _NestedFurnitureAccordion();

  @override
  State<_NestedFurnitureAccordion> createState() => _NestedFurnitureAccordionState();
}

class _NestedFurnitureAccordionState extends State<_NestedFurnitureAccordion> {
  bool _expanded = false;

  // All furniture items matching the Figma design
  static const List<Map<String, String>> _furnitureItems = [
    {'icon': 'seating', 'title': 'Seating', 'subtitle': 'Sofa bed'},
    {'icon': 'seating', 'title': 'Seating', 'subtitle': 'Sofa'},
    {'icon': 'table', 'title': 'Table', 'subtitle': 'Console Table'},
    {'icon': 'table', 'title': 'Table', 'subtitle': 'Side Table'},
    {'icon': 'table', 'title': 'Table', 'subtitle': 'Accent Table'},
    {'icon': 'lighting', 'title': 'Lighting', 'subtitle': 'Chandeliers'},
    {'icon': 'lighting', 'title': 'Lighting', 'subtitle': 'Floor Lamps'},
    {'icon': 'lighting', 'title': 'Lighting', 'subtitle': 'Wall Sconces'},
    {'icon': 'tv', 'title': 'TV', 'subtitle': 'Wall Sconces'},
    {'icon': 'soundSystem', 'title': 'Sound System', 'subtitle': 'Wall Sconces'},
    {'icon': 'airConditioning', 'title': 'Air conditioning', 'subtitle': 'Included'},
    {'icon': 'heating', 'title': 'Heating', 'subtitle': 'Included'},
    {'icon': 'diningTable', 'title': 'Dining Table', 'subtitle': 'Included'},
    {'icon': 'fireExtinguisher', 'title': 'Fire extinguisher', 'subtitle': 'Included'},
    {'icon': 'miniFridge', 'title': 'Mini fridge', 'subtitle': 'Included'},
    {'icon': 'wallHangings', 'title': 'Wall Hangings', 'subtitle': 'Included'},
    {'icon': 'indoorPlants', 'title': 'Indoor Plants', 'subtitle': 'Included'},
    {'icon': 'gameHub', 'title': 'Game Hub', 'subtitle': 'Included'},
  ];

  String _getIconPath(String iconKey) {
    switch (iconKey) {
      case 'seating':
        return ImagePath.seating;
      case 'table':
        return ImagePath.table;
      case 'lighting':
        return ImagePath.lighting;
      case 'tv':
        return ImagePath.tv;
      case 'soundSystem':
        return ImagePath.soundSystem;
      case 'airConditioning':
        return ImagePath.airConditioning;
      case 'heating':
        return ImagePath.heatingIcon;
      case 'diningTable':
        return ImagePath.diningTable;
      case 'fireExtinguisher':
        return ImagePath.fireExtinguisher;
      case 'miniFridge':
        return ImagePath.miniFridge;
      case 'wallHangings':
        return ImagePath.wallHangings;
      case 'indoorPlants':
        return ImagePath.indoorPlants;
      case 'gameHub':
        return ImagePath.gameHub;
      default:
        return ImagePath.unitIncludedFurnitureIcon;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Build header widget (reused for both states)
    Widget buildHeader({required bool isExpanded}) {
      return GestureDetector(
        onTap: () {
          setState(() {
            _expanded = !_expanded;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: isExpanded
              ? null // No background when expanded
              : BoxDecoration(
                  color: const Color(0xFFF9FAFB), // Light gray background when collapsed
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
                ),
          child: Row(
            children: [
              // Icon
              SvgPicture.asset(
                ImagePath.unitIncludedFurnitureIcon,
                width: 24.w,
                height: 24.h,
                colorFilter: ColorFilter.mode(AppColors.primaryColor, BlendMode.srcIn),
              ),
              16.horizontalSpace,
              // Title - bold when expanded, medium when collapsed
              Expanded(
                child: Text(
                  "Included Furniture",
                  style: isExpanded
                      ? AppTextStyleSU.semiBold16(AppColors.primaryColor).copyWith(height: 1.25)
                      : AppTextStyleSU.medium16(AppColors.primaryColor).copyWith(height: 1.25),
                ),
              ),
              // Count badge
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
                ),
                child: Text(
                  "${_furnitureItems.length}",
                  style: AppTextStyleSU.medium14(AppColors.primaryColor),
                ),
              ),
              12.horizontalSpace,
              // Expand/collapse arrow
              Icon(
                isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: AppColors.primaryColor,
                size: 24.w,
              ),
            ],
          ),
        ),
      );
    }

    // Build expanded content with furniture items
    Widget buildExpandedContent() {
      return Column(
        children: [
          buildHeader(isExpanded: true),
          16.verticalSpace,
          ...List.generate(_furnitureItems.length, (index) {
            final item = _furnitureItems[index];
            final isLast = index == _furnitureItems.length - 1;
            return _FeatureRow(
              iconPath: _getIconPath(item['icon']!),
              title: item['title']!,
              subtitle: item['subtitle']!,
              isLast: isLast,
            );
          }),
        ],
      );
    }

    // Use AnimatedCrossFade for smooth transition like parent accordion
    return AnimatedCrossFade(
      firstChild: buildHeader(isExpanded: false),
      secondChild: buildExpandedContent(),
      crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      duration: const Duration(milliseconds: 300),
    );
  }
}

/// Kitchen image banner widget - shows kitchen image at top of accordion
class _KitchenImageBanner extends StatelessWidget {
  const _KitchenImageBanner();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: Image.asset(
        ImagePath.kitchenImage,
        width: double.infinity,
        height: 120.h,
        fit: BoxFit.cover,
      ),
    );
  }
}

/// Nested accordion for Kitchen Included Furniture (18 items from Figma)
class _KitchenFurnitureAccordion extends StatefulWidget {
  const _KitchenFurnitureAccordion();

  @override
  State<_KitchenFurnitureAccordion> createState() => _KitchenFurnitureAccordionState();
}

class _KitchenFurnitureAccordionState extends State<_KitchenFurnitureAccordion> {
  bool _expanded = false;

  // Kitchen furniture items from Figma
  static const List<Map<String, String>> _furnitureItems = [
    {'icon': 'potsAndPans', 'title': 'Pots and Pans', 'subtitle': 'Cast Iron Skillet'},
    {'icon': 'potsAndPans', 'title': 'Pots and Pans', 'subtitle': 'Non-Stick Frying Pan'},
    {'icon': 'cookingUtensil', 'title': 'Cooking Utensil', 'subtitle': 'Silicone Spatula'},
    {'icon': 'cookingUtensil', 'title': 'Cooking Utensil', 'subtitle': 'Measuring Cups'},
    {'icon': 'cookingUtensil', 'title': 'Cooking Utensil', 'subtitle': 'Stainless Steel Whisk'},
    {'icon': 'glassware', 'title': 'Glassware', 'subtitle': 'Wine Glass'},
    {'icon': 'glassware', 'title': 'Glassware', 'subtitle': 'Coffee Mug'},
    {'icon': 'glassware', 'title': 'Glassware', 'subtitle': 'Decanter'},
    {'icon': 'dishesAndCutlery', 'title': 'Dishes and cutlery', 'subtitle': 'Included'},
    {'icon': 'cleaningProducts', 'title': 'Cleaning products', 'subtitle': 'Included'},
    {'icon': 'platesAndCups', 'title': 'Plates & Cups', 'subtitle': 'Included'},
    {'icon': 'containers', 'title': 'Containers', 'subtitle': 'Included'},
    {'icon': 'diningTable', 'title': 'Dining Table', 'subtitle': 'Included'},
    {'icon': 'kettle', 'title': 'Kettle', 'subtitle': 'Included'},
    {'icon': 'trashBin', 'title': 'Trash bin', 'subtitle': 'Included'},
    {'icon': 'fireExtinguisher', 'title': 'Fire extinguisher', 'subtitle': 'Included'},
    {'icon': 'utensilsStorage', 'title': 'Utensils storage', 'subtitle': 'Included'},
    {'icon': 'toaster', 'title': 'Toaster', 'subtitle': 'Included'},
  ];

  String _getIconPath(String iconKey) {
    switch (iconKey) {
      case 'potsAndPans':
        return ImagePath.unitPotsAndPansIcon;
      case 'cookingUtensil':
        return ImagePath.unitCookingUtensilIcon;
      case 'glassware':
        return ImagePath.unitGlasswareIcon;
      case 'dishesAndCutlery':
        return ImagePath.unitDishesAndCutleryIcon;
      case 'cleaningProducts':
        return ImagePath.unitCleaningProductsIcon;
      case 'platesAndCups':
        return ImagePath.unitGlasswareIcon; // Using glassware as proxy
      case 'containers':
        return ImagePath.unitExtraAppliancesIcon;
      case 'diningTable':
        return ImagePath.diningTable;
      case 'kettle':
        return ImagePath.unitKitchenAppliancesIcon;
      case 'trashBin':
        return ImagePath.unitExtraAppliancesIcon;
      case 'fireExtinguisher':
        return ImagePath.fireExtinguisher;
      case 'utensilsStorage':
        return ImagePath.unitCookingUtensilIcon;
      case 'toaster':
        return ImagePath.unitKitchenAppliancesIcon;
      default:
        return ImagePath.unitIncludedFurnitureIcon;
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget buildHeader({required bool isExpanded}) {
      return GestureDetector(
        onTap: () {
          setState(() {
            _expanded = !_expanded;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: isExpanded
              ? null
              : BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
                ),
          child: Row(
            children: [
              SvgPicture.asset(
                ImagePath.unitIncludedFurnitureIcon,
                width: 24.w,
                height: 24.h,
                colorFilter: ColorFilter.mode(AppColors.primaryColor, BlendMode.srcIn),
              ),
              16.horizontalSpace,
              Expanded(
                child: Text(
                  "Included Furniture",
                  style: isExpanded
                      ? AppTextStyleSU.semiBold16(AppColors.primaryColor).copyWith(height: 1.25)
                      : AppTextStyleSU.medium16(AppColors.primaryColor).copyWith(height: 1.25),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
                ),
                child: Text(
                  "${_furnitureItems.length}",
                  style: AppTextStyleSU.medium14(AppColors.primaryColor),
                ),
              ),
              12.horizontalSpace,
              Icon(
                isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: AppColors.primaryColor,
                size: 24.w,
              ),
            ],
          ),
        ),
      );
    }

    Widget buildExpandedContent() {
      return Column(
        children: [
          buildHeader(isExpanded: true),
          16.verticalSpace,
          ...List.generate(_furnitureItems.length, (index) {
            final item = _furnitureItems[index];
            final isLast = index == _furnitureItems.length - 1;
            return _FeatureRow(
              iconPath: _getIconPath(item['icon']!),
              title: item['title']!,
              subtitle: item['subtitle']!,
              isLast: isLast,
            );
          }),
        ],
      );
    }

    return AnimatedCrossFade(
      firstChild: buildHeader(isExpanded: false),
      secondChild: buildExpandedContent(),
      crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      duration: const Duration(milliseconds: 300),
    );
  }
}

/// Nested accordion for Kitchen Appliances (10 items from Figma)
class _KitchenAppliancesAccordion extends StatefulWidget {
  const _KitchenAppliancesAccordion();

  @override
  State<_KitchenAppliancesAccordion> createState() => _KitchenAppliancesAccordionState();
}

class _KitchenAppliancesAccordionState extends State<_KitchenAppliancesAccordion> {
  bool _expanded = false;

  // Kitchen appliances items from Figma
  static const List<Map<String, String>> _applianceItems = [
    {'icon': 'refrigerator', 'title': 'Refrigerator', 'subtitle': 'Included'},
    {'icon': 'rangeStove', 'title': 'Range/Stove', 'subtitle': 'Included'},
    {'icon': 'wallOven', 'title': 'Wall Oven', 'subtitle': 'Included'},
    {'icon': 'cooktop', 'title': 'Cooktop', 'subtitle': 'Included'},
    {'icon': 'dishwasher', 'title': 'Dishwasher', 'subtitle': 'Included'},
    {'icon': 'microwave', 'title': 'Microwave', 'subtitle': 'Included'},
    {'icon': 'wineFridge', 'title': 'Wine Fridge', 'subtitle': 'Included'},
    {'icon': 'ventilationHood', 'title': 'Ventilation Hood', 'subtitle': 'Included'},
    {'icon': 'coffeeMaker', 'title': 'Coffee Maker', 'subtitle': 'Included'},
    {'icon': 'blender', 'title': 'Blender', 'subtitle': 'Included'},
  ];

  String _getIconPath(String iconKey) {
    switch (iconKey) {
      case 'refrigerator':
        return ImagePath.refrigeratorIcon;
      case 'rangeStove':
        return ImagePath.rangeStoveIcon;
      case 'wallOven':
        return ImagePath.unitWallOvenIcon;
      case 'cooktop':
        return ImagePath.cooktopIcon;
      case 'dishwasher':
        return ImagePath.dishwasherIcon;
      case 'microwave':
        return ImagePath.microwaveIcon;
      case 'wineFridge':
        return ImagePath.unitWineFridgeIcon;
      case 'ventilationHood':
        return ImagePath.ventilationHoodIcon;
      case 'coffeeMaker':
        return ImagePath.unitCoffeeMakerIcon;
      case 'blender':
        return ImagePath.unitBlenderIcon;
      default:
        return ImagePath.unitKitchenAppliancesIcon;
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget buildHeader({required bool isExpanded}) {
      return GestureDetector(
        onTap: () {
          setState(() {
            _expanded = !_expanded;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: isExpanded
              ? null
              : BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
                ),
          child: Row(
            children: [
              SvgPicture.asset(
                ImagePath.kitchenAppliances,
                width: 24.w,
                height: 24.h,
                colorFilter: ColorFilter.mode(AppColors.primaryColor, BlendMode.srcIn),
              ),
              16.horizontalSpace,
              Expanded(
                child: Text(
                  "Kitchen appliances",
                  style: isExpanded
                      ? AppTextStyleSU.semiBold16(AppColors.primaryColor).copyWith(height: 1.25)
                      : AppTextStyleSU.medium16(AppColors.primaryColor).copyWith(height: 1.25),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
                ),
                child: Text(
                  "${_applianceItems.length}",
                  style: AppTextStyleSU.medium14(AppColors.primaryColor),
                ),
              ),
              12.horizontalSpace,
              Icon(
                isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: AppColors.primaryColor,
                size: 24.w,
              ),
            ],
          ),
        ),
      );
    }

    Widget buildExpandedContent() {
      return Column(
        children: [
          buildHeader(isExpanded: true),
          16.verticalSpace,
          ...List.generate(_applianceItems.length, (index) {
            final item = _applianceItems[index];
            final isLast = index == _applianceItems.length - 1;
            return _FeatureRow(
              iconPath: _getIconPath(item['icon']!),
              title: item['title']!,
              subtitle: item['subtitle']!,
              isLast: isLast,
            );
          }),
        ],
      );
    }

    return AnimatedCrossFade(
      firstChild: buildHeader(isExpanded: false),
      secondChild: buildExpandedContent(),
      crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      duration: const Duration(milliseconds: 300),
    );
  }
}

/// Bedroom item accordion - represents a single bedroom with its features
class _BedroomItemAccordion extends StatefulWidget {
  final int bedroomNumber;

  const _BedroomItemAccordion({required this.bedroomNumber});

  @override
  State<_BedroomItemAccordion> createState() => _BedroomItemAccordionState();
}

class _BedroomItemAccordionState extends State<_BedroomItemAccordion> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    Widget buildHeader({required bool isExpanded}) {
      return GestureDetector(
        onTap: () {
          setState(() {
            _expanded = !_expanded;
          });
        },
        child: Container(
          // No padding here - spacing controlled by parent 18.verticalSpace
          child: Row(
            children: [
              Expanded(
                child: Text(
                  "Bedroom - ${widget.bedroomNumber}",
                  style: isExpanded
                      ? AppTextStyleSU.semiBold16(AppColors.primaryColor).copyWith(height: 1.25)
                      : AppTextStyleSU.medium16(AppColors.primaryColor).copyWith(height: 1.25),
                ),
              ),
              Icon(
                isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: AppColors.primaryColor,
                size: 24.w,
              ),
            ],
          ),
        ),
      );
    }

    Widget buildExpandedContent() {
      return Column(
        children: [
          buildHeader(isExpanded: true),
          16.verticalSpace,
          // Bedroom image banner
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: Image.asset(
              ImagePath.bedroomImage2,
              width: double.infinity,
              height: 120.h,
              fit: BoxFit.cover,
            ),
          ),
          16.verticalSpace,
          // Feature rows
          _FeatureRow(iconPath: ImagePath.flooring, title: "Flooring", subtitle: "Hardwood"),
          _FeatureRow(iconPath: ImagePath.closetsIcon, title: "Closets", subtitle: "Walk-In Closet"),
          _FeatureRow(iconPath: ImagePath.fireplace, title: "Fireplace", subtitle: "Wood-Burning Fireplace"),
          _FeatureRow(iconPath: ImagePath.unitWindowIcon, title: "Window", subtitle: "Yes"),
          _FeatureRow(iconPath: ImagePath.windowCoverinIcon, title: "Window Cover", subtitle: "Roller Blinds"),
          // Included furniture nested accordion
          _BedroomFurnitureAccordion(),
          18.verticalSpace,
          // En-Suite Bathroom nested accordion
          _EnSuiteBathroomAccordion(),
        ],
      );
    }

    return AnimatedCrossFade(
      firstChild: buildHeader(isExpanded: false),
      secondChild: buildExpandedContent(),
      crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      duration: const Duration(milliseconds: 300),
    );
  }
}

/// Nested accordion for Bedroom Included Furniture (18 items from Figma)
class _BedroomFurnitureAccordion extends StatefulWidget {
  const _BedroomFurnitureAccordion();

  @override
  State<_BedroomFurnitureAccordion> createState() => _BedroomFurnitureAccordionState();
}

class _BedroomFurnitureAccordionState extends State<_BedroomFurnitureAccordion> {
  bool _expanded = false;

  // Bedroom furniture items
  static const List<Map<String, String>> _furnitureItems = [
    {'icon': 'bed', 'title': 'Bed', 'subtitle': 'King Size'},
    {'icon': 'nightstand', 'title': 'Nightstand', 'subtitle': '2 units'},
    {'icon': 'dresser', 'title': 'Dresser', 'subtitle': 'Included'},
    {'icon': 'wardrobe', 'title': 'Wardrobe', 'subtitle': 'Included'},
    {'icon': 'desk', 'title': 'Desk', 'subtitle': 'Included'},
    {'icon': 'chair', 'title': 'Chair', 'subtitle': 'Included'},
    {'icon': 'lamp', 'title': 'Lamp', 'subtitle': '2 units'},
    {'icon': 'mirror', 'title': 'Mirror', 'subtitle': 'Included'},
    {'icon': 'curtains', 'title': 'Curtains', 'subtitle': 'Included'},
    {'icon': 'rug', 'title': 'Rug', 'subtitle': 'Included'},
    {'icon': 'pillows', 'title': 'Pillows', 'subtitle': '4 units'},
    {'icon': 'blanket', 'title': 'Blanket', 'subtitle': 'Included'},
    {'icon': 'sheets', 'title': 'Sheets', 'subtitle': 'Included'},
    {'icon': 'mattress', 'title': 'Mattress', 'subtitle': 'Memory Foam'},
    {'icon': 'artwork', 'title': 'Artwork', 'subtitle': 'Included'},
    {'icon': 'clock', 'title': 'Clock', 'subtitle': 'Included'},
    {'icon': 'plants', 'title': 'Plants', 'subtitle': 'Included'},
    {'icon': 'storage', 'title': 'Storage', 'subtitle': 'Included'},
  ];

  String _getIconPath(String iconKey) {
    switch (iconKey) {
      case 'bed':
        return ImagePath.unitBedIcon;
      case 'nightstand':
        return ImagePath.unitTableIcon; // Using table as proxy
      case 'dresser':
        return ImagePath.unitLockerIcon; // Using locker as proxy
      case 'wardrobe':
        return ImagePath.unitLockerIcon; // Using locker as proxy
      case 'desk':
        return ImagePath.unitTableIcon; // Using table as proxy
      case 'chair':
        return ImagePath.unitSeatingIcon; // Using seating as proxy
      case 'lamp':
        return ImagePath.unitLightingIcon; // Using lighting as proxy
      case 'mirror':
        return ImagePath.unitMirrorIcon;
      case 'curtains':
        return ImagePath.windowCoverinIcon;
      case 'rug':
        return ImagePath.flooring;
      case 'pillows':
        return ImagePath.unitBedIcon;
      case 'blanket':
        return ImagePath.unitBedIcon;
      case 'sheets':
        return ImagePath.unitBedIcon;
      case 'mattress':
        return ImagePath.unitMattressIcon;
      case 'artwork':
        return ImagePath.unitWallHangingsIcon; // Using wall hangings as proxy
      case 'clock':
        return ImagePath.unitExtraAppliancesIcon; // Using extra appliances
      case 'plants':
        return ImagePath.unitIndoorPlansIcon; // Using indoor plants
      case 'storage':
        return ImagePath.unitShelfStorageIcon; // Using shelf storage
      default:
        return ImagePath.unitIncludedFurnitureIcon;
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget buildHeader({required bool isExpanded}) {
      return GestureDetector(
        onTap: () {
          setState(() {
            _expanded = !_expanded;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: isExpanded
              ? null
              : BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
                ),
          child: Row(
            children: [
              SvgPicture.asset(
                ImagePath.unitIncludedFurnitureIcon,
                width: 24.w,
                height: 24.h,
                colorFilter: ColorFilter.mode(AppColors.primaryColor, BlendMode.srcIn),
              ),
              16.horizontalSpace,
              Expanded(
                child: Text(
                  "Included Furniture",
                  style: isExpanded
                      ? AppTextStyleSU.semiBold16(AppColors.primaryColor).copyWith(height: 1.25)
                      : AppTextStyleSU.medium16(AppColors.primaryColor).copyWith(height: 1.25),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
                ),
                child: Text(
                  "${_furnitureItems.length}",
                  style: AppTextStyleSU.medium14(AppColors.primaryColor),
                ),
              ),
              12.horizontalSpace,
              Icon(
                isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: AppColors.primaryColor,
                size: 24.w,
              ),
            ],
          ),
        ),
      );
    }

    Widget buildExpandedContent() {
      return Column(
        children: [
          buildHeader(isExpanded: true),
          16.verticalSpace,
          ...List.generate(_furnitureItems.length, (index) {
            final item = _furnitureItems[index];
            final isLast = index == _furnitureItems.length - 1;
            return _FeatureRow(
              iconPath: _getIconPath(item['icon']!),
              title: item['title']!,
              subtitle: item['subtitle']!,
              isLast: isLast,
            );
          }),
        ],
      );
    }

    return AnimatedCrossFade(
      firstChild: buildHeader(isExpanded: false),
      secondChild: buildExpandedContent(),
      crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      duration: const Duration(milliseconds: 300),
    );
  }
}

/// En-Suite Bathroom nested accordion within bedroom
class _EnSuiteBathroomAccordion extends StatefulWidget {
  const _EnSuiteBathroomAccordion();

  @override
  State<_EnSuiteBathroomAccordion> createState() => _EnSuiteBathroomAccordionState();
}

class _EnSuiteBathroomAccordionState extends State<_EnSuiteBathroomAccordion> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    Widget buildHeader({required bool isExpanded}) {
      return GestureDetector(
        onTap: () {
          setState(() {
            _expanded = !_expanded;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: isExpanded
              ? null
              : BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
                ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  "En-Suite Bathroom",
                  style: isExpanded
                      ? AppTextStyleSU.semiBold16(AppColors.primaryColor).copyWith(height: 1.25)
                      : AppTextStyleSU.medium16(AppColors.primaryColor).copyWith(height: 1.25),
                ),
              ),
              Icon(
                isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: AppColors.primaryColor,
                size: 24.w,
              ),
            ],
          ),
        ),
      );
    }

    Widget buildExpandedContent() {
      return Column(
        children: [
          buildHeader(isExpanded: true),
          16.verticalSpace,
          // Bathroom image banner
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: Image.asset(
              ImagePath.bathroomImage,
              width: double.infinity,
              height: 120.h,
              fit: BoxFit.cover,
            ),
          ),
          16.verticalSpace,
          // Bathroom feature rows
          _FeatureRow(iconPath: ImagePath.unitShowerIcon, title: "Shower/Bath Type", subtitle: "Walk-In Shower"),
          _FeatureRow(iconPath: ImagePath.counterTop, title: "Countertops", subtitle: "Granite"),
          _FeatureRow(iconPath: ImagePath.lastRenovated, title: "Last Renovated", subtitle: "2025"),
          _FeatureRow(iconPath: ImagePath.unitWindowIcon, title: "Window", subtitle: "Yes"),
          _FeatureRow(iconPath: ImagePath.windowCoverinIcon, title: "Window Cover", subtitle: "Roller Blinds"),
          // En-suite bathroom furniture nested accordion
          _EnSuiteFurnitureAccordion(),
        ],
      );
    }

    return AnimatedCrossFade(
      firstChild: buildHeader(isExpanded: false),
      secondChild: buildExpandedContent(),
      crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      duration: const Duration(milliseconds: 300),
    );
  }
}

/// Nested accordion for En-Suite Bathroom Included Furniture (10 items from Figma)
class _EnSuiteFurnitureAccordion extends StatefulWidget {
  const _EnSuiteFurnitureAccordion();

  @override
  State<_EnSuiteFurnitureAccordion> createState() => _EnSuiteFurnitureAccordionState();
}

class _EnSuiteFurnitureAccordionState extends State<_EnSuiteFurnitureAccordion> {
  bool _expanded = false;

  // Bathroom furniture items (10 items as per Figma)
  static const List<Map<String, String>> _furnitureItems = [
    {'icon': 'towels', 'title': 'Towels', 'subtitle': 'Included'},
    {'icon': 'bathrobe', 'title': 'Bathrobe', 'subtitle': 'Included'},
    {'icon': 'toiletries', 'title': 'Toiletries', 'subtitle': 'Included'},
    {'icon': 'hairdryer', 'title': 'Hair Dryer', 'subtitle': 'Included'},
    {'icon': 'mirror', 'title': 'Mirror', 'subtitle': 'Included'},
    {'icon': 'bathmat', 'title': 'Bath Mat', 'subtitle': 'Included'},
    {'icon': 'showerCurtain', 'title': 'Shower Curtain', 'subtitle': 'Included'},
    {'icon': 'toiletPaper', 'title': 'Toilet Paper Holder', 'subtitle': 'Included'},
    {'icon': 'trashBin', 'title': 'Trash Bin', 'subtitle': 'Included'},
    {'icon': 'storage', 'title': 'Storage Cabinet', 'subtitle': 'Included'},
  ];

  String _getIconPath(String iconKey) {
    switch (iconKey) {
      case 'towels':
        return ImagePath.unitTowelsIcon;
      case 'bathrobe':
        return ImagePath.unitTowelRackIcon; // Using towel rack as proxy
      case 'toiletries':
        return ImagePath.unitEssentialsIcon; // Using essentials as proxy
      case 'hairdryer':
        return ImagePath.unitExtraAppliancesIcon; // Using extra appliances
      case 'mirror':
        return ImagePath.unitMirrorIcon;
      case 'bathmat':
        return ImagePath.flooring;
      case 'showerCurtain':
        return ImagePath.unitBathCurtainIcon;
      case 'toiletPaper':
        return ImagePath.unitToiletPaperIcon;
      case 'trashBin':
        return ImagePath.unitExtraAppliancesIcon;
      case 'storage':
        return ImagePath.unitShelfStorageIcon;
      default:
        return ImagePath.unitIncludedFurnitureIcon;
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget buildHeader({required bool isExpanded}) {
      return GestureDetector(
        onTap: () {
          setState(() {
            _expanded = !_expanded;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: isExpanded
              ? null
              : BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
                ),
          child: Row(
            children: [
              SvgPicture.asset(
                ImagePath.unitIncludedFurnitureIcon,
                width: 24.w,
                height: 24.h,
                colorFilter: ColorFilter.mode(AppColors.primaryColor, BlendMode.srcIn),
              ),
              16.horizontalSpace,
              Expanded(
                child: Text(
                  "Included Furniture",
                  style: isExpanded
                      ? AppTextStyleSU.semiBold16(AppColors.primaryColor).copyWith(height: 1.25)
                      : AppTextStyleSU.medium16(AppColors.primaryColor).copyWith(height: 1.25),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
                ),
                child: Text(
                  "${_furnitureItems.length}",
                  style: AppTextStyleSU.medium14(AppColors.primaryColor),
                ),
              ),
              12.horizontalSpace,
              Icon(
                isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: AppColors.primaryColor,
                size: 24.w,
              ),
            ],
          ),
        ),
      );
    }

    Widget buildExpandedContent() {
      return Column(
        children: [
          buildHeader(isExpanded: true),
          16.verticalSpace,
          ...List.generate(_furnitureItems.length, (index) {
            final item = _furnitureItems[index];
            final isLast = index == _furnitureItems.length - 1;
            return _FeatureRow(
              iconPath: _getIconPath(item['icon']!),
              title: item['title']!,
              subtitle: item['subtitle']!,
              isLast: isLast,
            );
          }),
        ],
      );
    }

    return AnimatedCrossFade(
      firstChild: buildHeader(isExpanded: false),
      secondChild: buildExpandedContent(),
      crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      duration: const Duration(milliseconds: 300),
    );
  }
}

/// Nested accordion for Den Included Furniture (18 items like bedroom)
class _DenFurnitureAccordion extends StatefulWidget {
  const _DenFurnitureAccordion();

  @override
  State<_DenFurnitureAccordion> createState() => _DenFurnitureAccordionState();
}

class _DenFurnitureAccordionState extends State<_DenFurnitureAccordion> {
  bool _expanded = false;

  // Den furniture items (same as bedroom)
  static const List<Map<String, String>> _furnitureItems = [
    {'icon': 'bed', 'title': 'Sofa Bed', 'subtitle': 'Queen Size'},
    {'icon': 'table', 'title': 'Coffee Table', 'subtitle': 'Included'},
    {'icon': 'seating', 'title': 'Armchair', 'subtitle': '2 units'},
    {'icon': 'tv', 'title': 'TV Stand', 'subtitle': 'Included'},
    {'icon': 'lighting', 'title': 'Floor Lamp', 'subtitle': 'Included'},
    {'icon': 'mirror', 'title': 'Mirror', 'subtitle': 'Included'},
    {'icon': 'curtains', 'title': 'Curtains', 'subtitle': 'Included'},
    {'icon': 'rug', 'title': 'Rug', 'subtitle': 'Included'},
    {'icon': 'storage', 'title': 'Bookshelf', 'subtitle': 'Included'},
    {'icon': 'desk', 'title': 'Desk', 'subtitle': 'Included'},
    {'icon': 'chair', 'title': 'Desk Chair', 'subtitle': 'Included'},
    {'icon': 'artwork', 'title': 'Artwork', 'subtitle': 'Included'},
    {'icon': 'plants', 'title': 'Plants', 'subtitle': 'Included'},
    {'icon': 'blanket', 'title': 'Throw Blanket', 'subtitle': 'Included'},
    {'icon': 'pillows', 'title': 'Cushions', 'subtitle': '4 units'},
    {'icon': 'clock', 'title': 'Wall Clock', 'subtitle': 'Included'},
    {'icon': 'heating', 'title': 'Space Heater', 'subtitle': 'Included'},
    {'icon': 'storage', 'title': 'Storage Cabinet', 'subtitle': 'Included'},
  ];

  String _getIconPath(String iconKey) {
    switch (iconKey) {
      case 'bed':
        return ImagePath.unitBedIcon;
      case 'table':
        return ImagePath.unitTableIcon;
      case 'seating':
        return ImagePath.unitSeatingIcon;
      case 'tv':
        return ImagePath.unitTVIcon;
      case 'lighting':
        return ImagePath.unitLightingIcon;
      case 'mirror':
        return ImagePath.unitMirrorIcon;
      case 'curtains':
        return ImagePath.windowCoverinIcon;
      case 'rug':
        return ImagePath.flooring;
      case 'storage':
        return ImagePath.unitShelfStorageIcon;
      case 'desk':
        return ImagePath.unitTableIcon;
      case 'chair':
        return ImagePath.unitSeatingIcon;
      case 'artwork':
        return ImagePath.unitWallHangingsIcon;
      case 'plants':
        return ImagePath.unitIndoorPlansIcon;
      case 'blanket':
        return ImagePath.unitBedIcon;
      case 'pillows':
        return ImagePath.unitBedIcon;
      case 'clock':
        return ImagePath.unitExtraAppliancesIcon;
      case 'heating':
        return ImagePath.unitHeatingIcon;
      default:
        return ImagePath.unitIncludedFurnitureIcon;
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget buildHeader({required bool isExpanded}) {
      return GestureDetector(
        onTap: () {
          setState(() {
            _expanded = !_expanded;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: isExpanded
              ? null
              : BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
                ),
          child: Row(
            children: [
              SvgPicture.asset(
                ImagePath.unitIncludedFurnitureIcon,
                width: 24.w,
                height: 24.h,
                colorFilter: ColorFilter.mode(AppColors.primaryColor, BlendMode.srcIn),
              ),
              16.horizontalSpace,
              Expanded(
                child: Text(
                  "Included Furniture",
                  style: isExpanded
                      ? AppTextStyleSU.semiBold16(AppColors.primaryColor).copyWith(height: 1.25)
                      : AppTextStyleSU.medium16(AppColors.primaryColor).copyWith(height: 1.25),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
                ),
                child: Text(
                  "${_furnitureItems.length}",
                  style: AppTextStyleSU.medium14(AppColors.primaryColor),
                ),
              ),
              12.horizontalSpace,
              Icon(
                isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: AppColors.primaryColor,
                size: 24.w,
              ),
            ],
          ),
        ),
      );
    }

    Widget buildExpandedContent() {
      return Column(
        children: [
          buildHeader(isExpanded: true),
          16.verticalSpace,
          ...List.generate(_furnitureItems.length, (index) {
            final item = _furnitureItems[index];
            final isLast = index == _furnitureItems.length - 1;
            return _FeatureRow(
              iconPath: _getIconPath(item['icon']!),
              title: item['title']!,
              subtitle: item['subtitle']!,
              isLast: isLast,
            );
          }),
        ],
      );
    }

    return AnimatedCrossFade(
      firstChild: buildHeader(isExpanded: false),
      secondChild: buildExpandedContent(),
      crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      duration: const Duration(milliseconds: 300),
    );
  }
}

/// Bathroom item accordion - represents a single bathroom with its features
class _BathroomItemAccordion extends StatefulWidget {
  final int bathroomNumber;

  const _BathroomItemAccordion({required this.bathroomNumber});

  @override
  State<_BathroomItemAccordion> createState() => _BathroomItemAccordionState();
}

class _BathroomItemAccordionState extends State<_BathroomItemAccordion> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    Widget buildHeader({required bool isExpanded}) {
      return GestureDetector(
        onTap: () {
          setState(() {
            _expanded = !_expanded;
          });
        },
        child: Container(
          // No padding here - spacing controlled by parent 18.verticalSpace
          child: Row(
            children: [
              Expanded(
                child: Text(
                  "Bathroom - ${widget.bathroomNumber}",
                  style: isExpanded
                      ? AppTextStyleSU.semiBold16(AppColors.primaryColor).copyWith(height: 1.25)
                      : AppTextStyleSU.medium16(AppColors.primaryColor).copyWith(height: 1.25),
                ),
              ),
              Icon(
                isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: AppColors.primaryColor,
                size: 24.w,
              ),
            ],
          ),
        ),
      );
    }

    Widget buildExpandedContent() {
      return Column(
        children: [
          buildHeader(isExpanded: true),
          16.verticalSpace,
          // Bathroom image banner
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: Image.asset(
              ImagePath.bathroomImage,
              width: double.infinity,
              height: 120.h,
              fit: BoxFit.cover,
            ),
          ),
          16.verticalSpace,
          // Bathroom feature rows
          _FeatureRow(iconPath: ImagePath.unitShowerIcon, title: "Shower/Bath Type", subtitle: "Walk-In Shower"),
          _FeatureRow(iconPath: ImagePath.counterTop, title: "Countertops", subtitle: "Granite"),
          _FeatureRow(iconPath: ImagePath.lastRenovated, title: "Last Renovated", subtitle: "2025"),
          _FeatureRow(iconPath: ImagePath.unitWindowIcon, title: "Window", subtitle: "Yes"),
          _FeatureRow(iconPath: ImagePath.windowCoverinIcon, title: "Window Cover", subtitle: "Roller Blinds"),
          // Bathroom furniture nested accordion
          _BathroomFurnitureAccordion(),
        ],
      );
    }

    return AnimatedCrossFade(
      firstChild: buildHeader(isExpanded: false),
      secondChild: buildExpandedContent(),
      crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      duration: const Duration(milliseconds: 300),
    );
  }
}

/// Nested accordion for Bathroom Included Furniture (10 items)
class _BathroomFurnitureAccordion extends StatefulWidget {
  const _BathroomFurnitureAccordion();

  @override
  State<_BathroomFurnitureAccordion> createState() => _BathroomFurnitureAccordionState();
}

class _BathroomFurnitureAccordionState extends State<_BathroomFurnitureAccordion> {
  bool _expanded = false;

  // Bathroom furniture items (10 items)
  static const List<Map<String, String>> _furnitureItems = [
    {'icon': 'towels', 'title': 'Towels', 'subtitle': 'Included'},
    {'icon': 'towelRack', 'title': 'Towel Rack', 'subtitle': 'Included'},
    {'icon': 'essentials', 'title': 'Toiletries', 'subtitle': 'Included'},
    {'icon': 'mirror', 'title': 'Mirror', 'subtitle': 'Included'},
    {'icon': 'bathmat', 'title': 'Bath Mat', 'subtitle': 'Included'},
    {'icon': 'bathCurtain', 'title': 'Shower Curtain', 'subtitle': 'Included'},
    {'icon': 'toiletPaper', 'title': 'Toilet Paper Holder', 'subtitle': 'Included'},
    {'icon': 'trashBin', 'title': 'Trash Bin', 'subtitle': 'Included'},
    {'icon': 'storage', 'title': 'Storage Cabinet', 'subtitle': 'Included'},
    {'icon': 'soapDispenser', 'title': 'Soap Dispenser', 'subtitle': 'Included'},
  ];

  String _getIconPath(String iconKey) {
    switch (iconKey) {
      case 'towels':
        return ImagePath.unitTowelsIcon;
      case 'towelRack':
        return ImagePath.unitTowelRackIcon;
      case 'essentials':
        return ImagePath.unitEssentialsIcon;
      case 'mirror':
        return ImagePath.unitMirrorIcon;
      case 'bathmat':
        return ImagePath.flooring;
      case 'bathCurtain':
        return ImagePath.unitBathCurtainIcon;
      case 'toiletPaper':
        return ImagePath.unitToiletPaperIcon;
      case 'trashBin':
        return ImagePath.unitExtraAppliancesIcon;
      case 'storage':
        return ImagePath.unitShelfStorageIcon;
      case 'soapDispenser':
        return ImagePath.unitSoapDispenserIcon;
      default:
        return ImagePath.unitIncludedFurnitureIcon;
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget buildHeader({required bool isExpanded}) {
      return GestureDetector(
        onTap: () {
          setState(() {
            _expanded = !_expanded;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: isExpanded
              ? null
              : BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
                ),
          child: Row(
            children: [
              SvgPicture.asset(
                ImagePath.unitIncludedFurnitureIcon,
                width: 24.w,
                height: 24.h,
                colorFilter: ColorFilter.mode(AppColors.primaryColor, BlendMode.srcIn),
              ),
              16.horizontalSpace,
              Expanded(
                child: Text(
                  "Included Furniture",
                  style: isExpanded
                      ? AppTextStyleSU.semiBold16(AppColors.primaryColor).copyWith(height: 1.25)
                      : AppTextStyleSU.medium16(AppColors.primaryColor).copyWith(height: 1.25),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
                ),
                child: Text(
                  "${_furnitureItems.length}",
                  style: AppTextStyleSU.medium14(AppColors.primaryColor),
                ),
              ),
              12.horizontalSpace,
              Icon(
                isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: AppColors.primaryColor,
                size: 24.w,
              ),
            ],
          ),
        ),
      );
    }

    Widget buildExpandedContent() {
      return Column(
        children: [
          buildHeader(isExpanded: true),
          16.verticalSpace,
          ...List.generate(_furnitureItems.length, (index) {
            final item = _furnitureItems[index];
            final isLast = index == _furnitureItems.length - 1;
            return _FeatureRow(
              iconPath: _getIconPath(item['icon']!),
              title: item['title']!,
              subtitle: item['subtitle']!,
              isLast: isLast,
            );
          }),
        ],
      );
    }

    return AnimatedCrossFade(
      firstChild: buildHeader(isExpanded: false),
      secondChild: buildExpandedContent(),
      crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      duration: const Duration(milliseconds: 300),
    );
  }
}

/// Nested accordion for Extra Appliances (6 items from Figma)
class _ExtraAppliancesAccordion extends StatefulWidget {
  const _ExtraAppliancesAccordion();

  @override
  State<_ExtraAppliancesAccordion> createState() => _ExtraAppliancesAccordionState();
}

class _ExtraAppliancesAccordionState extends State<_ExtraAppliancesAccordion> {
  bool _expanded = false;

  // Extra appliance items from Figma (6 items)
  static const List<Map<String, String>> _applianceItems = [
    {'icon': 'furnace', 'title': 'Furnace/Boiler', 'subtitle': 'Included'},
    {'icon': 'waterHeater', 'title': 'Water Heater Tank', 'subtitle': 'Included'},
    {'icon': 'washer', 'title': 'Washer', 'subtitle': 'Included'},
    {'icon': 'dryer', 'title': 'Dryer', 'subtitle': 'Included'},
    {'icon': 'airConditioner', 'title': 'Air Conditioning', 'subtitle': 'Included'},
    {'icon': 'vacuum', 'title': 'Vacuum cleaner', 'subtitle': 'Included'},
  ];

  String _getIconPath(String iconKey) {
    switch (iconKey) {
      case 'furnace':
        return ImagePath.unitHeatingIcon;
      case 'waterHeater':
        return ImagePath.waterHeaterIcon;
      case 'washer':
        return ImagePath.washerIcon;
      case 'dryer':
        return ImagePath.unitDryerIcon;
      case 'airConditioner':
        return ImagePath.unitAirConditioningIcon;
      case 'vacuum':
        return ImagePath.unitVacuumCleanerIcon;
      default:
        return ImagePath.unitExtraAppliancesIcon;
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget buildHeader({required bool isExpanded}) {
      return GestureDetector(
        onTap: () {
          setState(() {
            _expanded = !_expanded;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: isExpanded
              ? null
              : BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
                ),
          child: Row(
            children: [
              SvgPicture.asset(
                ImagePath.unitExtraAppliancesIcon,
                width: 24.w,
                height: 24.h,
                colorFilter: ColorFilter.mode(AppColors.primaryColor, BlendMode.srcIn),
              ),
              16.horizontalSpace,
              Expanded(
                child: Text(
                  "Extra appliances",
                  style: isExpanded
                      ? AppTextStyleSU.semiBold16(AppColors.primaryColor).copyWith(height: 1.25)
                      : AppTextStyleSU.medium16(AppColors.primaryColor).copyWith(height: 1.25),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
                ),
                child: Text(
                  "${_applianceItems.length}",
                  style: AppTextStyleSU.medium14(AppColors.primaryColor),
                ),
              ),
              12.horizontalSpace,
              Icon(
                isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: AppColors.primaryColor,
                size: 24.w,
              ),
            ],
          ),
        ),
      );
    }

    Widget buildExpandedContent() {
      return Column(
        children: [
          buildHeader(isExpanded: true),
          16.verticalSpace,
          ...List.generate(_applianceItems.length, (index) {
            final item = _applianceItems[index];
            final isLast = index == _applianceItems.length - 1;
            return _FeatureRow(
              iconPath: _getIconPath(item['icon']!),
              title: item['title']!,
              subtitle: item['subtitle']!,
              isLast: isLast,
            );
          }),
        ],
      );
    }

    return AnimatedCrossFade(
      firstChild: buildHeader(isExpanded: false),
      secondChild: buildExpandedContent(),
      crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      duration: const Duration(milliseconds: 300),
    );
  }
}
