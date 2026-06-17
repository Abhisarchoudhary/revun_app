// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:revun/common_widget/app_common_button.dart';
// import 'package:revun/common_widget/common_appbar.dart';
// import 'package:revun/routes/app_pages.dart';
// import 'package:revun/theme/app_colors.dart';
// import 'package:revun/utils/app_textstyle_su.dart';

// import '../cubit/roommate_profile_cubit.dart';
// import '../cubit/roommate_profile_state.dart';

// class OccupantsDetailsPage extends StatefulWidget {
//   const OccupantsDetailsPage({super.key});

//   @override
//   State<OccupantsDetailsPage> createState() => _OccupantsDetailsPageState();
// }

// class _OccupantsDetailsPageState extends State<OccupantsDetailsPage> {
//   int _numberOfOccupants = 1;
//   final List<OccupantInfo> _occupants = [];

//   @override
//   void initState() {
//     super.initState();
//     // Initialize with current user as first occupant
//     _occupants.add(
//       OccupantInfo(
//         name: "John D.",
//         profileImage: "assets/temp_images/profile_placeholder.png",
//         isVerified: true,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: CommonAppbar(title: "Occupants details"),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.symmetric(horizontal: 16.w),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             24.verticalSpace,

//             // Number of occupants section
//             _buildNumberOfOccupantsSection(),

//             32.verticalSpace,

//             // Occupants list section
//             _buildOccupantsSection(),

//             100.verticalSpace, // Space for bottom button
//           ],
//         ),
//       ),
//       bottomNavigationBar: _buildBottomNavigationBar(),
//     );
//   }

//   Widget _buildNumberOfOccupantsSection() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           "Number of occupants",
//           style: AppTextStyleSU.semiBold18(AppColors.primaryText),
//         ),

//         8.verticalSpace,

//         Text(
//           "Please enter how many people, including yourself, will be living with you as family.",
//           style: AppTextStyleSU.regular14(AppColors.lightText),
//         ),

//         16.verticalSpace,

//         // Occupant counter
//         Container(
//           height: 56.h,
//           decoration: BoxDecoration(
//             border: Border.all(color: AppColors.lightGrayBorderColor, width: 1),
//             borderRadius: BorderRadius.circular(8.r),
//           ),
//           child: Row(
//             children: [
//               // Minus button
//               GestureDetector(
//                 onTap: _numberOfOccupants > 1 ? _decrementOccupants : null,
//                 child: Container(
//                   width: 40.w,
//                   height: 40.w,
//                   margin: EdgeInsets.all(8.w),
//                   decoration: BoxDecoration(
//                     color:
//                         _numberOfOccupants > 1
//                             ? AppColors.primaryColor
//                             : AppColors.lightGrayBorderColor,
//                     shape: BoxShape.circle,
//                   ),
//                   child: Icon(Icons.remove, color: Colors.white, size: 20.w),
//                 ),
//               ),

//               // Counter display
//               Expanded(
//                 child: Center(
//                   child: Text(
//                     _numberOfOccupants.toString().padLeft(2, '0'),
//                     style: AppTextStyleSU.semiBold18(AppColors.primaryText),
//                   ),
//                 ),
//               ),

//               // Plus button
//               GestureDetector(
//                 onTap: _incrementOccupants,
//                 child: Container(
//                   width: 40.w,
//                   height: 40.w,
//                   margin: EdgeInsets.all(8.w),
//                   decoration: BoxDecoration(
//                     color: AppColors.primaryColor,
//                     shape: BoxShape.circle,
//                   ),
//                   child: Icon(Icons.add, color: Colors.white, size: 20.w),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildOccupantsSection() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           "Occupants",
//           style: AppTextStyleSU.semiBold18(AppColors.primaryText),
//         ),

//         16.verticalSpace,

//         // Occupants list
//         ...List.generate(_occupants.length, (index) {
//           return Padding(
//             padding: EdgeInsets.only(bottom: 16.h),
//             child: _buildOccupantCard(_occupants[index], index),
//           );
//         }),

