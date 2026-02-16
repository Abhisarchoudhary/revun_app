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
        isPending: true,
        children: [], // Empty to show Pending
      ),
      _FeatureAccordionItem(
        title: "Kitchen",
        isPending: true,
        children: [], // Empty to show Pending
      ),
       _FeatureAccordionItem(title: "Bedrooms", isPending: true, children: []),
       _FeatureAccordionItem(title: "Bathroom", isPending: true, children: [], isLast: true),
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
      _FeatureAccordionItem(title: "Parking & Transportation", isPending: true, children: []),
      _FeatureAccordionItem(title: "Outdoor Amenities", isPending: true, children: []),
      _FeatureAccordionItem(title: "Recreational Amenities", isPending: true, children: [], isLast: true),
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

  const _FeatureAccordionItem({
    required this.title,
    required this.children,
    this.isExpanded = false,
    this.onToggle,
    this.isLast = false,
    this.isPending = false,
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
