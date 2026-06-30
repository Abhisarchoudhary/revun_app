import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/documents/pages/flexible_image_widget.dart';
import 'package:revun/app_pages/pets/cubit/pets_cubit.dart';
import 'package:revun/app_pages/pets/cubit/pets_state.dart';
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

class PetListView extends StatefulWidget {
  const PetListView({super.key});

  @override
  State<PetListView> createState() => _PetListViewState();
}

class _PetListViewState extends State<PetListView> {
  List<int> selectedIndices = [];
  bool isSelectionMode = false;

  @override
  void initState() {
    super.initState();
    // Load existing pet data when page opens
    context.read<PetsCubit>().loadAllPetData();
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
                      AppLocalizations.of(context).petsDeleteSelectedPetsTitle,
                      style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                      textAlign: TextAlign.center,
                    ),
                    24.verticalSpace,
                    Text(
                      AppLocalizations.of(
                        context,
                      ).petsDeleteSelectedPetsConfirm,
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                        textHeight: 1.25,
                      ),
                      // style: AppTextStyleSU.regular16(
                      //   Color(0xFF001D3D),
                      //   textHeight: 1.25,
                      // ),
                      textAlign: TextAlign.center,
                    ),
                    26.verticalSpace,
                    Row(
                      children: [
                        Expanded(
                          child: AppCommonButton(
                            height: 50,
                            text: AppLocalizations.of(context).petsCancel,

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
                            text: AppLocalizations.of(context).petsDelete,
                            backgroundColor: AppColors.textWhiteColor,
                            borderColor: AppColors.textWhiteColor,
                            onPressed: () {
                              Navigator.pop(context);
                              deleteSelectedItems();
                            },
                            fontStyle: AppTextStyleSU.semiBold18(
                              AppColors.errorColor,
                            ),
                            // backgroundColor: AppColors.primaryColor,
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
    context.read<PetsCubit>().deleteSelectedPets(context, selectedIndices);
    clearSelection();
  }

  String getPetDisplayName(Pet pet) {
    String petTypeName = pet.petBreed ?? 'Unknown Pet';
    // String breedName = pet.petBreed ?? '';

    return petTypeName;
  }

  String getPetDetails(Pet pet) {
    String petTypeName = pet.petType?.label ?? 'Unknown Pet';
    // String breedName = pet.petBreed ?? '';

    return petTypeName;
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
          isSelectionMode ? '' : AppLocalizations.of(context).petsTitle,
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
                        '${selectedIndices.length}${selectedIndices.length > 1 ? '' : ''} Selected',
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
      body: BlocBuilder<PetsCubit, PetsState>(
        builder: (context, state) {
          final petList = state.pets;

          if (state.isLoading == true) {
            return Center(child: AppLoader());
          }

          return Column(
            children: [
              Expanded(
                child:
                    petList.isEmpty
                        ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            // children: [
                            //   Icon(
                            //     Icons.pets_outlined,
                            //     size: 64.sp,
                            //     color: AppColors.lightText,
                            //   ),
                            //   16.verticalSpace,
                            //   Text(
                            //     'No pets added yet',
                            //     style: AppTextStyleSU.medium16(AppColors.lightText),
                            //   ),
                            //   8.verticalSpace,
                            //   Text(
                            //     'Tap "Add Additional Pet" to get started',
                            //     style: AppTextStyleSU.regular14(AppColors.lightText),
                            //   ),
                            // ],
                          ),
                        )
                        : ListView.builder(
                          padding: EdgeInsets.all(16.w),
                          itemCount: petList.length,
                          itemBuilder: (context, index) {
                            final pet = petList[index];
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
                                            checkColor: Colors.white,
                                            side: BorderSide(
                                              color:
                                                  AppColors
                                                      .newPrimaryColor, // 👈 unchecked border color
                                              width: 2,
                                            ),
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
                                      leading: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          32.r,
                                        ),
                                        child: SizedBox(
                                          height: 48.w,
                                          width: 48.w,
                                          child:
                                              pet.petPhotoPath != null &&
                                                      pet
                                                          .petPhotoPath!
                                                          .isNotEmpty
                                                  ? FlexibleImageWidget(
                                                    imagePath: pet.petPhotoPath,
                                                    fit: BoxFit.cover,
                                                    width: 48.w,
                                                    height: 48.w,
                                                  )
                                                  : Container(
                                                    color:
                                                        AppColors
                                                            .backButtonBGColor,
                                                    alignment: Alignment.center,
                                                    child: SvgIcon(
                                                      assetPath: ImagePath.pets,
                                                      height: 24.w,
                                                      width: 24.w,
                                                      color:
                                                          AppColors
                                                              .primaryColor,
                                                    ),
                                                  ),
                                        ),
                                      ),
                                      title: Text(
                                        getPetDisplayName(pet),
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
                                          if (getPetDetails(pet).isNotEmpty)
                                            Text(
                                              getPetDetails(pet),
                                              style: AppTextStyleSU.regular16(
                                                AppColors.subTextColor,
                                              ),
                                            ),
                                          // if (pet.petOtherType != null && pet.petOtherType!.isNotEmpty)
                                          //   Text(
                                          //     pet.petOtherType!,
                                          //     style: AppTextStyleSU.regular12(AppColors.lightText),
                                          //   ),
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
                                                  // decoration: BoxDecoration(
                                                  //   color: Color(0xFFF6F7F8),
                                                  //   shape: BoxShape.circle,
                                                  //   border: Border.all(
                                                  //     color: Color(0xFFF3F4F6),
                                                  //     width: 2,
                                                  //   ),
                                                  // ),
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
                                          // Navigate to edit pet
                                          context.read<PetsCubit>().editPet(
                                            pet,
                                            index,
                                          );
                                          NavigationService.navigateTo(
                                            AppRoutes.petsView,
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

              // Add Additional Pet Button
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
                      text: AppLocalizations.of(context).petsDeletePets,
                      borderWidth: 1.5,
                      fontStyle: AppTextStyleSU.semiBold14(
                        AppColors.errorTextColor,
                      ),
                      borderColor: AppColors.errorTextColor,
                      textColor: AppColors.errorTextColor,
                      backgroundColor: AppColors.textWhiteColor,
                      prefixIcon: SvgIcon(
                        assetPath: ImagePath.deleteIcon,
                        height: 20.h,
                        width: 20.w,
                        color: AppColors.errorTextColor,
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
                      width: 160.w,
                      onPressed: () async {
                        final cubit = context.read<PetsCubit>();
                        cubit.clearPetFormForNewEntry();
                        cubit.selectHavePets(HavePets.yes);
                        // Push (not replace) so that after saving the new pet
                        // (onNextStep pops twice) the user lands back on this
                        // list instead of overshooting to Account Details.
                        await NavigationService.navigateTo(AppRoutes.petsView);
                        // clearPetFormForNewEntry() wiped state.pets, and this
                        // list's initState only loads once. If the user backs
                        // out without saving, reload so the list reappears.
                        cubit.loadAllPetData();
                      },
                      borderRadius: BorderRadius.circular(16.r),
                      text: AppLocalizations.of(context).petsAdditionalPet,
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

              // selectedIndices.isNotEmpty
              //     ? SizedBox.shrink()
              //     : selectedIndices.length > 1
              //     ? Padding(
              //       padding: EdgeInsets.symmetric(
              //         horizontal: 16.w,
              //         vertical: 36.h,
              //       ),
              //       child: AppCommonButtonContainer(
              //         height: 48.h,
              //         width: 152.w,
              //         onPressed: () {
              //           // Clear any existing form data and navigate to pets view
              //           context.read<PetsCubit>().clearPetFormForNewEntry();

              //           NavigationService.navigateToReplacement(
              //             AppRoutes.petsView,
              //           );
              //         },
              //         borderRadius: BorderRadius.circular(16.r),
              //         text: 'Delete income',

              //         borderWidth: 1.5,
              //         fontStyle: AppTextStyleSU.semiBold14(
              //           AppColors.primaryColor,
              //         ),
              //         borderColor: AppColors.primaryColor,
              //         textColor: AppColors.primaryColor,
              //         backgroundColor: AppColors.textWhiteColor,
              //         prefixIcon: SvgIcon(
              //           assetPath: ImagePath.deleteIcon,
              //           height: 14.h,
              //           width: 14.w,
              //           color: AppColors.primaryColor,
              //         ),
              //       ),
              //     )
              //     : Padding(
              //       padding: EdgeInsets.symmetric(
              //         horizontal: 16.w,
              //         vertical: 32.h,
              //       ),
              //       child: AppCommonButtonContainer(
              //         height: 40.h,
              //         width: 160.w,
              //         onPressed: () {
              //           // Clear any existing form data and navigate to pets view
              //           context.read<PetsCubit>().clearPetFormForNewEntry();

              //           NavigationService.navigateToReplacement(
              //             AppRoutes.petsView,
              //           );
              //         },
              //         borderRadius: BorderRadius.circular(16.r),
              //         text: 'Additional Pet',

              //         borderWidth: 1.5,
              //         fontStyle: AppTextStyleSU.semiBold14(
              //           AppColors.primaryColor,
              //         ),
              //         borderColor: AppColors.primaryColor,
              //         textColor: AppColors.primaryColor,
              //         backgroundColor: AppColors.textWhiteColor,
              //         prefixIcon: SvgIcon(
              //           assetPath: ImagePath.additionalIcon,
              //           height: 14.h,
              //           width: 14.w,
              //         ),
              //       ),
              //     ),
            ],
          );
        },
      ),
    );
  }
}
