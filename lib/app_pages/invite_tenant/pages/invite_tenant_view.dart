import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/invite_tenant/pages/invite_tenant_info.dart';
import 'package:rypm_app/app_pages/your_tour/cubit/your_tour_cubit.dart';
import 'package:rypm_app/app_pages/your_tour/widgets/confirm_tour_dialog_widget.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../utils/svg_icon.dart';

class InviteTenantView extends StatefulWidget {
  final bool shouldShowBottomSheet;

  const InviteTenantView({super.key, required this.shouldShowBottomSheet});

  @override
  State<InviteTenantView> createState() => _InviteTenantViewState();
}

class _InviteTenantViewState extends State<InviteTenantView> {
  bool isAddedDetails = false;
  @override
  void initState() {
    super.initState();
    _loadAddedDetailsStatus();
  }

  // Load the isAddedDetails status from SharedPreferences
  Future<void> _loadAddedDetailsStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final status = prefs.getBool("isAddedDetails") ?? false;
    setState(() {
      isAddedDetails = status;
    });
  }

  Future<void> openBottomSheet() async {
    // Use the parameter instead of SharedPreferences
    if (widget.shouldShowBottomSheet) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder:
              (context) => BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: const InviteTenantInfo(),
                ),
              ),
        ),
      );
    }
  }

  final List<Map<String, String>> userData = [
    {"image": "assets/my_stays/profile1.png", "name": "John D"},
  ];
  int numberOfOccupants = 1;
  List<Map<String, dynamic>> occupants = [
    {
      "name": "John D",
      "imagePath": "assets/my_stays/profile1.png",
      "isCompleted": true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: "Occupants details",
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: InkWell(
            onTap: () async {
              NavigationService.goBack;
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool("isAddedDetails", false);
              setState(() {
                isAddedDetails = false;
              });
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
        RichText(
            text: TextSpan(
              text: "Number of ",
              style: AppTextStyleSU.semiBold24(AppColors.primaryText),
              children: [
                TextSpan(
                  text: "occupants",
                  style: AppTextStyleSU.semiBold24(AppColors.blueSegment),
                )
              ]
            ),
        ),
        8.verticalSpace,
        Text(
          "Please enter how many people, including yourself, will be living in this unit full-time.",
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
                if (numberOfOccupants > 1) {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool("isAddedDetails", false);
                  setState(() {
                    numberOfOccupants--;
                    _updateOccupantsList();
                    isAddedDetails = false;
                  });
                }
              },
              child: SvgIcon(
                assetPath: numberOfOccupants <= 1 ? ImagePath.disabledMinusIcon : ImagePath.minusIcon,
                height: 32.h,
                width: 32.w,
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
                  numberOfOccupants.toString().padLeft(2, '0'),
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
              ),
            ),

            // Plus button
            GestureDetector(
              onTap: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool("isAddedDetails", false);
                setState(() {
                  numberOfOccupants++;
                  _updateOccupantsList();
                  isAddedDetails = false;
                });
              },
              child: SvgIcon(
                assetPath: ImagePath.plusIcon,
                height: 32.h,
                width: 32.w,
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
              "Occupants",
              style: AppTextStyleSU.semiBold18(AppColors.primaryText),
            ),
            _buildOccupantCounter(),
          ],
        ),

        16.verticalSpace,
        // Grid layout for occupant cards
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 16.w,
            mainAxisSpacing: 16.h,
            childAspectRatio: 0.8,
          ),
          itemCount: occupants.length,
          itemBuilder: (context, index) {
            final occupant = occupants[index];
            return _buildOccupantCard(occupant, index);
          },
        ),
      ],
    );
  }

  Widget _buildOccupantCard(Map<String, dynamic> occupant, int index) {
    final bool isAddDetails = occupant["name"] == "Add details";

    return GestureDetector(
      onTap: () {
        if (isAddDetails) {
          // NavigationService.navigateTo(AppRoutes.addOccupantsView).then((
          //   value,
          // ) async {
          //   final prefs = await SharedPreferences.getInstance();
          //   await prefs.setBool("isAddedDetails", true);
          //   setState(() {
          //     isAddedDetails = true;
          //   });
          // });
          NavigationService.navigateTo(AppRoutes.inviteOptionPage).then((
            value,
          ) async {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setBool("isAddedDetails", true);
            setState(() {
              isAddedDetails = true;
            });
          });
        }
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
                    assetPath: ImagePath.verifiedBlueIcon,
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

  Widget _buildAddMatchedRoommatesSection() {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("This feature is under development."),
            duration: Duration(seconds: 2),
          ),
        );
      },
      child: Container(
        // height: 72,
        padding: EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Color(0xFFF3F4F6)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // 8.horizontalSpace,
            Image.asset(ImagePath.findRoommate, height: 70.h, width: 114.w,fit: BoxFit.cover,),
            Expanded(
              child: Center(
                child: Text(
                  "Add matched roommates",
                  textAlign: TextAlign.center,
                  style: AppTextStyleSU.semiBold16(
                    AppColors.primaryText,
                    textHeight: 1.6,
                  ),
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16),
            8.horizontalSpace,
            // IconButton(
            //   onPressed: () {
            //     ScaffoldMessenger.of(context).showSnackBar(
            //       SnackBar(
            //         content: Text("This feature is under development."),
            //         duration: Duration(seconds: 2),
            //       ),
            //     );
            //   },
            //   icon: const Icon(Icons.arrow_forward_ios, size: 16),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSection() {
    return Container(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          _buildAddMatchedRoommatesSection(),

          24.verticalSpace,
          // Confirm & Next button
          AppCommonButton(
            height: 50.h,
            width: double.infinity,
            // isDisabled: numberOfOccupants <= 1 || !isAddedDetails,
            text: "Continue",
            onPressed: () async {
              // if(!isUserFaceVerified) {
              //   // context.read<YourTourCubit>().updateTourDetail(tour);
              //   await showDialog(
              //   context: NavigationService.context,
              //   builder: (context) => ConfirmTourDialogWidget(),
              //   );
              //   return;
              // }
              NavigationService.navigateTo(AppRoutes.termsAndConditionView);
              // NavigationService.navigateTo(AppRoutes.offerToLeaseView);
            },
          ),

          16.verticalSpace,

          // Progress indicator
          Row(
            children: List.generate(5, (index) {
              return Expanded(
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 4.w),
                  height: 4.h,
                  decoration: BoxDecoration(
                    color:
                        index < 3
                            ? AppColors.primaryColor
                            : AppColors.lightText.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              );
            }),
          ),
          8.verticalSpace,
        ],
      ),
    );
  }

  void _updateOccupantsList() {
    occupants.clear();

    // Always add John D. as the first occupant
    occupants.add({
      "name": "John D",
      "imagePath": "assets/my_stays/profile1.png",
      "isCompleted": true,
    });

    // Add remaining occupants as "Add details"
    for (int i = 1; i < numberOfOccupants; i++) {
      occupants.add({
        "name": "Add details",
        "imagePath": null,
        "isCompleted": false,
      });
    }
  }
}
