// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:rypm_app/theme/app_colors.dart';
// import 'package:rypm_app/utils/app_textstyle_su.dart';
// import 'package:rypm_app/utils/image_path.dart';
// import 'package:rypm_app/utils/svg_icon.dart';

// class OverlappingProfileImages extends StatelessWidget {
//   const OverlappingProfileImages({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         // Left image (woman with striped shirt)
//         Container(
//           width: 167.w,
//           height: 226.w,
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(12.r),
//             image: DecorationImage(
//               image: AssetImage(ImagePath.overlappingProfileImages1),
//               fit: BoxFit.cover,
//             ),
//           ),
//         ),
//         // Right image overlapping (man with dark jacket)
//         Positioned(
//           left: 60.w,
//           child: Container(
//             width: 120.w,
//             height: 120.w,
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(12.r),
//               image: DecorationImage(
//                 image: AssetImage(ImagePath.overlappingProfileImages2),
//                 fit: BoxFit.cover,
//               ),
//             ),
//             child: Stack(
//               children: [
//                 // Chain link icon overlay
//                 Positioned(
//                   bottom: 8.h,
//                   left: 8.w,
//                   child: Container(
//                     width: 24.w,
//                     height: 24.w,
//                     decoration: BoxDecoration(
//                       color: AppColors.primaryColor,
//                       shape: BoxShape.circle,
//                     ),
//                     child: Icon(Icons.link, size: 14.w, color: Colors.white),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