//         // Add new occupant button
//         if (_occupants.length < _numberOfOccupants) _buildAddOccupantButton(),
//       ],
//     );
//   }

//   Widget _buildOccupantCard(OccupantInfo occupant, int index) {
//     return Container(
//       padding: EdgeInsets.all(16.w),
//       decoration: BoxDecoration(
//         border: Border.all(color: AppColors.lightGrayBorderColor, width: 1),
//         borderRadius: BorderRadius.circular(8.r),
//       ),
//       child: Row(
//         children: [
//           // Profile image with verification badge
//           Stack(
//             children: [
//               Container(
//                 width: 60.w,
//                 height: 60.w,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   image: DecorationImage(
//                     image: AssetImage(occupant.profileImage),
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//               ),
//               if (occupant.isVerified)
//                 Positioned(
//                   bottom: 0,
//                   right: 0,
//                   child: Container(
//                     width: 20.w,
//                     height: 20.w,
//                     decoration: BoxDecoration(
//                       color: Colors.green,
//                       shape: BoxShape.circle,
//                       border: Border.all(color: Colors.white, width: 2),
//                     ),
//                     child: Icon(Icons.check, color: Colors.white, size: 12.w),
//                   ),
//                 ),
//             ],
//           ),

//           16.horizontalSpace,

//           // Name
//           Expanded(
//             child: Text(
//               occupant.name,
//               style: AppTextStyleSU.regular16(AppColors.primaryText),
//             ),
//           ),

//           // Edit button
//           GestureDetector(
//             onTap: () => _editOccupant(index),
//             child: Container(
//               padding: EdgeInsets.all(8.w),
//               decoration: BoxDecoration(
//                 color: AppColors.lightGrayBorderColor.withOpacity(0.3),
//                 borderRadius: BorderRadius.circular(6.r),
//               ),
//               child: Icon(Icons.edit, color: AppColors.primaryText, size: 16.w),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildAddOccupantButton() {
//     return GestureDetector(
//       onTap: _addNewOccupant,
//       child: Container(
//         padding: EdgeInsets.all(16.w),
//         decoration: BoxDecoration(
//           border: Border.all(
//             color: AppColors.primaryColor,
//             width: 1,
//             style: BorderStyle.solid,
//           ),
//           borderRadius: BorderRadius.circular(8.r),
//         ),
//         child: Row(
//           children: [
//             Container(
//               width: 60.w,
//               height: 60.w,
//               decoration: BoxDecoration(
//                 color: AppColors.primaryColor.withOpacity(0.1),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(Icons.add, color: AppColors.primaryColor, size: 24.w),
//             ),

//             16.horizontalSpace,

//             Text(
//               "Add occupant",
//               style: AppTextStyleSU.regular16(AppColors.primaryColor),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildBottomNavigationBar() {
//     return BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
//       builder: (context, state) {
//         final isValid =
//             _occupants.length == _numberOfOccupants &&
//             _occupants.every((occupant) => occupant.name.isNotEmpty);

//         return Padding(
//           padding: EdgeInsets.all(16.w),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               AppCommonButton(
//                 height: 50.h,
//                 width: double.infinity,
//                 text: 'Save & Next',
//                 onPressed:
//                     isValid
//                         ? () {
//                           // Navigate to next page
//                           Navigator.of(
//                             context,
//                           ).pushNamed(AppRoutes.uploadPictureView);
//                         }
//                         : () {},
//                 borderColor:
//                     isValid
//                         ? AppColors.primaryColor
//                         : AppColors.lightGrayBorderColor,
//                 backgroundColor:
//                     isValid
//                         ? AppColors.primaryColor
//                         : AppColors.lightGrayBorderColor,
//               ),

//               16.verticalSpace,

