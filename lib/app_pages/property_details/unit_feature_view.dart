// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:rypm_app/app_pages/property_details/cubit/property_detail_cubit.dart';
// import 'package:rypm_app/app_pages/property_details/cubit/property_detail_state.dart';
// import 'package:rypm_app/common_widget/app_bar_common.dart';
//
// import '../../theme/app_colors.dart';
// import '../../utils/app_textstyle_su.dart';
// import '../../utils/image_path.dart';
// import '../../utils/strings.dart';
// import 'feature_row_widget.dart';
//
//
// class UnitFeatureScreen extends StatelessWidget {
//   const UnitFeatureScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBarCommon(
//         assetPath: ImagePath.backThemeIcon,
//         iconHeight: 40,
//         titleText: Strings.unitFeatures,
//         titleTextStyle: AppTextStyleSU.semiBold18(AppColors.primaryText),
//       ),
//       body: BlocBuilder<PropertyDetailCubit, PropertyDetailState>(
//         builder: (context, state) {
//           final data = state.propertyDetailsModel?.data;
//           return SingleChildScrollView(
//             padding: EdgeInsets.symmetric(horizontal: 16.w),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _sectionHeader('General Information'),
//                 FeatureRowDetailed(
//                   title1: 'Available Date',
//                   value1: data?.propertyDetails?.earliestMoveInDate ?? '-',
//                   title2: 'Property Condition',
//                   value2: data?.propertyCondition ?? '-',
//                   iconPath: ImagePath.availableDateIcon,
//                   iconPath2: ImagePath.propertyConditionIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Basement Details',
//                   value1: data?.basementDetails ?? '-',
//                   title2: 'Basement Included',
//                   value2:  data?.basementIncluded ?? '-',
//                   iconPath: ImagePath.basementDetailsIcon,
//                   iconPath2: ImagePath.basementIncludedIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Square Feet',
//                   value1: '-',
//                   title2: 'Floors In Units',
//                   value2:  data?.numberOfFloors.toString() ??'-',
//                   iconPath: ImagePath.squareFeetIcon,
//                   iconPath2: ImagePath.floorsInUnitsIcon,
//                 ),
//
//                 _sectionSubHeader('Common Area'),
//                 FeatureRowDetailed(
//                   title1: 'Fireplace',
//                   value1: data?.fireplace ?? '-',
//                   title2: 'Window Coverin',
//                   value2:   data?.windowCoverings ??  '-',
//                   iconPath: ImagePath.fireplaceIcon,
//                   iconPath2: ImagePath.windowCoverinIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Flooring',
//                   value1: data?.numberOfFloors.toString() ?? '-',
//                   title2: 'Ceiling Height',
//                   value2: data?.ceilingHight ?? '-',
//                   iconPath: ImagePath.flooringIcon,
//                   iconPath2: ImagePath.ceilingHeightIcon,
//                 ),
//                 9.verticalSpace,
//                 _sectionHeader('Bedrooms'),
//                 FeatureRowDetailed(
//                   title1: 'Bedrooms',
//                   value1: data?.bedrooms ?? '-',
//                   title2: 'Bedroom Layout',
//                   value2: '-',
//                   iconPath: ImagePath.bedroomsIcon,
//                   iconPath2: ImagePath.bedroomLayoutIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Closets',
//                   value1: data?.fireplace ??"-",
//                   title2: 'En-Suite Bathrooms',
//                   value2: '-',
//                   iconPath: ImagePath.closetsNewIcon,
//                   iconPath2: ImagePath.enSuitBathroomIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Fireplace',
//                   value1:data?.fireplace ?? "-",
//                   title2: 'Den (as bedroom)',
//                   value2: data?.bedrooms ?? "-",
//                   iconPath: ImagePath.fireplaceIcon,
//                   iconPath2: ImagePath.denIcon,
//                 ),
//                 9.verticalSpace,
//                 _sectionHeader('Bathroom'),
//                 FeatureRowDetailed(
//                   title1: 'Bathrooms',
//                   value1: data?.cooktopManufacture ?? "-",
//                   title2: 'Shower Type',
//                   value2: data?.showerType ?? "-",
//                   iconPath: ImagePath.enSuitBathroomIcon,
//                   iconPath2: ImagePath.unitShowerIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Upgraded',
//                   value1:  (data?.upgradedBathrooms ?? true) ? 'Yes' : 'No',
//                   title2: 'Countertops',
//                   value2: data?.countertopsBathroom ?? "-",
//                   iconPath: ImagePath.upgradedIcon,
//                   iconPath2: ImagePath.unitCountertopsIcon,
//                 ),
//                 9.verticalSpace,
//                 _sectionHeader('Laundry & HVAC'),
//                 FeatureRowDetailed(
//                   title1: 'Central HVAC',
//                   value1: '-',
//                   title2: 'Heating & AC Unit',
//                   value2: '-',
//                   iconPath: ImagePath.centralHVACIcon,
//                   iconPath2: ImagePath.heatingACIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Heated Floors',
//                   value1:(data?.heatedFloors ?? true) ? 'Yes' : 'No',
//                   title2: 'Washer & Dryer',
//                   value2: data?.washerAndDryer ?? "-",
//                   iconPath: ImagePath.heatedFloorsIcon,
//                   iconPath2: ImagePath.washerIcon,
//                 ),
//                 _sectionSubHeader('Appliance Brands'),
//                 FeatureRowDetailed(
//                   title1: 'Furnace/Boiler',
//                   value1: '-',
//                   title2: 'Water Heater Tank',
//                   value2: data?.propertyDetails?.hotWaterTankProvider ?? '-',
//                   iconPath: ImagePath.furnaceIcon,
//                   iconPath2: ImagePath.waterHeaterIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Washer & Dryer',
//                   value1: data?.washerAndDryer ?? '-',
//                   title2: 'Air Conditioning',
//                   value2: '-',
//                   iconPath: ImagePath.washerIcon,
//                   iconPath2: ImagePath.airConditioningIcon,
//                 ),
//                 9.verticalSpace,
//                 _sectionHeader('Kitchen'),
//                 FeatureRowDetailed(
//                   title1: 'Countertop',
//                   value1: data?.countertops ?? '-',
//                   title2: 'Dishwasher - Included',
//                   value2: (data?.dishwasher ?? true) ? 'Yes' : 'No',
//                   iconPath: ImagePath.countertopIcon,
//                   iconPath2: ImagePath.dishwasherIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Upgraded',
//                   value1: (data?.upgradedKitchen ?? true) ? 'Yes' : 'No',
//                   title2: 'Appliance Finishes',
//                   value2: '-',
//                   iconPath: ImagePath.applianceFinishesIcon,
//                   iconPath2: ImagePath.applianceFinishesIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Ice Maker',
//                   value1: data?.newIceMaker ?? "-",
//                   title2: 'Backsplash',
//                   value2: (data?.upgradedBackSplash ?? true) ? 'Yes' : 'No',
//                   iconPath: ImagePath.iceMakerIcon,
//                   iconPath2: ImagePath.backsplashIcon,
//                 ),
//                 _sectionSubHeader('Appliance Brands'),
//                 FeatureRowDetailed(
//                   title1: 'Refrigerator',
//                   value1: data?.propertyDetails?.refrigeratorManufacture ?? "-",
//                   title2: 'Range/Stove',
//                   value2:data?.stoveOven ?? "-",
//                   iconPath: ImagePath.refrigeratorIcon,
//                   iconPath2: ImagePath.rangeStoveIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Dishwasher',
//                   value1:(data?.dishwasher ?? true) ? 'Yes' : 'No',
//                   title2: 'Microwave',
//                   value2: data?.propertyDetails?.microwaveManufacture ?? "-",
//                   iconPath: ImagePath.dishwasherIcon,
//                   iconPath2: ImagePath.microwaveIcon,
//                 ),
//                 16.verticalSpace,
//                 FeatureRowDetailed(
//                   title1: 'Cooktop',
//                   value1: data?.cooktopManufacture ?? "-",
//                   title2: 'Ventilation Hood',
//                   value2: data?.ventilationHoodManufacture ?? "-",
//                   iconPath: ImagePath.cooktopIcon,
//                   iconPath2: ImagePath.ventilationHoodIcon,
//                 ),
//                 30.verticalSpace,
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   Widget _sectionHeader(String title) {
//     return Padding(
//       padding: EdgeInsets.only(top: 20.0.h, bottom: 20.h),
//       child: Text(
//         title,
//         style: AppTextStyleSU.semiBold16(AppColors.primaryText),
//       ),
//     );
//   }
//
//   Widget _sectionSubHeader(String title) {
//     return Padding(
//       padding: EdgeInsets.only(top: 20.0.h, bottom: 20.h),
//       child: Text(
//         title,
//         style: AppTextStyleSU.semiBold12(AppColors.primaryText),
//       ),
//     );
//   }
// }
