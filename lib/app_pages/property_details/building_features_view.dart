// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:rypm_app/app_pages/property_details/cubit/property_detail_state.dart';
//
// import '../../common_widget/app_bar_common.dart';
// import '../../theme/app_colors.dart';
// import '../../utils/app_textstyle_su.dart';
// import '../../utils/image_path.dart';
// import '../../utils/strings.dart';
// import 'cubit/property_detail_cubit.dart';
// import 'feature_row_widget.dart';
//
// class BuildingFeaturesScreen extends StatelessWidget {
//   const BuildingFeaturesScreen({super.key});
//
//   Widget _sectionHeader(String title) {
//     return Padding(
//       padding: EdgeInsets.only(top: 16.0.h, bottom: 20.h),
//       child: Text(
//         title,
//         style: AppTextStyleSU.semiBold16(AppColors.primaryText),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar:
//       AppBarCommon(
//         assetPath: ImagePath.backThemeIcon,
//         iconHeight: 40,
//         titleText: Strings.buildingFeatures,
//         titleTextStyle: AppTextStyleSU.semiBold18(AppColors.primaryText),
//       ),
//
//       body: BlocBuilder<PropertyDetailCubit, PropertyDetailState>(
//         builder: (context, state) {
//           final data = state.propertyDetailsModel?.data;
//
//           return SingleChildScrollView(
//             padding: EdgeInsets.symmetric(horizontal: 16.w),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _sectionHeader('Property Information'),
//                 FeatureRowDetailed(
//                   title1: 'Address',
//                   value1: data?.building?.address ?? '-',
//                   title2: 'City',
//                   value2: data?.building?.city ?? '-',
//                   iconPath: ImagePath.addressIcon,
//                   iconPath2: ImagePath.cityIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Province',
//                   value1:data?.building?.province ?? '-',
//                   title2: 'Country',
//                   value2: data?.building?.country ??'-',
//                   iconPath: ImagePath.provinceIcon,
//                   iconPath2: ImagePath.countryIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Postal Code/Zip Code',
//                   value1: data?.building?.postalCode ?? '-',
//                   title2: 'Category',
//                   value2: data?.building?.address ??'-',
//                   iconPath: ImagePath.postalCodeZipIcon,
//                   iconPath2: ImagePath.categoryIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Date of Construction',
//                   value1:  data?.building?.dateOfConstruction ?? '-',
//                   title2: 'Condo Corporation',
//                   value2: '-',
//                   iconPath: ImagePath.dateOfConstructionIcon,
//                   iconPath2: ImagePath.condoCorporationIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Number of Floors',
//                   value1:  data?.numberOfFloors.toString() ?? '-',
//                   title2: 'Building Management',
//                   value2:  data?.building?.conciergeBuildingManagementInfo?? '-',
//                   iconPath: ImagePath.numberOfFloorsIcon,
//                   iconPath2: ImagePath.buildingManagementIcon,
//                 ),
//                 9.verticalSpace,
//                 _sectionHeader('Common Area Amenities'),
//                 FeatureRowDetailed(
//                   title1: 'Keyless Entry',
//                   value1:(data?.building?.keylessEntry ?? true) ? 'Yes' : 'No',
//                   title2: 'Buzzer System',
//                   value2: '-',
//                   iconPath: ImagePath.keylessEntryIcon,
//                   iconPath2: ImagePath.buzzerSystemIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Onsite Staff',
//                   value1: (data?.building?.onsiteStaff ?? true) ? 'Yes' : 'No',
//                   title2: 'Elevators',
//                   value2: (data?.building?.elevators ?? true) ? 'Yes' : 'No',
//                   iconPath: ImagePath.onsiteStaffIcon,
//                   iconPath2: ImagePath.elevatorsIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Security onsite',
//                   value1: (data?.building?.securityOnsite ?? true) ? 'Yes' : 'No',
//                   title2: '24/7 Concierge Service',
//                   value2: '-',
//                   iconPath: ImagePath.securityOnsiteIcon,
//                   iconPath2: ImagePath.sonciergeServiceIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Bicycle Storage',
//                   value1: (data?.building?.hasBicycleStorage ?? true) ? 'Yes' : 'No',
//                   title2: 'Wheelchair Access',
//                   value2: (data?.building?.wheelchairAccess ?? true) ? 'Yes' : 'No',
//                   iconPath: ImagePath.bicycleStorageIcon,
//                   iconPath2: ImagePath.wheelchairAccessIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Guest Suites',
//                   value1: (data?.building?.hasGuestSuites ?? true) ? 'Yes' : 'No',
//                   title2: 'Laundry Facilities',
//                   value2: (data?.building?.laundryFacilities ?? true) ? 'Yes' : 'No',
//                   iconPath: ImagePath.guestSuitesIcon,
//                   iconPath2: ImagePath.laundryFacilitiesIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Lawn & Snow',
//                   value1: '-',
//                   title2: 'Pet Spa',
//                   value2: data?.building?.petSpa ?? "-",
//                   iconPath: ImagePath.lawnSnowIcon,
//                   iconPath2: ImagePath.petSpaIcon,
//                 ),
//                 9.verticalSpace,
//                 _sectionHeader('Outdoor Amenities'),
//                 FeatureRowDetailed(
//                   title1: 'Barbecue Area',
//                   value1: '-',
//                   title2: 'Patio',
//                   value2:  data?.building?.outdoorPatio ?? "-",
//                   iconPath: ImagePath.barbecueAreaIcon,
//                   iconPath2: ImagePath.patioIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Rooftop Patio',
//                   value1: (data?.building?.hasRooftopPatio ?? true) ? 'Yes' : 'No',
//                   title2: 'Child Play Area',
//                   value2: '-',
//                   iconPath: ImagePath.rooftopPatioIcon,
//                   iconPath2: ImagePath.childPlayAreaIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Outdoor Pool',
//                   value1: (data?.building?.hasOutdoorPool ?? true) ? 'Yes' : 'No',
//                   title2: 'Cabanas',
//                   value2: '-',
//                   iconPath: ImagePath.outdoorPoolIcon,
//                   iconPath2: ImagePath.cabanasIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureTile(
//                   title: 'Tennis Court',
//                   value: (data?.building?.hasTennisCourt ?? true) ? 'Yes' : 'No',
//                   iconPath: ImagePath.tennisCourtIcon,
//                   isPropertyDetails: false,
//                 ),
//                 9.verticalSpace,
//                 _sectionHeader('Parking & Transportation'),
//                 FeatureRowDetailed(
//                   title1: 'Remote garage',
//                   value1: data?.building?.remoteGarage.toString() ?? "-",
//                   title2: 'Visitors parking',
//                   value2: data?.building?.visitorParking.toString() ?? "-",
//                   iconPath: ImagePath.unitParkingIcon,
//                   iconPath2: ImagePath.showerTypeParkingIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Parking garage',
//                   value1: data?.building?.parkingGarage.toString()?? "-",
//                   title2: 'Subway access',
//                   value2: data?.building?.hasSubwayAccess.toString() ?? "-",
//                   iconPath: ImagePath.upgradedParkingIcon,
//                   iconPath2: ImagePath.countertopsParkingIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Bus Transit',
//                   value1:  "-",
//                   title2: 'Car wash',
//                   value2: data?.building?.carWash.toString() ?? "-",
//                   iconPath: ImagePath.upgradedParkingIcon,
//                   iconPath2: ImagePath.countertopsParkingIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Central HVAC',
//                   value1: data?.centralHvac ?? '-',
//                   title2: 'Heating & AC Unit',
//                   value2: data?.heatingAcUnit ?? '-',
//                   iconPath: ImagePath.centralHVACParkingIcon,
//                   iconPath2: ImagePath.heatingUintParkingIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureTile(
//                   title: 'EV Charging Station',
//                   value: data?.building?.electricCarChargingStations.toString() ??'-',
//                   iconPath: ImagePath.heatedFloorsParkingIcon,
//                   isPropertyDetails: false,
//                 ),
//                 9.verticalSpace,
//                 _sectionHeader('Recreational Amenities'),
//                 FeatureRowDetailed(
//                   title1: 'Meeting Room',
//                   value1:(data?.building?.hasMeetingRoom   ?? true) ? 'Included' : 'Not Included',
//                   title2: 'Yoga/Pilates Room',
//                   value2: (data?.building?.hasYogaRoom   ?? true) ? 'Included' : 'Not Included',
//                   iconPath: ImagePath.meetingRoomIcon,
//                   iconPath2: ImagePath.yogaRoomIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Gym',
//                   value1: (data?.building?.gym   ?? true) ? 'Included' : 'Not Included',
//                   title2: 'Rec Room',
//                   value2: (data?.building?.recRoom   ?? true) ? 'Included' : 'Not Included',
//                   iconPath: ImagePath.gymIcon,
//                   iconPath2: ImagePath.recRoomIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Games Room',
//                   value1: (data?.building?.hasGameRoom   ?? true) ? 'Included' : 'Not Included',
//                   title2: 'Party Room',
//                   value2: (data?.building?.hasPartyRoom   ?? true) ? 'Included' : 'Not Included',
//                   iconPath: ImagePath.gamesRoomIcon,
//                   iconPath2: ImagePath.partyRoomIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Library',
//                   value1: (data?.building?.library   ?? true) ? 'Included' : 'Not Included',
//                   title2: 'Movie Room',
//                   value2:(data?.building?.hasMovieTheater   ?? true) ? 'Included' : 'Not Included',
//                   iconPath: ImagePath.libraryIcon,
//                   iconPath2: ImagePath.movieRoomIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Billiards Room',
//                   value1: (data?.building?.hasBilliardsRoom   ?? true) ? 'Included' : 'Not Included',
//                   title2: 'Whirlpool',
//                   value2: (data?.building?.hasWhirlpool   ?? true) ? 'Included' : 'Not Included',
//                   iconPath: ImagePath.billiardsRoomIcon,
//                   iconPath2: ImagePath.whirlpoolIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Steam Room',
//                   value1:(data?.building?.hasSteamRoom   ?? true) ? 'Included' : 'Not Included',
//                   title2: 'Sauna',
//                   value2: (data?.building?.hasSauna   ?? true) ? 'Included' : 'Not Included',
//                   iconPath: ImagePath.steamRoomIcon,
//                   iconPath2: ImagePath.saunaIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Basketball',
//                   value1: (data?.building?.hasBasketballCourt   ?? true) ? 'Included' : 'Not Included',
//                   title2: 'Outdoor Pool',
//                   value2: (data?.building?.hasOutdoorPool ?? true) ? 'Yes' : 'No',
//                   iconPath: ImagePath.basketballIcon,
//                   iconPath2: ImagePath.outdoorPoolAmenitiesIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Indoor Pool',
//                   value1: (data?.building?.hasPool ?? true) ? 'Yes' : 'No',
//                   title2: 'Ventilation Hood',
//                   value2: data?.ventilationHoodManufacture ?? "-",
//                   iconPath: ImagePath.indoorPoolIcon,
//                   iconPath2: ImagePath.ventilationHoodAmenitiesIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Piano Lounge',
//                   value1: (data?.building?.pianoLounge ?? true) ? 'Included' : 'Not Included',
//                   title2: 'Bowling Alley',
//                   value2: (data?.building?.hasBowlingAlley   ?? true) ? 'Included' : 'Not Included',
//                   iconPath: ImagePath.pianoLoungeIcon,
//                   iconPath2: ImagePath.bowlingAlleyIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Child Play Area',
//                   value1: (data?.building?.indoorChildPlayArea   ?? true) ? 'Included' : 'Not Included',
//                   title2: 'Ventilation Hood',
//                   value2: (data?.building?.hasVentilationHood   ?? true) ? 'Included' : 'Not Included',
//                   iconPath: ImagePath.childPlayAreaIcon,
//                   iconPath2: ImagePath.ventilationHoodAmenities2Icon,
//                 ),
//                 16.verticalSpace,
//                 FeatureTile(
//                   title: 'Golf Range',
//                   value:(data?.building?.hasGolfRange   ?? true) ? 'Included' : 'Not Included',
//                   iconPath: ImagePath.golfRangeIcon,
//                   isPropertyDetails: false,
//                 ),
//                 30.verticalSpace,
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