//               // Progress indicator
//               Row(
//                 children: [
//                   Container(
//                     height: 4.h,
//                     width: 40.w,
//                     decoration: BoxDecoration(
//                       color: AppColors.primaryColor,
//                       borderRadius: BorderRadius.circular(2.r),
//                     ),
//                   ),
//                   8.horizontalSpace,
//                   Container(
//                     height: 4.h,
//                     width: 40.w,
//                     decoration: BoxDecoration(
//                       color: AppColors.lightGrayBorderColor,
//                       borderRadius: BorderRadius.circular(2.r),
//                     ),
//                   ),
//                   8.horizontalSpace,
//                   Container(
//                     height: 4.h,
//                     width: 40.w,
//                     decoration: BoxDecoration(
//                       color: AppColors.lightGrayBorderColor,
//                       borderRadius: BorderRadius.circular(2.r),
//                     ),
//                   ),
//                   8.horizontalSpace,
//                   Container(
//                     height: 4.h,
//                     width: 40.w,
//                     decoration: BoxDecoration(
//                       color: AppColors.lightGrayBorderColor,
//                       borderRadius: BorderRadius.circular(2.r),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   void _incrementOccupants() {
//     setState(() {
//       _numberOfOccupants++;
//     });
//   }

//   void _decrementOccupants() {
//     if (_numberOfOccupants > 1) {
//       setState(() {
//         _numberOfOccupants--;
//         // Remove excess occupants if any
//         if (_occupants.length > _numberOfOccupants) {
//           _occupants.removeLast();
//         }
//       });
//     }
//   }

//   void _addNewOccupant() {
//     if (_occupants.length < _numberOfOccupants) {
//       setState(() {
//         _occupants.add(
//           OccupantInfo(
//             name: "New Occupant",
//             profileImage: "assets/temp_images/profile_placeholder.png",
//             isVerified: false,
//           ),
//         );
//       });
//     }
//   }

//   void _editOccupant(int index) {
//     // Navigate to edit occupant page or show dialog
//     showDialog(
//       context: context,
//       builder:
//           (context) => AlertDialog(
//             title: Text("Edit Occupant"),
//             content: TextField(
//               controller: TextEditingController(text: _occupants[index].name),
//               onChanged: (value) {
//                 setState(() {
//                   _occupants[index] = _occupants[index].copyWith(name: value);
//                 });
//               },
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: Text("Cancel"),
//               ),
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: Text("Save"),
//               ),
//             ],
//           ),
//     );
//   }
// }

// class OccupantInfo {
//   final String name;
//   final String profileImage;
//   final bool isVerified;

//   OccupantInfo({
//     required this.name,
//     required this.profileImage,
//     required this.isVerified,
//   });

//   OccupantInfo copyWith({
//     String? name,
//     String? profileImage,
//     bool? isVerified,
//   }) {
//     return OccupantInfo(
//       name: name ?? this.name,
//       profileImage: profileImage ?? this.profileImage,
//       isVerified: isVerified ?? this.isVerified,
//     );
//   }
// }
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/api/api_service/account_details.dart';
import 'package:revun/app_pages/auth/cubit/auth_cubit.dart';
import 'package:revun/app_pages/offer_to_lease/cubit/reserve_cubit.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_dialog_loader.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/app_loader.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/loading_indicator.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:revun/api/api_service/property_services.dart';
import 'package:revun/models/occupants_list_model.dart';

import '../../../utils/svg_icon.dart';

class OccupantsDetailsPage extends StatefulWidget {
  /// The reserve / stay this occupant just accepted into (`tenant_stay_id`).
  final String? reserveId;

  /// The tenant the details belong to — the logged-in occupant who accepted.
  final String? tenantId;

  const OccupantsDetailsPage({super.key, this.reserveId, this.tenantId});

  static Route<dynamic> route({String? reserveId, String? tenantId}) =>
      MaterialPageRoute(
        builder: (_) =>
            OccupantsDetailsPage(reserveId: reserveId, tenantId: tenantId),
      );

  @override
  State<OccupantsDetailsPage> createState() => _InviteTenantViewState();
}

