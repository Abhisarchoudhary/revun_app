// import 'dart:ui';
//
// import 'package:blur/blur.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:intl/intl.dart';
// import 'package:rypm_app/app_pages/schedule_tour/schedule_tour_view.dart';
// import 'package:rypm_app/app_pages/your_tour/cubit/your_tour_cubit.dart';
// import 'package:rypm_app/app_pages/your_tour/widgets/verify_identity_dialog_widget.dart';
// import 'package:rypm_app/app_pages/your_tour/widgets/donnot_miss_tour_widget.dart';
// import 'package:rypm_app/app_pages/your_tour/widgets/tour_status_label.dart';
// import 'package:rypm_app/common_widget/app_common_button.dart';
// import 'package:rypm_app/common_widget/app_common_outline_button.dart';
// import 'package:rypm_app/common_widget/cancel_showing_dialog.dart';
// import 'package:rypm_app/config/static_function.dart';
// import 'package:rypm_app/models/tour_and_task/tour_and_task.dart';
// import 'package:rypm_app/routes/app_pages.dart';
// import 'package:rypm_app/theme/app_colors.dart';
// import 'package:rypm_app/utils/app_textstyle_su.dart';
// import 'package:rypm_app/utils/constants.dart';
// import 'package:rypm_app/utils/image_path.dart';
// import 'package:rypm_app/utils/navigation.dart';
//
// class TaskListWidget extends StatelessWidget {
//   final TaskData task;
//   final Duration timeDifference;
//   TaskListWidget({super.key, required this.task})
//     : timeDifference = task.date?.difference(DateTime.now()) ?? Duration.zero;
//
//   @override
//   Widget build(BuildContext context) {
//     final date = task.date;
//     final address = task.property?.address ?? '';
//     return Stack(
//       alignment: AlignmentDirectional.bottomStart,
//       children: [
//         Image(
//           image:
//           task.property?.thumbnailImage == null
//                   ? const AssetImage(ImagePath.tourTempImage1)
//                   : NetworkImage(task.property!.thumbnailImage!)
//                       as ImageProvider,
//           height: 393.h,
//           width: double.infinity,
//           fit: BoxFit.fill,
//         ),
//         Positioned(
//           bottom: 0,
//           child: ClipRRect(
//             child: BackdropFilter(
//               filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
//               child: Container(
//                 height: 158.h,
//                 width: MediaQuery.of(context).size.width,
//                 padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
//                 decoration: BoxDecoration(color: AppColors.iconOverlayColor),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Column(
//                       children: [
//                         Row(
//                           children: [
//                             Padding(
//                               padding: EdgeInsets.only(bottom: 2.5.h),
//                               child: SvgPicture.asset(
//                                 ImagePath.calenderIcon,
//                                 colorFilter: const ColorFilter.mode(
//                                   Colors.white,
//                                   BlendMode.srcIn,
//                                 ),
//                                 height: 18.h,
//                                 width: 16.w,
//                               ),
//                             ),
//                             4.horizontalSpace,
//                             Text(
//                               DateFormat(
//                                 'EEE, MMM d',
//                               ).format(date ?? DateTime.now()),
//                               style:
//                               task.propertyScheduleStatus ==
//                                           PropertyScheduleStatus.cancelled
//                                       ? AppTextStyleSU.semiBold18(
//                                         AppColors.textWhiteColor,
//                                       ).copyWith(
//                                         decoration: TextDecoration.lineThrough,
//                                         decorationColor: Colors.white,
//                                       )
//                                       : AppTextStyleSU.semiBold18(
//                                         AppColors.textWhiteColor,
//                                       ),
//                             ),
//                             16.horizontalSpace,
//                             Container(
//                               height: 14.h,
//                               width: 2.w,
//                               color: AppColors.lightText,
//                             ),
//                             16.horizontalSpace,
//                             SvgPicture.asset(
//                               ImagePath.clockIcon,
//                               colorFilter: const ColorFilter.mode(
//                                 Colors.white,
//                                 BlendMode.srcIn,
//                               ),
//                               height: 14.h,
//                               width: 14.w,
//                             ),
//                             8.horizontalSpace,
//                             Text(
//                               DateFormat(
//                                 'hh:mm a',
//                               ).format(date ?? DateTime.now()),
//                               style:
//                               task.propertyScheduleStatus ==
//                                           PropertyScheduleStatus.cancelled
//                                       ? AppTextStyleSU.semiBold16(
//                                         AppColors.textWhiteColor,
//                                       ).copyWith(
//                                         decoration: TextDecoration.lineThrough,
//                                         decorationColor: Colors.white,
//                                       )
//                                       : AppTextStyleSU.semiBold16(
//                                         AppColors.textWhiteColor,
//                                       ),
//                             ),
//                           ],
//                         ),
//                         12.verticalSpace,
//                         Row(
//                           children: [
//                             SizedBox(
//                               height: 18.h,
//                               width: 18.w,
//                               child: SvgPicture.asset(
//                                 ImagePath.mapOutlinePinIcon,
//                                 colorFilter: const ColorFilter.mode(
//                                   Colors.white,
//                                   BlendMode.srcIn,
//                                 ),
//                               ),
//                             ),
//                             4.horizontalSpace,
//                             Expanded(
//                               child: Text(
//                                 address,
//                                 maxLines: 1,
//                                 overflow: TextOverflow.ellipsis,
//                                 style: AppTextStyleSU.regular18(
//                                   AppColors.textWhiteColor,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                     12.verticalSpace,
//                     Container(
//                       height: 1.5,
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [
//                             Colors.white10,
//                             Colors.white,
//                             Colors.white10,
//                           ],
//                         ),
//                       ),
//                     ),
//                     12.verticalSpace,
//                     _getTourActionButtons(task.propertyScheduleStatus, context),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//         Positioned(
//           top: 16.h,
//           left: 16.w,
//           child: TourStatusLabel(status: task.propertyScheduleStatus),
//         ),
//         if (task.propertyScheduleStatus == PropertyScheduleStatus.confirmed)
//           Positioned(
//             top: 16.h,
//             right: 16.w,
//             child: SizedBox(height: 24.h, width: 60.w).blurred(
//               blurColor: AppColors.primaryColor,
//               colorOpacity: 0.3,
//               borderRadius: BorderRadius.circular(16.r),
//               overlay: Text(
//                 "Tour",
//                 style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
//               ),
//             ),
//           ),
//         Visibility(
//           visible:
//           task.propertyScheduleStatus == PropertyScheduleStatus.pending &&
//               timeDifference.inHours <= 24 &&
//               timeDifference.inHours >= 4,
//           child: Positioned(
//             top: 16.h,
//             right: 16.w,
//             child: ClipRRect(
//               child: BackdropFilter(
//                 filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
//                 child: Container(
//                   padding: EdgeInsets.symmetric(
//                     vertical: 4.h,
//                     horizontal: 10.w,
//                   ),
//                   decoration: BoxDecoration(
//                     color: AppColors.primaryColor.withAlpha(76),
//                     borderRadius: BorderRadius.circular(16.r),
//                   ),
//                   child: Text(
//                     "Auto Cancels:  ${timeDifference.inHours} hrs ${timeDifference.inMinutes.remainder(60)} mins",
//                     style: AppTextStyleSU.regular14(AppColors.textWhiteColor),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _getTourActionButtons(
//     PropertyScheduleStatus status,
//     BuildContext context,
//   ) {
//     switch (status) {
//       case PropertyScheduleStatus.completed:
//         return Row(
//           children: [
//             AppCommonButton(
//               height: 50.h,
//               width: 130.w,
//               backgroundColor: Colors.white,
//               fontStyle: AppTextStyleSU.semiBold16(AppColors.primaryText),
//               borderRadius: BorderRadius.circular(16.r),
//               borderWidth: 0,
//               padding: EdgeInsets.symmetric(horizontal: 16.w),
//               text: "Reserve",
//               onPressed: () {
//                 // TODO: Reserve action
//               },
//             ),
//             12.horizontalSpace,
//             AppCommonOutlineButton(
//               height: 50.h,
//               fontStyle: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
//               borderRadius: BorderRadius.circular(16.r),
//               borderColor: Colors.white,
//               padding: EdgeInsets.symmetric(horizontal: 16.w),
//               text: "Not Interested",
//               onPressed: () {
//                 // TODO: Not Interested action
//               },
//             ),
//             const Spacer(),
//             Text(
//               "Tour",
//               style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
//             ),
//           ],
//         );
//       case PropertyScheduleStatus.confirmed:
//         return Row(
//           children: [
//             AppCommonButton(
//               height: 50.h,
//               backgroundColor: Colors.white,
//               fontStyle: AppTextStyleSU.semiBold16(AppColors.primaryText),
//               borderRadius: BorderRadius.circular(16.r),
//               borderWidth: 0,
//               padding: EdgeInsets.symmetric(horizontal: 16.w),
//               text: "Running Late?",
//               onPressed: () {
//                 NavigationService.navigateTo(
//                   AppRoutes.runningLateView,
//                   // arguments: tour,
//                 );
//               },
//             ),
//             12.horizontalSpace,
//             buildCancelButton(),
//             const Spacer(),
//             GestureDetector(
//               onTap:
//                   () => openGoogleMapsDirections(
//                     "${task.property!.latitude},${task.property!.longitude}",
//                   ),
//               child: Image.asset(
//                 ImagePath.googleMapImage,
//                 height: 40.h,
//                 width: 40.h,
//               ),
//             ),
//             12.horizontalSpace,
//             GestureDetector(
//               onTap:
//                   () => openUber(
//                     destLat: task.property?.latitude.toString() ?? '',
//                     destLng: task.property?.longitude.toString() ?? '',
//                   ),
//               child: SvgPicture.asset(
//                 ImagePath.uberIcon,
//                 height: 40.h,
//                 width: 40.h,
//               ),
//             ),
//           ],
//         );
//       case PropertyScheduleStatus.pending:
//         return Row(
//           children: [
//             AppCommonButton(
//               height: 50.h,
//               backgroundColor: Colors.white,
//               borderWidth: 0,
//               padding: EdgeInsets.symmetric(horizontal: 34.w),
//               fontStyle: AppTextStyleSU.semiBold16(AppColors.primaryText),
//               borderRadius: BorderRadius.circular(16.r),
//               text: "Confirm",
//               onPressed: () async {
//                 if(!isUserFaceVerified) {
//                   await showDialog(
//                   context: NavigationService.context,
//                   builder: (context) => ConfirmTourDialogWidget(),
//                   );
//                   return;
//                 }
//                 if (timeDifference.inHours >= 24 ||
//                     timeDifference.inHours <= 4) {
//                   // showDialog(
//                   //   context: NavigationService.context,
//                   //   builder: (context) => DonnotMissTourWidget(date: tour.date),
//                   // );
//                   return;
//                 }
//                 // context.read<YourTourCubit>().confirmTour(tour, context);
//               },
//             ),
//             12.horizontalSpace,
//             buildCancelButton(),
//             const Spacer(),
//             Text(
//               "Tour",
//               style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
//             ),
//           ],
//         );
//       case PropertyScheduleStatus.cancelled:
//         return Row(
//           children: [
//             AppCommonButton(
//               height: 50.h,
//               backgroundColor: Colors.white,
//               borderWidth: 0,
//               padding: EdgeInsets.symmetric(horizontal: 20.w),
//               fontStyle: AppTextStyleSU.semiBold16(AppColors.primaryText),
//               borderRadius: BorderRadius.circular(16.r),
//               text: "Reschedule",
//               onPressed: () {
//                 NavigationService.navigateTo(
//                   AppRoutes.scheduleTourView,
//                   arguments: ScheduleTourArguments(
//                     useThreeStep: true,
//                     propertyId: task.propertyId ?? staticPropertyID!,
//                     tourId: task.id,
//                   ),
//                 );
//               },
//             ),
//             const Spacer(),
//             Text(
//               "Tour",
//               style: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
//             ),
//           ],
//         );
//     }
//   }
//
//   AppCommonOutlineButton buildCancelButton() {
//     return AppCommonOutlineButton(
//       height: 50.h,
//       fontStyle: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
//       borderRadius: BorderRadius.circular(16.r),
//       borderColor: Colors.white,
//       padding: EdgeInsets.symmetric(horizontal: 16.w),
//       text: "Cancel",
//       onPressed: () {
//         showDialog(
//           context: NavigationService.context,
//           builder:
//               (context) => CancelShowingDialog(
//                 rescheduleTap: () {
//                   NavigationService.navigateTo(
//                     AppRoutes.scheduleTourView,
//                     arguments: ScheduleTourArguments(
//                       useThreeStep: true,
//                       tourId: task.id,
//                       propertyId: task.propertyId ?? staticPropertyID!,
//                     ),
//                   );
//                 },
//                 cancelAnywayTap: () {
//                   // context.read<YourTourCubit>().cancelAnywayTap(tour, context);
//                 },
//               ),
//         );
//       },
//     );
//   }
// }
