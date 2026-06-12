// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:revun/common_widget/app_textfield.dart';
// import 'package:revun/theme/app_colors.dart';
// import 'package:revun/utils/app_textstyle_su.dart';
// import 'package:revun/utils/image_path.dart';
// import 'package:revun/utils/svg_icon.dart';

// class BlurSearchPage extends StatefulWidget {
//   const BlurSearchPage({super.key});

//   @override
//   State<BlurSearchPage> createState() => _BlurSearchPageState();
// }

// class _BlurSearchPageState extends State<BlurSearchPage>
//     with SingleTickerProviderStateMixin {
//   final TextEditingController _searchController = TextEditingController();
//   final FocusNode _focusNode = FocusNode();
//   late AnimationController _animationController;
//   late Animation<Offset> _slideAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 300),
//       vsync: this,
//     );

//     _slideAnimation = Tween<Offset>(
//       begin: const Offset(0, -1),
//       end: Offset.zero,
//     ).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
//     );

//     // Start animation
//     _animationController.forward();

//     // Auto focus the search field when the overlay opens
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _focusNode.requestFocus();
//     });
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     _searchController.dispose();
//     _focusNode.dispose();
//     super.dispose();
//   }

//   void _closeSearch() async {
//     await _animationController.reverse();
//     if (mounted) {
//       Navigator.pop(context);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Material(
//       color: Colors.transparent,
//       child: Stack(
//         children: [
//           // Transparent background that closes the search when tapped
//           GestureDetector(
//             onTap: _closeSearch,
//             child: Container(
//               color: Colors.transparent,
//               width: double.infinity,
//               height: double.infinity,
//             ),
//           ),

//           // Search overlay content - limited height with animation
//           Positioned(
//             top: 0,
//             left: 0,
//             right: 0,
//             child: SlideTransition(
//               position: _slideAnimation,
//               child: Container(
//                 height: 852.h, // Fixed height instead of full screen
//                 decoration: BoxDecoration(
//                   color: AppColors.primaryColor.withOpacity(0.50),
//                 ),
//                 child: SafeArea(
//                   child: Padding(
//                     padding: EdgeInsets.all(16.w),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Search bar with close button
//                         Row(
//                           children: [
//                             // Search input field
//                             Expanded(
//                               child: AppTextField(
//                                 borderRadius: 39.r,
//                                 controller: _searchController,
//                                 focusNode: _focusNode,
//                                 hintText: 'Search name, phone number or email',
//                                 hintStyle: AppTextStyleSU.regular14(
//                                   AppColors.lightText,
//                                 ),
//                                 prefixIcon: Padding(
//                                   padding: EdgeInsets.only(
//                                     left: 16.w,
//                                     top: 16.h,
//                                     bottom: 16.h,
//                                   ),
//                                   child: SvgIcon(
//                                     assetPath: ImagePath.searchIcon,
//                                     height: 20.h,
//                                     width: 20.w,
//                                   ),
//                                 ),
//                                 // To prevent double borders
//                               ),
//                             ),
//                             12.horizontalSpace,

//                             // Close button
//                             GestureDetector(
//                               onTap: _closeSearch,
//                               child: Container(
//                                 width: 48.w,
//                                 height: 48.h,
//                                 decoration: BoxDecoration(
//                                   color: Colors.white,
//                                   shape: BoxShape.circle,
//                                   boxShadow: [
//                                     BoxShadow(
//                                       color: Colors.black.withOpacity(0.1),
//                                       blurRadius: 8,
//                                       offset: const Offset(0, 2),
//                                     ),
//                                   ],
//                                 ),
//                                 child: Icon(
//                                   Icons.close,
//                                   color: AppColors.primaryText,
//                                   size: 20.w,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),

//                         16.verticalSpace,

//                         // "Search a roommate" text
//                         Text(
//                           'Search a roommate',
//                           style: AppTextStyleSU.semiBold14(
//                             AppColors.textWhiteColor,
//                           ),
//                         ),

//                         24.verticalSpace,

//                         // Search suggestions - limited content
//                         // Expanded(child: _buildSearchSuggestions()),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/app_textfield.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class BlurSearchPage extends StatefulWidget {
  const BlurSearchPage({super.key});

  @override
  State<BlurSearchPage> createState() => _BlurSearchPageState();
}

class _BlurSearchPageState extends State<BlurSearchPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _closeSearch() async {
    await _animationController.reverse();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // Background blur + transparent overlay
          GestureDetector(
            // onTap: _closeSearch,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.transparent,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: Container(
                  color: const Color(0xCC001D3D).withOpacity(0.5), // #001D3D80
                ),
              ),
            ),
          ),

          // Slide animation content
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SlideTransition(
              position: _slideAnimation,
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Search bar with close icon
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              borderRadius: 39.r,
                              controller: _searchController,
                              focusNode: _focusNode,
                              borderColor: Colors.transparent,
                              focusedColor: Colors.transparent,
                              hintText:
                                  AppLocalizations.of(
                                    context,
                                  ).roommateSearchNamePhoneEmailHint,
                              hintStyle: AppTextStyleSU.regular14(
                                AppColors.lightText,
                              ),
                              prefixIcon: Padding(
                                padding: EdgeInsets.only(
                                  left: 16.w,
                                  top: 16.h,
                                  bottom: 16.h,
                                ),
                                child: SvgIcon(
                                  assetPath: ImagePath.searchIcon,
                                  height: 20.h,
                                  width: 20.w,
                                ),
                              ),
                            ),
                          ),
                          12.horizontalSpace,
                          GestureDetector(
                            onTap: _closeSearch,
                            child: Container(
                              width: 48.w,
                              height: 48.h,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.close,
                                color: AppColors.primaryText,
                                size: 20.w,
                              ),
                            ),
                          ),
                        ],
                      ),

                      16.verticalSpace,

                      Text(
                        AppLocalizations.of(context).roommateSearchARoommate,
                        style: AppTextStyleSU.semiBold14(
                          AppColors.textWhiteColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