class _InviteTenantViewState extends State<OccupantsDetailsPage> {
  bool isLoading = true;
  List<OccupantData> apiOccupants = [];
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchOccupants();
    // Fetch the logged-in user's account information on page load.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchAccountInformation();
    });
  }

  Future<void> _fetchAccountInformation() async {
    final tenantId = context.read<AuthCubit>().state.userData?.id;
    AppDialogLoader.show();
    await AccountDetailsService.getAccountInformation(tenantId: tenantId);
    await AppDialogLoader.hide();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Check if any occupants were completed when returning to this page
    _checkCompletedOccupants();
  }

  Future<void> _fetchOccupants() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await PropertyServices.getOccupantsList();
      if (response != null && response.success) {
        setState(() {
          apiOccupants = response.data;
          isLoading = false;
          // Update the occupants list to include API data + new additions
          _updateOccupantsList();
        });
      } else {
        setState(() {
          errorMessage = response?.message ?? 'Failed to fetch occupants';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching occupants: $e';
        isLoading = false;
      });
    }
  }

  final List<Map<String, String>> userData = [
    {"image": "assets/my_stays/profile1.png", "name": "John D."},
  ];
  int numberOfOccupants = 1;
  List<Map<String, dynamic>> occupants = [
    {
      "name": "John D.",
      "imagePath": "assets/my_stays/profile1.png",
      "isCompleted": true,
    },
  ];

  // Get total count (John D. + API data + new additions)
  int get totalOccupantsCount =>
      1 + apiOccupants.length + (numberOfOccupants - 1);

  // Get only the new additions count (excluding John D. and API data)
  int get newOccupantsCount => numberOfOccupants - 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).occupantsDetailsTitle,
        actions: [
          IconButton(
            onPressed: _fetchOccupants,
            icon: Icon(Icons.refresh, color: AppColors.primaryColor),
          ),
        ],
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: InkWell(
            onTap: () async {
              NavigationService.goBack();
            },
            borderRadius: BorderRadius.circular(50),
            child: SizedBox(
              height: 40.h,
              width: 40.w,
              child: Center(
                child: SvgIcon(
                  assetPath: ImagePath.backThemeIcon,
                  height: 40.h,
                  width: 40.w,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  24.verticalSpace,

                  // Number of occupants section
                  _buildNumberOfOccupantsSection(),

                  32.verticalSpace,

                  // Occupants section
                  _buildOccupantsSection(),

                  32.verticalSpace,

                  // Add Matched roommates section
                ],
              ),
            ),
          ),

          // Bottom section with button and progress indicator
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildNumberOfOccupantsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).occupantsDetailsNumberOfOccupants,
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        ),
        16.verticalSpace,
        Text(
          AppLocalizations.of(context).occupantsDetailsNumberHint,
          style: AppTextStyleSU.regular16(
            AppColors.primaryText,
            textHeight: 20 / 16,
          ),
        ),
      ],
    );
  }

  Widget _buildOccupantCounter() {
    return Container(
      height: 48.h,
      width: 172.w,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.outlineBorderColor),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          children: [
            // Minus button
            GestureDetector(
              onTap: () async {
                // Only allow decreasing if we have more than 1 new occupant (API data cannot be deleted)
                if (newOccupantsCount > 0) {
                  setState(() {
                    numberOfOccupants--;
                    _updateOccupantsList();
                  });
                }
              },
              child: SvgIcon(
                assetPath: ImagePath.minusIcon,
                height: 24.h,
                width: 24.w,
                color: newOccupantsCount > 0 ? null : AppColors.lightText,
              ),
              // child: Container(
              //   height: 32.h,
              //   width: 32.w,
              //   decoration: BoxDecoration(
              //     color: Colors.white,
              //     shape: BoxShape.circle,
              //     boxShadow: [
              //       BoxShadow(
              //         color: Colors.black.withOpacity(0.1),
              //         blurRadius: 4,
              //         offset: const Offset(0, 2),
              //       ),
              //     ],
              //   ),
              //   child: Icon(
              //     Icons.remove,
              //     color:
              //         numberOfOccupants > 1
              //             ? AppColors.primaryText
              //             : AppColors.lightText,
              //     size: 16,
              //   ),
              // ),
            ),

            // Number display
            Expanded(
              child: Center(
                child: Text(
                  totalOccupantsCount.toString().padLeft(2, '0'),
                  style: AppTextStyleSU.regular14(AppColors.primaryText),
                ),
              ),
            ),

            // Plus button
            GestureDetector(
              onTap: () async {
                setState(() {
                  numberOfOccupants++;
                  _updateOccupantsList();
                });
              },
              child: SvgIcon(
                assetPath: ImagePath.plusIcon,
                height: 24.h,
                width: 24.w,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOccupantsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(context).occupantsDetailsOccupants,
              style: AppTextStyleSU.semiBold18(AppColors.primaryText),
            ),
            _buildOccupantCounter(),
          ],
        ),

        16.verticalSpace,

        // Show loading state
        if (isLoading)
          const Center(child: AppLoader())
        // Show error state
        else if (errorMessage != null)
          Center(
            child: Column(
              children: [
                Text(
                  errorMessage!,
                  style: AppTextStyleSU.regular14(AppColors.errorColor),
                  textAlign: TextAlign.center,
                ),
                16.verticalSpace,
                ElevatedButton(
                  onPressed: _fetchOccupants,
                  child: Text(AppLocalizations.of(context).retry),
                ),
              ],
            ),
          )
        // Show API data + new additions
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 16.w,
              mainAxisSpacing: 16.h,
              childAspectRatio: 0.8,
            ),
            itemCount: totalOccupantsCount,
            itemBuilder: (context, index) {
              // Show John D. first (index 0)
              if (index == 0) {
                return _buildJohnDCard();
              }
              // Then show API occupants (index 1 to apiOccupants.length)
              else if (index <= apiOccupants.length) {
                final apiIndex = index - 1;
                final occupant = apiOccupants[apiIndex];
                return _buildApiOccupantCard(occupant, apiIndex, () async {
                  if (!context.mounted) return;
                  Navigator.of(context)
                      .pushNamed(
                        AppRoutes.occupantsInformationView,
                        arguments: {
                          'occupantData': occupant,
                          'isEditMode': true,
                          'occupantIndex': apiIndex,
                        },
                      )
                      .then((value) {
                        setState(() {
                          _fetchOccupants();
                        });
                      });
                });
              }
              // Then show new additions
              else {
                final localIndex = index - 1 - apiOccupants.length;
                final occupant = occupants[localIndex];
                return _buildOccupantCard(occupant, localIndex, () {
                  Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.occupantsInformationView).then((value) {
                    setState(() {
                      _fetchOccupants();
                    });
                  });
                });
              }
            },
          ),
      ],
    );
  }

  Widget _buildJohnDCard() {
    return GestureDetector(
      onTap: () {
        // John D. is static, no action needed
        print('Tapped on John D. (static)');
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Profile image
          Stack(
            children: [
              Container(
                height: 108.h,
                width: 108.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.lightText.withOpacity(0.1),
                ),
                child: ClipOval(
                  child: Image.asset(
                    "assets/my_stays/profile1.png",
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                bottom: 5,
                right: 5,
                child: SvgIcon(
                  assetPath: ImagePath.verifiedGreenIcon,
                  height: 24.h,
                  width: 24.w,
                ),
              ),
            ],
          ),
          8.verticalSpace,
          // Name
          Text(
            "John D.",
            style: AppTextStyleSU.regular14(AppColors.primaryText),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildApiOccupantCard(
    OccupantData occupant,
    int index,
    Function() onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Profile image
          Stack(
            children: [
              SizedBox(
                height: 108.h,
                width: 108.w,

                child: SvgIcon(assetPath: ImagePath.addDetails),
              ),

              Positioned(
                bottom: 5,
                right: 5,
                child: SvgIcon(
                  assetPath: ImagePath.verifiedGreenIcon,
                  height: 24.h,
                  width: 24.w,
                ),
              ),
            ],
          ),

          8.verticalSpace,

          // Name
          Text(
            occupant.firstName,
            style: AppTextStyleSU.regular14(AppColors.primaryText),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildOccupantCard(
    Map<String, dynamic> occupant,
    int index,
    Function() onTap,
  ) {
    final bool isAddDetails = occupant["name"] == "Add details";

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Profile image
          Stack(
            children: [
              Container(
                height: 108.h,
                width: 108.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      occupant["imagePath"] != null
                          ? null
                          : AppColors.lightText.withOpacity(0.1),
                ),
                child:
                    occupant["imagePath"] != null
                        ? ClipOval(
                          child: Image.asset(
                            occupant["imagePath"],
                            fit: BoxFit.cover,
                          ),
                        )
                        : SvgIcon(assetPath: ImagePath.addDetails),
              ),

              // Status badge
              if (occupant["isCompleted"])
                Positioned(
                  bottom: 5,
                  right: 5,
                  child: SvgIcon(
                    assetPath: ImagePath.verifiedGreenIcon,
                    height: 24.h,
                    width: 24.w,
                  ),
                )
              else
                Positioned(
                  bottom: 5,
                  right: 5,
                  child: SizedBox(
                    height: 24.h,
                    width: 24.w,
                    child: SvgIcon(
                      assetPath: ImagePath.edit,
                      height: 24.h,
                      width: 24.w,
                    ),
                  ),
                ),
            ],
          ),

          8.verticalSpace,

          // Name
          Text(
            occupant["name"],
            style: AppTextStyleSU.regular14(AppColors.primaryText),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSection() {
    return Container(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          16.verticalSpace,

          // Confirm & Next button
          AppCommonButton(
            height: 50.h,
            width: double.infinity,
            isDisabled: apiOccupants.length <= 1,
            text: AppLocalizations.of(context).occupantsDetailsSaveAndNext,
            onPressed: () async {
              // Submit the accumulated offer to /my-stays/reserve.
              AppDialogLoader.show();
              final success = await context.read<ReserveCubit>().submit();
              await AppDialogLoader.hide();

              if (success) {
                NavigationService.navigateTo(AppRoutes.uploadPictureView);
              }
            },
          ),
          16.verticalSpace,

          // Progress indicator
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: PercentageStepIndicator(
              currentStep: 1,
              totalSteps: 5,
              percentageCompleted: 50,
            ),
          ),
        ],
      ),
    );
  }

  void _updateOccupantsList() {
    occupants.clear();

    // Only manage new additions (excluding John D. and API data)
    // John D. is always shown first, then API data, then new additions
    for (int i = 1; i < numberOfOccupants; i++) {
      occupants.add({
        "name": "Add details",
        "imagePath": null,
        "isCompleted": false,
      });
    }
  }

  // Check if any occupants were completed when returning to this page
  Future<void> _checkCompletedOccupants() async {
    final prefs = await SharedPreferences.getInstance();
    final completedOccupantIndex = prefs.getInt("completedOccupantIndex");
    final isDetailsCompleted =
        prefs.getBool("occupantDetailsCompleted") ?? false;

    if (completedOccupantIndex != null &&
        completedOccupantIndex >= 0 &&
        completedOccupantIndex < occupants.length &&
        isDetailsCompleted) {
      setState(() {
        occupants[completedOccupantIndex] = {
          "name": "Occupant ${completedOccupantIndex + 1}",
          "imagePath": "assets/my_stays/profile1.png",
          "isCompleted": true,
        };
      });

      // Clear the stored flags
      await prefs.remove("completedOccupantIndex");
      await prefs.remove("occupantDetailsCompleted");
    }
  }
}
