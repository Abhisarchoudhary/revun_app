// import 'dart:ui';

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:rypm_app/app_pages/documents/cubit/documents_cubit.dart';
// import 'package:rypm_app/app_pages/documents/cubit/documents_state.dart';
// import 'package:rypm_app/app_pages/documents/pages/flexible_image_widget.dart';
// import 'package:rypm_app/app_pages/documents/pages/government/government_camera_view.dart';
// import 'package:rypm_app/common_widget/app_common_button.dart';
// import 'package:rypm_app/common_widget/common_appbar.dart';
// import 'package:rypm_app/common_widget/custom_confirmation_dialog.dart';
// import 'package:rypm_app/theme/app_colors.dart';
// import 'package:rypm_app/utils/app_textstyle_su.dart';
// import 'package:rypm_app/utils/image_path.dart';
// import 'package:rypm_app/utils/svg_icon.dart';

// class UploadIdView extends StatelessWidget {
//   final bool isMultipleUpload;
//   final String idName;
//   const UploadIdView({
//     super.key,
//     required this.isMultipleUpload,
//     required this.idName,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CommonAppbar(title: "Identity Verification", fontSize: 16.sp),
//       body: BlocBuilder<DocumentsCubit, DocumentsState>(
//         builder: (context, state) {
//           final frontImagePath = state.governmentIds?.canadianIdFront;
//           final backImagePath = state.governmentIds?.canadianIdBack;

//           return Padding(
//             padding: EdgeInsets.symmetric(horizontal: 16.w),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 40.verticalSpace,

//                 Column(
//                   children: [
//                     Container(
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(16.r),
//                         border:
//                             frontImagePath != null && frontImagePath.isNotEmpty
//                                 ? null
//                                 : Border.all(color: AppColors.fieldBorderColor),
//                       ),
//                       child:
//                           frontImagePath != null && frontImagePath.isNotEmpty
//                               ? ClipRRect(
//                                 borderRadius: BorderRadius.circular(16.r),
//                                 child: Stack(
//                                   alignment: Alignment.bottomCenter,
//                                   children: [
//                                     ClipRRect(
//                                       borderRadius: BorderRadius.circular(16.r),
//                                       child: FlexibleImageWidget(
//                                         imagePath: frontImagePath,
//                                         fit: BoxFit.fill,
//                                         height: 204.h,
//                                         width: double.infinity,
//                                       ),
//                                     ),
//                                     ClipRRect(
//                                       child: BackdropFilter(
//                                         filter: ImageFilter.blur(
//                                           sigmaX: 10,
//                                           sigmaY: 10,
//                                         ),
//                                         child: Container(
//                                           height: 46.h,
//                                           padding: EdgeInsets.symmetric(
//                                             horizontal: 16.w,
//                                             vertical: 15.h,
//                                           ),
//                                           decoration: BoxDecoration(
//                                             borderRadius: BorderRadius.vertical(
//                                               bottom: Radius.circular(16.r),
//                                             ),
//                                             color: AppColors.primaryColor
//                                                 .withOpacity(.3),
//                                           ),
//                                           child: Row(
//                                             children: [
//                                               Text(
//                                                 "Government ID (Front side)",
//                                                 style:
//                                                     AppTextStyleSU.semiBold16(
//                                                       AppColors.textWhiteColor,
//                                                     ),
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               )
//                               : InkWell(
//                                 onTap: () {
//                                   Navigator.push(
//                                     context,
//                                     MaterialPageRoute(
//                                       builder: (context) {
//                                         return GovernmentIdCameraView(
//                                           documentSide: DocumentSide.front,
//                                           documentType:
//                                               GovernmentDocumentType.canadianId,
//                                         );
//                                       },
//                                     ),
//                                   );
//                                 },
//                                 child: Padding(
//                                   padding: EdgeInsets.all(20.h),
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         "Front Side",
//                                         style: AppTextStyleSU.semiBold16(
//                                           AppColors.primaryColor,
//                                         ),
//                                       ),
//                                       36.verticalSpace,
//                                       Align(
//                                         alignment: Alignment.center,
//                                         child: Container(
//                                           height: 40.h,
//                                           width: 40.w,
//                                           padding: EdgeInsets.all(8.h),
//                                           decoration: BoxDecoration(
//                                             shape: BoxShape.circle,
//                                             color: AppColors.primaryColor,
//                                           ),
//                                           child: SvgPicture.asset(
//                                             ImagePath.cloudUploadIcon,
//                                           ),
//                                         ),
//                                       ),
//                                       17.verticalSpace,
//                                       Row(
//                                         mainAxisAlignment:
//                                             MainAxisAlignment.center,
//                                         children: [
//                                           // Leading Icon
//                                           SvgPicture.asset(
//                                             ImagePath.uploadFrontIcon,
//                                             height: 32.h,
//                                             width: 43.w,
//                                           ),

