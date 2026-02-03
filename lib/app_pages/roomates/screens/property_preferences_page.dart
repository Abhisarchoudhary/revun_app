// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:rypm_app/app_pages/find_a_roomates/cubit/roommate_profile_cubit.dart';
// import 'package:rypm_app/app_pages/find_a_roomates/cubit/roommate_profile_state.dart';
// import 'package:rypm_app/app_pages/find_a_roomates/widgets/location.dart';
// import 'package:rypm_app/app_pages/find_a_roomates/widgets/price.dart';
// import 'package:rypm_app/app_pages/find_a_roomates/widgets/property_type.dart';
// import 'package:rypm_app/common_widget/app_common_button.dart';
// import 'package:rypm_app/common_widget/common_appbar.dart';
// import 'package:rypm_app/theme/app_colors.dart';

// class PropertyPreferencesPage extends StatefulWidget {
//   const PropertyPreferencesPage({super.key});

//   @override
//   State<PropertyPreferencesPage> createState() =>
//       _PropertyPreferencesPageState();
// }

// class _PropertyPreferencesPageState extends State<PropertyPreferencesPage> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CommonAppbar(title: "Property Preferences"),
//       body: BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
//         builder: (context, state) {
//           return SingleChildScrollView(
//             padding: EdgeInsets.symmetric(horizontal: 16.w),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 24.verticalSpace,
//                 PropertyLocationWidget(state: state),
//                 24.verticalSpace,
//                 24.verticalSpace,
//                 // Property Type Section
//                 PreferencesTypeSectionWidget(),
//                 24.verticalSpace,
//                 PropertyPriceWidget(), // Space for bottom button
//               ],
//             ),
//           );
//         },
//       ),
//       bottomNavigationBar:
//           BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
//             builder: (context, state) {
//               final cubit = context.read<RoommateProfileCubit>();
//               return Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   // Save & Next button
//                   Padding(
//                     padding: EdgeInsets.all(16.w),
//                     child: AppCommonButton(
//                       width: double.infinity,
//                       text: "Save & Next",
//                       onPressed:
//                           cubit.isPropertyPreferencesValid
//                               ? () {
//                                 Navigator.of(context).pop();
//                               }
//                               : () {},
//                       borderColor:
//                           cubit.isPropertyPreferencesValid
//                               ? AppColors.primaryColor
//                               : AppColors.lightGrayBorderColor,
//                       backgroundColor:
//                           cubit.isPropertyPreferencesValid
//                               ? AppColors.primaryColor
//                               : AppColors.lightGrayBorderColor,
//                     ),
//                   ),

//                   // Progress indicator
//                   _buildProgressIndicator(),
//                 ],
//               );
//             },
//           ),
//     );
//   }

//   Widget _buildProgressIndicator() {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
//       child: Row(
//         children: [
//           // Progress step 1 (completed)
//           Container(
//             width: 24.w,
//             height: 4.h,
//             decoration: BoxDecoration(
//               color: AppColors.primaryColor,
//               borderRadius: BorderRadius.circular(2.r),
//             ),
//           ),

//           8.horizontalSpace,

//           // Progress step 2 (completed)
//           Container(
//             width: 24.w,
//             height: 4.h,
//             decoration: BoxDecoration(
//               color: AppColors.primaryColor,
//               borderRadius: BorderRadius.circular(2.r),
//             ),
//           ),

//           8.horizontalSpace,

//           // Progress step 3 (current)
//           Container(
//             width: 24.w,
//             height: 4.h,
//             decoration: BoxDecoration(
//               color: AppColors.primaryColor,
//               borderRadius: BorderRadius.circular(2.r),
//             ),
//           ),

//           8.horizontalSpace,

//           // Progress step 4 (pending)
//           Container(
//             width: 24.w,
//             height: 4.h,
//             decoration: BoxDecoration(
//               color: AppColors.lightGrayBorderColor,
//               borderRadius: BorderRadius.circular(2.r),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
