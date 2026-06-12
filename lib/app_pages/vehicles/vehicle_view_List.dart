import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/vehicles/cubit/vehicles_cubit.dart';
import 'package:revun/app_pages/vehicles/cubit/vehicles_state.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import '../../../common_widget/app_common_button.dart';
import '../../common_widget/app_loader.dart';

class VehicleListView extends StatefulWidget {
  const VehicleListView({super.key});

  @override
  State<VehicleListView> createState() => _VehicleListViewState();
}

class _VehicleListViewState extends State<VehicleListView> {
  List<int> selectedIndices = [];
  bool isSelectionMode = false;

  @override
  void initState() {
    super.initState();
    // Load existing vehicle data when page opens
    context.read<VehiclesCubit>().loadAllVehicleData();
  }

  void toggleSelection(int index) {
    setState(() {
      if (selectedIndices.contains(index)) {
        selectedIndices.remove(index);
      } else {
        selectedIndices.add(index);
      }
      isSelectionMode = selectedIndices.isNotEmpty;
    });
  }

  void clearSelection() {
    setState(() {
      selectedIndices.clear();
      isSelectionMode = false;
    });
  }

  void showDeleteConfirmation() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.2),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
          child: Center(
            child: Dialog(
              insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    8.verticalSpace,
                    Text(
                      AppLocalizations.of(context).vehiclesDeleteSelectedTitle,
                      style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                      textAlign: TextAlign.center,
                    ),
                    16.verticalSpace,
                    Text(
                      AppLocalizations.of(context).vehiclesDeleteSelectedMessage,
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 1.25,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    24.verticalSpace,
                    Row(
                      children: [
                        Expanded(
                          child: AppCommonButton(
                            height: 50,
                            text: AppLocalizations.of(context).vehiclesCancel,
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            fontStyle: AppTextStyleSU.regular18(
                              AppColors.primaryText,
                            ),
                            backgroundColor: AppColors.textWhiteColor,
                            borderColor: AppColors.textWhiteColor,
                            borderWidth: 1.5,
                          ),
                        ),
                        12.horizontalSpace,
                        Expanded(
                          child: AppCommonButton(
                            height: 50,
                            text: AppLocalizations.of(context).vehiclesDelete,
                            onPressed: () {
                              Navigator.pop(context);
                              deleteSelectedItems();
                            },
                            fontStyle: AppTextStyleSU.semiBold18(
                              AppColors.errorColor,
                            ),
                            backgroundColor: AppColors.textWhiteColor,
                            borderColor: AppColors.textWhiteColor,
                          ),
                        ),
                      ],
                    ),
                    8.verticalSpace,
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void deleteSelectedItems() {
    // Delete selected items from the cubit
    context.read<VehiclesCubit>().deleteSelectedVehicles(
      context,
      selectedIndices,
    );
    clearSelection();
  }

  String getVehicleDisplayName(Vehicle vehicle) {
    String makeName = vehicle.make?.title ?? 'Unknown Make';
    // String modelName = vehicle.model ?? 'Unknown Model';
    return '$makeName';
  }

  String getVehicleTypeLabel(Vehicle vehicle) {
    return vehicle.type?.title ?? 'Unknown Type';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.textWhiteColor,
      appBar: AppBar(
        surfaceTintColor: Colors.white,
        backgroundColor: AppColors.textWhiteColor,
        elevation: 0,
        leading:
            isSelectionMode
                ? IconButton(
                  icon: Icon(Icons.clear),
                  onPressed: () {
                    setState(() {
                      isSelectionMode = false;
                    });
                  },
                )
                : IconButton(
                  icon: SvgIcon(
                    assetPath: ImagePath.backThemeIcon,
                    height: 40.h,
                    width: 40.w,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
        title: Text(
          isSelectionMode
              ? ''
              : AppLocalizations.of(context).vehiclesTitle,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        centerTitle: isSelectionMode ? false : true,
        actions:
            isSelectionMode
                ? [
                  IconButton(
                    onPressed: () {
                      // showDeleteConfirmation();
                    },
                    // onPressed:
                    //     selectedIndices.isEmpty ? null : showDeleteConfirmation,
                    icon: Container(
                      height: 40,
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 10.h,
                      ),

                      child: Text(
                        '${selectedIndices.length} Selected',
                        style: AppTextStyleSU.semiBold16(
                          AppColors.primaryColor,
                        ),
                      ),
                    ),
                  ),
                  16.horizontalSpace,
                ]
                : [
                  Padding(
                    padding: const EdgeInsets.only(right: 24.0),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          isSelectionMode = true;
                        });
                      },
                      child: SizedBox(
                        height: 24.h,
                        width: 24.w,
                        child: SvgIcon(
                          assetPath: ImagePath.deleteIcon2,
                          height: 18.h,
                          width: 18.w,
                        ),
                      ),
                    ),
                  ),
                ],
      ),

      // appBar: AppBar(
      //   surfaceTintColor: Colors.white,
      //   backgroundColor: AppColors.textWhiteColor,
      //   elevation: 0,
      //   leading: IconButton(
      //     icon: Padding(
      //       padding: EdgeInsets.only(left: 4.0),
      //       child: SvgPicture.asset(
      //         isSelectionMode ? ImagePath.closecircleIcon : ImagePath.backThemeIcon,
      //         height: 40.h,
      //         width: 40.w,
      //       ),
      //     ),
      //     onPressed: () {
      //       if (isSelectionMode) {
      //         clearSelection();
      //       } else {
      //         Navigator.pop(context);
      //       }
      //     },
      //   ),
      //   title: Text(
      //     isSelectionMode
      //         ? '${selectedIndices.length} Vehicle${selectedIndices.length > 1 ? 's' : ''} Selected'
      //         : 'Vehicles',
      //     style: AppTextStyleSU.semiBold16(AppColors.primaryText),
      //   ),
      //   centerTitle: isSelectionMode ? false : true,
      //   actions: isSelectionMode
      //       ? [
      //     IconButton(
      //       onPressed: selectedIndices.isEmpty?null: showDeleteConfirmation,
      //       icon: Container(
      //         height: 40,
      //         padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      //         decoration: BoxDecoration(
      //           color: AppColors.primaryColor,
      //           borderRadius: BorderRadius.circular(20.r),
      //         ),
      //         child: Row(
      //           children: [
      //             Text(
      //               'Delete',
      //               style: AppTextStyleSU.semiBold14(AppColors.textWhiteColor),
      //             ),
      //             8.horizontalSpace,
      //             Icon(
      //               Icons.delete_outline,
      //               color: AppColors.textWhiteColor,
      //               size: 20.sp,
      //             ),
      //           ],
      //         ),
      //       ),
      //     ),
      //     16.horizontalSpace,
      //   ]
      //       : [
      //     Padding(
      //       padding: const EdgeInsets.only(right: 16.0),
      //       child: Container(
      //         height: 40,
      //         width: 40,
      //         decoration: BoxDecoration(
      //             color: Color(0xFFF6F7F8),
      //             shape: BoxShape.circle,
      //             border: Border.all(color: Color(0xFFF3F4F6), width: 2)),
      //         child: IconButton(
      //           onPressed: () {
      //             // Show delete icon to enter selection mode
      //             setState(() {
      //               isSelectionMode = true;
      //             });
      //           },
      //           padding: EdgeInsetsDirectional.all(0),
      //           icon: Icon(
      //             Icons.delete_outline,
      //             color: AppColors.primaryText,
      //             size: 24.sp,
      //           ),
      //         ),
      //       ),
      //     ),
      //   ],
      // ),
      body: BlocBuilder<VehiclesCubit, VehiclesState>(
        builder: (context, state) {
          final vehicleList = state.vehicles ?? [];

          if (state.isLoading == true) {
            return Center(child: AppLoader());
          }

          return Column(
            children: [
              Expanded(
                child:
                    vehicleList.isEmpty
                        ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            // children: [
                            //   Icon(
                            //     Icons.directions_car_outlined,
                            //     size: 64.sp,
                            //     color: AppColors.lightText,
                            //   ),
                            //   16.verticalSpace,
                            //   Text(
                            //     'No vehicles added yet',
                            //     style: AppTextStyleSU.medium16(AppColors.lightText),
                            //   ),
                            //   8.verticalSpace,
                            //   Text(
                            //     'Tap "Add Additional Vehicle" to get started',
                            //     style: AppTextStyleSU.regular14(AppColors.lightText),
                            //   ),
                            // ],
                          ),
                        )
                        : ListView.builder(
                          padding: EdgeInsets.all(16.w),
                          itemCount: vehicleList.length,
                          itemBuilder: (context, index) {
                            final vehicle = vehicleList[index];
                            final isSelected = selectedIndices.contains(index);

                            return Row(
                              children: [
                                Container(
                                  child:
                                      isSelectionMode
                                          ? Checkbox(
                                            value: isSelected,
                                            onChanged:
                                                (value) =>
                                                    toggleSelection(index),
                                            activeColor:
                                                AppColors.newPrimaryColor,
                                            side: BorderSide(
                                              color: AppColors.newPrimaryColor,
                                              width: 2,
                                            ),
                                            checkColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(2.r),
                                            ),
                                          )
                                          : null,
                                ),
                                Expanded(
                                  child: Container(
                                    margin: EdgeInsets.only(bottom: 12.h),
                                    // decoration: BoxDecoration(
                                    //   color: AppColors.textWhiteColor,
                                    //   borderRadius: BorderRadius.circular(24.r),
                                    //   border: Border.all(
                                    //     color: Color(0xFFF3F4F6),
                                    //     width: 1.5,
                                    //   ),
                                    // ),
                                    child: ListTile(
                                      contentPadding: EdgeInsets.only(
                                        left: 16.w,
                                        right: 16.h,
                                      ),
                                      title: Text(
                                        getVehicleDisplayName(vehicle),
                                        style: AppTextStyleSU.semiBold16(
                                          AppColors.primaryText,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            getVehicleTypeLabel(vehicle),
                                            style: AppTextStyleSU.regular14(
                                              AppColors.lightText,
                                            ),
                                          ),
                                        ],
                                      ),
                                      trailing:
                                          isSelectionMode
                                              ? null
                                              : Padding(
                                                padding: const EdgeInsets.only(
                                                  right: 8.0,
                                                ),
                                                child: Container(
                                                  height: 40,
                                                  width: 40,
                                                  child: Icon(
                                                    Icons.chevron_right,
                                                    color:
                                                        AppColors.primaryColor,
                                                    size: 30.sp,
                                                  ),
                                                ),
                                              ),
                                      onTap: () {
                                        if (isSelectionMode) {
                                          toggleSelection(index);
                                        } else {
                                          // Navigate to edit vehicle
                                          context
                                              .read<VehiclesCubit>()
                                              .editVehicle(vehicle, index);
                                          NavigationService.navigateTo(
                                            AppRoutes.vehiclesView,
                                          );
                                        }
                                      },
                                      onLongPress: () {
                                        if (!isSelectionMode) {
                                          setState(() {
                                            isSelectionMode = true;
                                            selectedIndices.add(index);
                                          });
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
              ),

              // Add Additional Vehicle Button
              isSelectionMode && selectedIndices.isEmpty
                  ? SizedBox.shrink()
                  : selectedIndices.isNotEmpty
                  ? Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 36.h,
                    ),
                    child: AppCommonButtonContainer(
                      height: 48.h,
                      width: 152.w,
                      onPressed: () {
                        showDeleteConfirmation();
                        // context.read<PetsCubit>().clearPetFormForNewEntry();
                        // NavigationService.navigateToReplacement(
                        //   AppRoutes.petsView,
                        // );
                      },
                      borderRadius: BorderRadius.circular(16.r),
                      text: AppLocalizations.of(context).vehiclesDeleteVehicle,
                      borderWidth: 1.5,
                      fontStyle: AppTextStyleSU.semiBold14(
                        AppColors.errorColor,
                      ),
                      borderColor: AppColors.errorColor,
                      textColor: AppColors.errorColor,
                      backgroundColor: AppColors.textWhiteColor,
                      prefixIcon: SvgIcon(
                        assetPath: ImagePath.deleteIcon2,

                        color: AppColors.errorColor,
                      ),
                    ),
                  )
                  : Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 32.h,
                    ),
                    child: AppCommonButtonContainer(
                      height: 40.h,
                      width: 186.w,
                      onPressed: () {
                        context.read<VehiclesCubit>().clearVehicleForm();
                        context.read<VehiclesCubit>().selectHaveVehicle(
                          HaveVehicle.yes,
                        );

                        NavigationService.navigateToReplacement(
                          AppRoutes.vehiclesView,
                        );
                      },
                      borderRadius: BorderRadius.circular(16.r),
                      text:
                          AppLocalizations.of(context).vehiclesAdditionalVehicle,
                      borderWidth: 1.5,
                      fontStyle: AppTextStyleSU.semiBold14(
                        AppColors.newPrimaryColor,
                      ),
                      borderColor: AppColors.newPrimaryColor,
                      textColor: AppColors.newPrimaryColor,
                      backgroundColor: AppColors.textWhiteColor,
                      prefixIcon: SvgIcon(
                        assetPath: ImagePath.additionalIcon,
                        height: 14.h,
                        width: 14.w,
                        color: AppColors.newPrimaryColor,
                      ),
                    ),
                  ),

              // Padding(
              //   padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 32.h),
              //   child: AppCommonButtonContainer(
              //     onPressed: () {
              //       // Clear any existing form data and navigate to vehicles view
              //       context.read<VehiclesCubit>().clearVehicleForm();

              //       NavigationService.navigateToReplacement(
              //         AppRoutes.vehiclesView,
              //       );
              //     },
              //     borderRadius: BorderRadius.circular(50.r),
              //     text: 'Add Additional Vehicle',
              //     width: 211.w,
              //     height: 32.h,
              //     borderWidth: 1.5,
              //     fontStyle: AppTextStyleSU.semiBold14(AppColors.primaryColor),
              //     borderColor: AppColors.primaryColor,
              //     textColor: AppColors.primaryColor,
              //     backgroundColor: AppColors.textWhiteColor,
              //     prefixIcon: Icon(
              //       Icons.add_circle_outline,
              //       color: AppColors.primaryColor,
              //       size: 20.sp,
              //     ),
              //   ),
              // ),
            ],
          );
        },
      ),
    );
  }
}
