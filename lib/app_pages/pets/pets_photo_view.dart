import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/app_pages/documents/pages/flexible_image_widget.dart';
import 'package:revun/app_pages/pets/cubit/pets_cubit.dart';
import 'package:revun/app_pages/pets/cubit/pets_state.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/custom_confirmation_dialog.dart';
import 'package:revun/common_widget/loading_indicator.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/storage.dart';
import 'package:revun/utils/svg_icon.dart';

class PetsPhotoView extends StatefulWidget {
  const PetsPhotoView({super.key});

  @override
  State<PetsPhotoView> createState() => _PetsPhotoViewState();
}

class _PetsPhotoViewState extends State<PetsPhotoView> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (image != null && mounted) {
      context.read<PetsCubit>().updatePetPhoto(image.path);
    }
  }

  Future<void> _downloadPhoto(String path) async {
    final success = await DeviceStorage.saveDocumentToGallery(path);
    if (!mounted) return;
    ShowAppMessage.showToast(
      success
          ? AppLocalizations.of(context).petsImageSavedToGallery
          : AppLocalizations.of(context).petsFailedToSaveImage,
      type: success ? ToastType.success : ToastType.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.textWhiteColor,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).petsTitle,
        leading: InkWell(
          onTap: () => Navigator.of(context).pop(),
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
      body: BlocBuilder<PetsCubit, PetsState>(
        builder: (context, state) {
          final bool isDogOrCat =
              state.petType == PetType.dog || state.petType == PetType.cat;

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  children: [
                    24.verticalSpace,

                    // Gender dropdown — only for dog/cat
                    if (isDogOrCat) ...[
                      Text(
                        AppLocalizations.of(context).petsGenderLabel,
                        style: AppTextStyleSU.regular16(
                          AppColors.subTextColor2,
                        ),
                      ),
                      8.verticalSpace,
                      Builder(
                        builder: (context) {
                          var border = OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.r),
                            borderSide: BorderSide(
                              color:
                                  state.petGenderError?.isError == true
                                      ? AppColors.errorColor
                                      : AppColors.backButtonBorderColor,
                              width: 1.5,
                            ),
                          );
                          return DropdownButtonFormField2<PetGender>(
                            isExpanded: true,
                            value: state.petGender,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 16,
                              ),
                              border: border,
                              enabledBorder: border,
                              focusedBorder: border,
                              errorBorder: border,
                              focusedErrorBorder: border,
                            ),
                            hint: Text(
                              AppLocalizations.of(context).petsSelectHint,
                              style: AppTextStyleSU.regular18(
                                AppColors.lightText,
                              ),
                            ),
                            selectedItemBuilder: (context) {
                              return PetGender.values.map((item) {
                                return Text(
                                  item.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyleSU.regular18(
                                    AppColors.primaryColor,
                                  ),
                                );
                              }).toList();
                            },
                            items:
                                PetGender.values
                                    .map(
                                      (item) => DropdownMenuItem<PetGender>(
                                        value: item,
                                        child: Text(
                                          item.label,
                                          style: AppTextStyleSU.regular16(
                                            AppColors.primaryText,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                            onChanged: (value) {
                              context.read<PetsCubit>().selectPetGender(value);
                            },
                            buttonStyleData: const ButtonStyleData(
                              padding: EdgeInsets.only(right: 8),
                            ),
                            iconStyleData: const IconStyleData(
                              icon: Icon(
                                Icons.keyboard_arrow_down,
                                color: AppColors.primaryColor,
                              ),
                              iconSize: 24,
                            ),
                            dropdownStyleData: DropdownStyleData(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            menuItemStyleData: const MenuItemStyleData(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                            ),
                          );
                        },
                      ),
                      24.verticalSpace,

                      // Neutered dropdown — only for dog/cat
                      Text(
                        AppLocalizations.of(context).petsNeuteredLabel,
                        style: AppTextStyleSU.regular16(
                          AppColors.subTextColor2,
                        ),
                      ),
                      8.verticalSpace,
                      Builder(
                        builder: (context) {
                          var border = OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.r),
                            borderSide: BorderSide(
                              color:
                                  state.petNurturingError?.isError == true
                                      ? AppColors.errorColor
                                      : AppColors.backButtonBorderColor,
                              width: 1.5,
                            ),
                          );
                          return DropdownButtonFormField2<PetNurturing>(
                            isExpanded: true,
                            value: state.petNurturing,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 16,
                              ),
                              border: border,
                              enabledBorder: border,
                              focusedBorder: border,
                              errorBorder: border,
                              focusedErrorBorder: border,
                            ),
                            hint: Text(
                              AppLocalizations.of(context).petsSelectHint,
                              style: AppTextStyleSU.regular18(
                                AppColors.lightText,
                              ),
                            ),
                            selectedItemBuilder: (context) {
                              return PetNurturing.values.map((item) {
                                return Text(
                                  item.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyleSU.regular18(
                                    AppColors.primaryColor,
                                  ),
                                );
                              }).toList();
                            },
                            items:
                                PetNurturing.values
                                    .map(
                                      (item) => DropdownMenuItem<PetNurturing>(
                                        value: item,
                                        child: Text(
                                          item.label,
                                          style: AppTextStyleSU.regular16(
                                            AppColors.primaryText,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                            onChanged: (value) {
                              context.read<PetsCubit>().selectPetNurturing(
                                value,
                              );
                            },
                            buttonStyleData: const ButtonStyleData(
                              padding: EdgeInsets.only(right: 8),
                            ),
                            iconStyleData: const IconStyleData(
                              icon: Icon(
                                Icons.keyboard_arrow_down,
                                color: AppColors.primaryColor,
                              ),
                              iconSize: 24,
                            ),
                            dropdownStyleData: DropdownStyleData(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            menuItemStyleData: const MenuItemStyleData(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                            ),
                          );
                        },
                      ),
                      24.verticalSpace,
                    ],

                    // Upload pet's photo label
                    Text(
                      AppLocalizations.of(context).petsUploadPhotoLabel,
                      style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                    ),
                    8.verticalSpace,

                    // Photo upload container
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 200.h,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.backButtonBGColor,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child:
                            state.petPhotoPath != null &&
                                    state.petPhotoPath!.isNotEmpty
                                ? ClipRRect(
                                  borderRadius: BorderRadius.circular(12.r),
                                  child: FlexibleImageWidget(
                                    imagePath: state.petPhotoPath,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                  ),
                                )
                                : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SvgIcon(
                                      assetPath: ImagePath.pets,
                                      height: 48.h,
                                      width: 48.w,
                                      color: AppColors.primaryColor,
                                    ),
                                    16.verticalSpace,
                                    Text(
                                      AppLocalizations.of(
                                        context,
                                      ).petsUploadPhotoLabel,
                                      style: AppTextStyleSU.semiBold16(
                                        AppColors.primaryText,
                                      ),
                                    ),
                                    8.verticalSpace,
                                    Text(
                                      AppLocalizations.of(
                                        context,
                                      ).petsPhotoFormatHint,
                                      style: AppTextStyleSU.regular16(
                                        AppColors.primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                      ),
                    ),
                    12.verticalSpace,

                    // Replace | Upload row
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Replace button — active only when photo exists
                          InkWell(
                            onTap:
                                state.petPhotoPath != null
                                    ? () {
                                      showDialog(
                                        context: context,
                                        builder:
                                            (ctx) => CustomConfirmDialog(
                                              title:
                                                  AppLocalizations.of(
                                                    context,
                                                  ).petsReplaceItemTitle,
                                              description:
                                                  AppLocalizations.of(
                                                    context,
                                                  ).petsReplaceItemDescription,
                                              confirmText:
                                                  AppLocalizations.of(
                                                    context,
                                                  ).petsReplaceButton,
                                              onConfirm: () {
                                                Navigator.pop(ctx);
                                                _pickImage();
                                              },
                                              cancelText:
                                                  AppLocalizations.of(
                                                    context,
                                                  ).petsCancelButton,
                                              onCancel:
                                                  () => Navigator.pop(ctx),
                                            ),
                                      );
                                    }
                                    : null,
                            borderRadius: BorderRadius.circular(8.r),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 8.h,
                              ),
                              child: Opacity(
                                opacity: state.petPhotoPath != null ? 1.0 : 0.5,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SvgIcon(
                                      assetPath: ImagePath.replaceIcon2,
                                      height: 20.h,
                                      width: 20.w,
                                      color:
                                          state.petPhotoPath != null
                                              ? AppColors.primaryColor
                                              : AppColors.lightText,
                                    ),
                                    8.horizontalSpace,
                                    Text(
                                      AppLocalizations.of(context).petsReplaceButton,
                                      style: AppTextStyleSU.regular18(
                                        state.petPhotoPath != null
                                            ? AppColors.primaryColor
                                            : AppColors.lightText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // No photo → Upload button. Photo exists → Download.
                          state.petPhotoPath == null
                              ? InkWell(
                                onTap: _pickImage,
                                borderRadius: BorderRadius.circular(8.r),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 8.h,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SvgPicture.asset(
                                        ImagePath.uploadIcon,
                                        height: 24.h,
                                        width: 24.w,
                                        colorFilter: ColorFilter.mode(
                                          AppColors.newPrimaryColor,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                      12.horizontalSpace,
                                      Text(
                                        AppLocalizations.of(context).petsUploadButton,
                                        style: AppTextStyleSU.semiBold18(
                                          AppColors.newPrimaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              : InkWell(
                                onTap:
                                    () => _downloadPhoto(state.petPhotoPath!),
                                borderRadius: BorderRadius.circular(8.r),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 8.h,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SvgPicture.asset(
                                        ImagePath.downloadIcon,
                                        height: 20.h,
                                        width: 20.w,
                                        colorFilter: ColorFilter.mode(
                                          AppColors.primaryColor,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                      8.horizontalSpace,
                                      Text(
                                        AppLocalizations.of(context).petsDownloadButton,
                                        style: AppTextStyleSU.semiBold18(
                                          AppColors.primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                        ],
                      ),
                    ),

                    24.verticalSpace,
                  ],
                ),
              ),

              // Bottom buttons
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: Column(
                  children: [
                    // Additional Pet button
                    Center(
                      child: InkWell(
                        onTap: () async {
                          if (context.read<PetsCubit>().isPhotoPageValid) {
                            await context
                                .read<PetsCubit>()
                                .addCurrentPetAndPrepareNext(context);
                            if (mounted) {
                              // Go back to PetsView to fill new pet
                              Navigator.of(context).pop();
                            }
                          } else {
                            context.read<PetsCubit>().checkFormValidation();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).petsFillRequiredBeforeAdding,
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        borderRadius: BorderRadius.circular(25.r),
                        child: Container(
                          height: 40.h,
                          width: 160.w,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: AppColors.newPrimaryColor,
                              width: 1.5.w,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SvgIcon(
                                assetPath: ImagePath.additionalIcon,
                                height: 14.h,
                                width: 14.w,
                                color: AppColors.newPrimaryColor,
                              ),
                              10.horizontalSpace,
                              Text(
                                AppLocalizations.of(context).petsAdditionalPetButton,
                                style: AppTextStyleSU.semiBold14(
                                  AppColors.newPrimaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    30.verticalSpace,

                    // Save button
                    AppCommonButtonContainer(
                      onPressed: () {
                        if (context.read<PetsCubit>().isPhotoPageValid) {
                          context.read<PetsCubit>().onNextStep(context);
                        } else {
                          context.read<PetsCubit>().checkFormValidation();
                        }
                      },
                      backgroundColor:
                          context.read<PetsCubit>().isPhotoPageValid
                              ? AppColors.newPrimaryColor
                              : AppColors.lightWhiteTextColor,
                      text: "",
                      borderRadius: BorderRadius.circular(16.r),
                      child:
                          state.isLoading
                              ? const LoadingIndicator()
                              : Text(
                                AppLocalizations.of(context).petsSaveButton,
                                style: AppTextStyleSU.semiBold16(
                                  context.read<PetsCubit>().isPhotoPageValid
                                      ? AppColors.textWhiteColor
                                      : AppColors.buttonDisabledColor,
                                ),
                              ),
                    ),
                    16.verticalSpace,
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