//                                           8.horizontalSpace,
//                                           // Title and Subtitle
//                                           Column(
//                                             crossAxisAlignment:
//                                                 CrossAxisAlignment.start,
//                                             children: [
//                                               Text(
//                                                 "Upload Government ID",
//                                                 style:
//                                                     AppTextStyleSU.semiBold14(
//                                                       AppColors.primaryColor,
//                                                     ),
//                                               ),
//                                               6.verticalSpace,
//                                               // Optional spacing between title and subtitle
//                                               Text(
//                                                 "PDF, JPEG or PNG only",
//                                                 style: AppTextStyleSU.regular14(
//                                                   AppColors.primaryColor,
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                         ],
//                                       ),
//                                       24.verticalSpace,
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                     ),
//                     16.verticalSpace,
//                     Row(
//                       children: [
//                         Expanded(
//                           child: GestureDetector(
//                             onTap:
//                                 () => showDialog(
//                                   context: context,
//                                   builder:
//                                       (context) => CustomConfirmDialog(
//                                         title: "Replace This Item?",
//                                         description:
//                                             "Are you sure you want to Replace This Item?",
//                                         confirmText: "Replace",
//                                         onConfirm: () {
//                                           Navigator.pop(context);
//                                           Navigator.push(
//                                             context,
//                                             MaterialPageRoute(
//                                               builder: (context) {
//                                                 return GovernmentIdCameraView(
//                                                   documentSide:
//                                                       DocumentSide.front,
//                                                   documentType:
//                                                       GovernmentDocumentType
//                                                           .canadianId,
//                                                 );
//                                               },
//                                             ),
//                                           );
//                                         },
//                                         cancelText: "Cancel",
//                                         onCancel: () => Navigator.pop(context),
//                                       ),
//                                 ),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 SvgPicture.asset(
//                                   ImagePath.docReplaceIcon,
//                                   height: 24.h,
//                                   width: 24.h,
//                                 ),
//                                 4.horizontalSpace,
//                                 Text(
//                                   "Replace",
//                                   style: AppTextStyleSU.regular18(
//                                     AppColors.primaryColor,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                         15.horizontalSpace,
//                         Expanded(
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               SvgPicture.asset(
//                                 ImagePath.downloadIcon,
//                                 height: 24.h,
//                                 width: 24.h,
//                               ),
//                               4.horizontalSpace,
//                               Text(
//                                 "Download",
//                                 style: AppTextStyleSU.semiBold18(
//                                   AppColors.primaryText,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                     32.verticalSpace,
//                     Visibility(
//                       visible:
//                           (frontImagePath != null &&
//                               frontImagePath.isNotEmpty &&
//                               isMultipleUpload) ||
//                           (isMultipleUpload &&
//                               backImagePath != null &&
//                               backImagePath.isNotEmpty),
//                       child: Container(
//                         height: 230.h,
//                         decoration: BoxDecoration(
//                           color: AppColors.dividerColor,
//                           borderRadius: BorderRadius.circular(16.r),
//                           border: Border.all(color: AppColors.fieldBorderColor),
//                         ),
//                         child:
//                             backImagePath != null && backImagePath.isNotEmpty
//                                 ? ClipRRect(
//                                   borderRadius: BorderRadius.circular(16.r),
//                                   child: Column(
//                                     children: [
//                                       Stack(
//                                         alignment: Alignment.bottomCenter,
//                                         children: [
//                                           ClipRRect(
//                                             borderRadius: BorderRadius.circular(
//                                               16.r,
//                                             ),
//                                             child: FlexibleImageWidget(
//                                               imagePath: backImagePath,
//                                               fit: BoxFit.fill,
//                                               height: 204.h,
//                                               width: double.infinity,
//                                             ),
//                                           ),
//                                           ClipRRect(
//                                             child: BackdropFilter(
//                                               filter: ImageFilter.blur(
//                                                 sigmaX: 10,
//                                                 sigmaY: 10,
//                                               ),
//                                               child: Container(
//                                                 height: 46.h,
//                                                 padding: EdgeInsets.symmetric(
//                                                   horizontal: 16.w,
//                                                   vertical: 15.h,
//                                                 ),
//                                                 decoration: BoxDecoration(
//                                                   borderRadius:
//                                                       BorderRadius.vertical(
//                                                         bottom: Radius.circular(
//                                                           16.r,
//                                                         ),
//                                                       ),
//                                                   color: AppColors.primaryColor
//                                                       .withOpacity(.3),
//                                                 ),
//                                                 child: Row(
//                                                   children: [
//                                                     Text(
//                                                       "Government ID (Back side)",
//                                                       style:
//                                                           AppTextStyleSU.semiBold16(
//                                                             AppColors
//                                                                 .textWhiteColor,
//                                                           ),
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                       16.verticalSpace,
//                                     ],
//                                   ),
//                                 )
//                                 : InkWell(
//                                   onTap: () {
//                                     Navigator.push(
//                                       context,
//                                       MaterialPageRoute(
//                                         builder: (context) {
//                                           return GovernmentIdCameraView(
//                                             documentSide: DocumentSide.back,
//                                             documentType:
//                                                 GovernmentDocumentType
//                                                     .canadianId,
//                                           );
//                                         },
//                                       ),
//                                     );
//                                   },
//                                   child: Padding(
//                                     padding: EdgeInsets.all(16.h),
//                                     child: Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         Text(
//                                           "Back Side",
//                                           style: AppTextStyleSU.semiBold16(
//                                             AppColors.primaryColor,
//                                           ),
//                                         ),
//                                         11.verticalSpace,
//                                         Align(
//                                           alignment: Alignment.center,
//                                           child: SvgPicture.asset(
//                                             ImagePath.uploadBackIcon,
//                                             height: 80.h,
//                                             width: 101.w,
//                                           ),
//                                         ),
//                                         17.verticalSpace,
//                                         Column(
//                                           crossAxisAlignment:
//                                               CrossAxisAlignment.center,
//                                           mainAxisAlignment:
//                                               MainAxisAlignment.center,
//                                           children: [
//                                             Align(
//                                               alignment: Alignment.center,
//                                               child: Text(
//                                                 "Upload or scan Government ID",
//                                                 style:
//                                                     AppTextStyleSU.semiBold16(
//                                                       AppColors.primaryColor,
//                                                     ),
//                                               ),
//                                             ),
//                                             8.verticalSpace,
//                                             // Optional spacing between title and subtitle
//                                             Text(
//                                               "PDF, JPEG or PNG only",
//                                               style: AppTextStyleSU.regular16(
//                                                 AppColors.primaryColor,
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                         24.verticalSpace,
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                       ),
//                     ),
//                     16.verticalSpace,
//                     Row(
//                       children: [
//                         Expanded(
//                           child: GestureDetector(
//                             onTap: () {
//                               if (backImagePath == null ||
//                                   backImagePath.isEmpty) {
//                                 return;
//                               }
//                               showDialog(
//                                 context: context,
//                                 builder:
//                                     (context) => CustomConfirmDialog(
//                                       title: "Replace This Item?",
//                                       description:
//                                           "Are you sure you want to Replace This Item?",
//                                       confirmText: "Replace",
//                                       onConfirm: () {
//                                         Navigator.pop(context);
//                                         Navigator.push(
//                                           context,
//                                           MaterialPageRoute(
//                                             builder: (context) {
//                                               return GovernmentIdCameraView(
//                                                 documentSide: DocumentSide.back,
//                                                 documentType:
//                                                     GovernmentDocumentType
//                                                         .canadianId,
//                                               );
//                                             },
//                                           ),
//                                         );
//                                       },
//                                       cancelText: "Cancel",
//                                       onCancel: () => Navigator.pop(context),
//                                     ),
//                               );
//                             },
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 SvgIcon(
//                                   assetPath: ImagePath.docReplaceIcon,
//                                   height: 24.h,
//                                   width: 24.h,
//                                   color:
//                                       backImagePath == null ||
//                                               backImagePath.isEmpty
//                                           ? AppColors.disableButtonColor
//                                           : AppColors.primaryColor,
//                                 ),
//                                 4.horizontalSpace,
//                                 Text(
//                                   "Replace",
//                                   style: AppTextStyleSU.regular18(
//                                     backImagePath != null &&
//                                             backImagePath.isNotEmpty
//                                         ? AppColors.primaryColor
//                                         : AppColors.disableButtonColor,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                         15.horizontalSpace,
//                         Expanded(
//                           child: GestureDetector(
//                             onTap: () {
//                               if (backImagePath != null &&
//                                   backImagePath.isNotEmpty) {
//                                 // Download functionality
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   SnackBar(
//                                     content: Text(
//                                       'Download functionality coming soon',
//                                     ),
//                                   ),
//                                 );
//                               } else {
//                                 // Upload - navigate to camera
//                                 Navigator.push(
//                                   context,
//                                   MaterialPageRoute(
//                                     builder: (context) {
//                                       return GovernmentIdCameraView(
//                                         documentSide: DocumentSide.back,
//                                         documentType:
//                                             GovernmentDocumentType.canadianId,
//                                       );
//                                     },
//                                   ),
//                                 );
//                               }
//                             },
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 SvgPicture.asset(
//                                   backImagePath != null &&
//                                           backImagePath.isNotEmpty
//                                       ? ImagePath.downloadIcon
//                                       : ImagePath.uploadIcon,
//                                   height: 24.h,
//                                   width: 24.h,
//                                 ),
//                                 4.horizontalSpace,
//                                 Text(
//                                   backImagePath != null &&
//                                           backImagePath.isNotEmpty
//                                       ? "Download"
//                                       : "Upload",
//                                   style: AppTextStyleSU.semiBold18(
//                                     AppColors.primaryText,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//                 Spacer(),
//                 24.verticalSpace,
//                 AppCommonButton(
//                   isDisabled:
//                       (frontImagePath == null || frontImagePath.isEmpty) ||
//                       (isMultipleUpload &&
//                           (backImagePath == null || backImagePath.isEmpty)),
//                   text: "Continue",
//                   onPressed: () async {
//                     if ((!isMultipleUpload &&
//                             frontImagePath != null &&
//                             frontImagePath.isNotEmpty) ||
//                         (frontImagePath != null &&
//                             frontImagePath.isNotEmpty &&
//                             backImagePath != null &&
//                             backImagePath.isNotEmpty)) {
//                       // Navigate back or to next screen
//                       Navigator.pop(context);
//                     } else {
//                       // Navigate to camera for missing side
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (context) {
//                             return GovernmentIdCameraView(
//                               documentSide:
//                                   frontImagePath == null ||
//                                           frontImagePath.isEmpty
//                                       ? DocumentSide.front
//                                       : DocumentSide.back,
//                               documentType: GovernmentDocumentType.canadianId,
//                             );
//                           },
//                         ),
//                       );
//                     }
//                   },
//                   width: double.infinity,
//                   borderRadius: BorderRadius.circular(16.r),
//                 ),
//                 24.verticalSpace,
//                 // AppCommonButton(text: "Continue", onPressed: () => NavigationService.navigateTo(AppRoutes.documentScannerView),width: double.infinity,borderRadius: BorderRadius.circular(16.r),)
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
