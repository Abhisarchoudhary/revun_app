import 'dart:io';
import 'dart:ui' as ui;

import 'package:crop_image/crop_image.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rypm_app/app_pages/roomates/screens/profile_camera.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/common_widget/loading_indicator.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';

import '../cubit/roommate_profile_cubit.dart';
import '../cubit/roommate_profile_state.dart';

enum ImageEditAction { crop, rotate, delete, none }

class UploadPicturePage extends StatefulWidget {
  const UploadPicturePage({super.key});

  @override
  State<UploadPicturePage> createState() => _UploadPicturePageState();
}

class _UploadPicturePageState extends State<UploadPicturePage> {
  final ImagePicker picker = ImagePicker();
  CropController? cropController;
  ImageEditAction selectedAction = ImageEditAction.none;
  bool isEditMode = false;
  bool isProcessing = false;
  Image? croppedImage;
  String? originalImagePath;
  String? tempImagePath;

  @override
  void initState() {
    super.initState();
    // Load existing profile photo from cubit state if available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final cubit = context.read<RoommateProfileCubit>();
        final state = cubit.state;

        // If profilePhotoUrl is available but no local image path, set it
        if (state.profilePhotoUrl != null &&
            state.profilePhotoUrl!.isNotEmpty &&
            (state.profileImagePath == null ||
                state.profileImagePath!.isEmpty)) {
          print("state.profilePhotoUrl: ${state.profilePhotoUrl}");
          // Update the profile image path with the URL
          setState(() {
            // The state already has profilePhotoUrl, we just need to update the UI
          });
        }
      }
    });
  }


  void _showImagePicker() async {
    // Directly navigate to camera page
    final imagePath = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ProfilePictureCameraView(),
      ),
    );

    // Handle the returned image path
    if (imagePath != null && imagePath is String) {
      _initializeCropController(imagePath);
    }
  }

  @override
  void dispose() {
    cropController?.dispose();
    super.dispose();
  }

  void _initializeCropController(String imagePath) {
    cropController = CropController(
      aspectRatio: 1.0, // Square aspect ratio for profile pictures
      defaultCrop: Rect.fromLTRB(0.1, 0.1, 0.9, 0.9),
    );
    originalImagePath = imagePath;
    tempImagePath = imagePath; // Store temporarily
    setState(() {
      isEditMode = true;
      selectedAction = ImageEditAction.crop;
    });
  }

  Future<void> _saveCroppedImage() async {
    if (cropController == null) return;

    setState(() {
      isProcessing = true;
    });

    try {
      final ui.Image image = await cropController!.croppedBitmap();
      final file = File(
        '${(await getTemporaryDirectory()).path}/${DateTime.now().millisecondsSinceEpoch}.png',
      );
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData != null) {
        await file.writeAsBytes(byteData.buffer.asUint8List());
      }

      // Update the profile image path
      context.read<RoommateProfileCubit>().updateProfileImagePath(file.path);

      setState(() {
        isEditMode = false;
        isProcessing = false;
        selectedAction = ImageEditAction.none;
        croppedImage = null;
        originalImagePath = null;
        tempImagePath = null;
      });
    } catch (e) {
      setState(() {
        isProcessing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error processing image. Please try again.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _cancelEdit() {
    setState(() {
      isEditMode = false;
      selectedAction = ImageEditAction.none;
      croppedImage = null;
      originalImagePath = null;
      tempImagePath = null;
    });
    cropController?.dispose();
    cropController = null;
  }

  Future<void> _handleSaveAndNext(
    BuildContext context,
    RoommateProfileState state,
    bool hasImage,
  ) async {
    if (hasImage) {
      // Upload the image via cubit
      final imageFile = File(state.profileImagePath!);

      final success = await context
          .read<RoommateProfileCubit>()
          .uploadProfilePhoto(imageFile);

      if (success) {
      } else {
        // Show error message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to upload profile photo. Please try again.',
              ),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 2),
            ),
          );
        }
        return; // Don't navigate if upload failed
      }
    }

    // Navigate to property preferences page
    if (mounted) {
      Navigator.of(context).pushNamed(AppRoutes.propertyPreferencesView);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
      builder: (context, state) {
        // Safely access loading state with error handling
        bool isUploading = false;
        try {
          isUploading = state.isUploadingProfilePhoto;
        } catch (e) {
          print('Error accessing isUploadingProfilePhoto: $e');
          isUploading = false;
        }

        // Determine what to show - check both local file and network URL
        final bool hasLocalImage =
            state.profileImagePath != null &&
            state.profileImagePath!.isNotEmpty &&
            File(state.profileImagePath!).existsSync();

        final bool hasNetworkImage =
            state.profilePhotoUrl != null && state.profilePhotoUrl!.isNotEmpty;

        final bool hasImage = hasLocalImage || hasNetworkImage;

        return Scaffold(
          appBar: CommonAppbar(
            title: "Roommate profile",
            leading:
                isEditMode
                    ? InkWell(
                      onTap: _cancelEdit,
                      child: Icon(Icons.close, size: 24.w),
                    )
                    : null,
          ),
          body: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                24.verticalSpace,

                // Upload Picture heading
                Text(
                  isEditMode ? "Edit Your Picture" : "Upload Picture",
                  style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                ),

                16.verticalSpace,

                // Subtitle
                Text(
                  "You can upload your profile picture here.",
                  style: AppTextStyleSU.regular14(AppColors.lightText),
                ),
                4.verticalSpace,

                // Upload/Edit area
                if (isEditMode && originalImagePath != null)
                  _buildEditArea()
                else if (hasImage)
                  _buildSelectedImagePreview(state)
                else
                  _buildUploadArea(state),

                Spacer(),

                // Edit controls
                if (isEditMode) ...[
                  16.verticalSpace,
                  _buildEditControls(),
                  // 8.verticalSpace,
                  // Text(
                  //   "Please adjust the corners to ensure the document fits perfectly within the lines for an accurate capture.",
                  //   textAlign: TextAlign.center,
                  //   style: AppTextStyleSU.regular12(
                  //     AppColors.lightText,
                  //     textHeight: 1.2,
                  //   ),
                  // ),
                ],

                // 16.verticalSpace, // Bottom spacing
              ],
            ),
          ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Save & Next button
              Padding(
                padding: EdgeInsets.all(16.w),
                child:
                    isEditMode
                        ? AppCommonButton(
                          width: double.infinity,
                          text: isProcessing ? "" : "Done",
                          onPressed: _saveCroppedImage,
                          borderColor: AppColors.primaryColor,
                          backgroundColor: AppColors.primaryColor,
                          child:
                              isProcessing
                                  ? SizedBox(
                                    height: 20.h,
                                    width: 20.w,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                  : null,
                        )
                        : AppCommonButton(
                          width: double.infinity,
                          text: isUploading ? "" : "Save & Preview",
                          onPressed:
                              hasImage && !isUploading
                                  ? () {
                                    _handleSaveAndNext(
                                      context,
                                      state,
                                      hasImage,
                                    );
                                  }
                                  : () {},
                          borderColor:
                              hasImage
                                  ? AppColors.primaryColor
                                  : AppColors.lightGrayBorderColor,
                          backgroundColor:
                              hasImage
                                  ? AppColors.primaryColor
                                  : AppColors.lightGrayBorderColor,
                          child: isUploading ? LoadingIndicator() : null,
                        ),
              ),
              if (!isEditMode)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: PercentageStepIndicator(
                    currentStep: 2,
                    totalSteps: 5,
                    percentageCompleted: 0,
                  ),
                ),
              20.verticalSpace,
            ],
          ),
        );
      },
    );
  }

  // Build edit area with crop controller
  Widget _buildEditArea() {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: 508.h, minHeight: 508.h),
      child: AspectRatio(
        aspectRatio: 1.0, // Square for profile pictures
        child: Container(
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(width: 1.5.w, color: AppColors.lightText),
          ),
          child: CropImage(
            controller: cropController!,
            image: croppedImage ?? Image.file(File(originalImagePath!)),
            alwaysMove: true,
            touchSize: 100,
          ),
        ),
      ),
    );
  }

  // Build edit controls (crop, rotate, delete)
  Widget _buildEditControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Crop button
        InkWell(
          onTap: () {
            setState(() {
              selectedAction = ImageEditAction.crop;
            });
          },
          child: Container(
            height: 28.h,
            width: 28.w,
            decoration: BoxDecoration(
              color:
                  selectedAction == ImageEditAction.crop
                      ? AppColors.disableButtonColor
                      : null,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SvgIcon(assetPath: ImagePath.cropImage),
          ),
        ),
        50.horizontalSpace,

        // Rotate button
        InkWell(
          onTap: () {
            setState(() {
              selectedAction = ImageEditAction.rotate;
              cropController?.aspectRatio = 1.0;
              cropController?.rotateLeft();
            });
          },
          child: Container(
            height: 28.h,
            width: 28.w,
            decoration: BoxDecoration(
              color:
                  selectedAction == ImageEditAction.rotate
                      ? AppColors.disableButtonColor
                      : null,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SvgIcon(assetPath: ImagePath.rotateImage),
          ),
        ),
        50.horizontalSpace,

        // Delete button
        InkWell(
          onTap: () {
            setState(() {
              selectedAction = ImageEditAction.delete;
            });
            _showDeleteDialog();
          },
          child: Container(
            height: 28.h,
            width: 28.w,
            decoration: BoxDecoration(
              color:
                  selectedAction == ImageEditAction.delete
                      ? AppColors.disableButtonColor
                      : null,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SvgIcon(assetPath: ImagePath.deleteImage),
          ),
        ),
      ],
    );
  }

  // Build selected image preview (non-edit mode)
  Widget _buildSelectedImagePreview(RoommateProfileState state) {
    // Check if we have a local file or network URL
    final bool hasLocalFile =
        state.profileImagePath != null &&
        state.profileImagePath!.isNotEmpty &&
        File(state.profileImagePath!).existsSync();

    return Column(
      children: [
        Container(
          height: 508.h,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(width: 1.5.w, color: AppColors.lightText),
          ),
          clipBehavior: Clip.hardEdge,
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child:
                    hasLocalFile
                        ? Image.file(
                          File(state.profileImagePath!),
                          width: double.infinity,
                          height: 460.h,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            // If local file fails, try network URL as fallback
                            return _buildNetworkImage(state);
                          },
                        )
                        : _buildNetworkImage(state),
              ),

              // Edit controls at the bottom
            ],
          ),
        ),
        24.verticalSpace,
        _buildEditControls(),
      ],
    );
  }

  Widget _buildNetworkImage(RoommateProfileState state) {
    if (state.profilePhotoUrl == null || state.profilePhotoUrl!.isEmpty) {
      return _buildUploadPlaceholder();
    }

    return Image.network(
      state.profilePhotoUrl!,
      width: double.infinity,
      height: 460.h,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          height: 460.h,
          width: double.infinity,
          color: Colors.grey[200],
          child: Center(
            child: CircularProgressIndicator(
              value:
                  loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        print('Error loading network image: $error');
        return _buildUploadPlaceholder();
      },
    );
  }

  Widget _buildUploadArea(RoommateProfileState state) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: 508.h, minHeight: 508.h),
      child: AspectRatio(
        aspectRatio: 1.0, // Square for profile pictures
        child: GestureDetector(
          onTap: _showImagePicker,
          child: DottedBorder(
            options: RoundedRectDottedBorderOptions(
              dashPattern: [10, 5],
              strokeWidth: 1,
              radius: Radius.circular(12.r),
              color: AppColors.lightText,
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                color: AppColors.disableButtonColor,
              ),
              width: double.infinity,
              child: _buildUploadPlaceholder(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUploadPlaceholder() {
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Upload icon
          Container(
            width: 60.w,
            height: 60.w,
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.cloud_upload_outlined,
              color: AppColors.primaryColor,
              size: 30.w,
            ),
          ),

          16.verticalSpace,

          // Upload text
          Text(
            "Upload your Photos",
            style: AppTextStyleSU.regular16(AppColors.lightText),
          ),

          8.verticalSpace,

          // File format text
          Text(
            "in .jpg or .png",
            style: AppTextStyleSU.regular14(AppColors.lightText),
          ),
        ],
      ),
    );
  }

  // void _showImagePicker() {
  //   showModalBottomSheet(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return Container(
  //         padding: EdgeInsets.all(20.w),
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             Text(
  //               "Select Image Source",
  //               style: AppTextStyleSU.semiBold18(AppColors.primaryText),
  //             ),
  //             20.verticalSpace,
  //             Row(
  //               children: [
  //                 Expanded(
  //                   child: _buildImageSourceOption(
  //                     icon: Icons.camera_alt,
  //                     title: "Camera",
  //                     onTap: () {
  //                       Navigator.pop(context);
  //                       _pickImageFromCamera();
  //                     },
  //                   ),
  //                 ),
  //                 16.horizontalSpace,
  //                 Expanded(
  //                   child: _buildImageSourceOption(
  //                     icon: Icons.photo_library,
  //                     title: "Gallery",
  //                     onTap: () {
  //                       Navigator.pop(context);
  //                       _pickImageFromGallery();
  //                     },
  //                   ),
  //                 ),
  //               ],
  //             ),
  //             20.verticalSpace,
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }

  Widget _buildImageSourceOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.lightGrayBorderColor),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primaryColor, size: 32.w),
            8.verticalSpace,
            Text(title, style: AppTextStyleSU.regular14(AppColors.primaryText)),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImageFromCamera() async {
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      // Don't update the cubit immediately, only during edit
      _initializeCropController(image.path);
    }
  }

  Future<void> _pickImageFromGallery() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      // Don't update the cubit immediately, only during edit
      _initializeCropController(image.path);
    }
  }

  void _showNetworkImageOptions(
    BuildContext context,
    RoommateProfileState state,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Edit Photo",
                style: AppTextStyleSU.semiBold18(AppColors.primaryText),
              ),
              20.verticalSpace,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Crop option
                  _buildImageOption(
                    icon: Icons.crop,
                    title: "Crop",
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: Implement network image download and crop
                      _showImagePicker();
                    },
                  ),
                  // Rotate option
                  _buildImageOption(
                    icon: Icons.rotate_right,
                    title: "Rotate",
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: Implement rotation for network images
                      _showImagePicker();
                    },
                  ),
                  // Delete option
                  _buildImageOption(
                    icon: Icons.delete_outline,
                    title: "Delete",
                    onTap: () {
                      Navigator.pop(context);
                      // Show delete confirmation
                      final cubit = context.read<RoommateProfileCubit>();
                      cubit.updateProfilePhotoUrl(null);
                      setState(() {
                        // UI will update through BlocBuilder
                      });
                    },
                  ),
                ],
              ),
              20.verticalSpace,
            ],
          ),
        );
      },
    );
  }

  Widget _buildImageOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.disableButtonColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primaryColor, size: 32.w),
          ),
          12.verticalSpace,
          Text(title, style: AppTextStyleSU.regular14(AppColors.primaryText)),
        ],
      ),
    );
  }

  void _showDeleteDialog() {
    final cubit = context.read<RoommateProfileCubit>();
    final currentImagePath = cubit.state.profileImagePath;

    showDialog(
      context: context,
      builder:
          (context) => DeleteDialog(
            title: "Delete this photo?",
            subtitle: "Are you sure you want to delete this photo?",
            btn2Text: "Delete",
            btn1Text: "Cancel",
            btn2Click: () {
              // Close the dialog
              Navigator.of(context).pop();

              // Clear the image path in the cubit
              context.read<RoommateProfileCubit>().updateProfileImagePath(null);

              // Reset all edit states
              setState(() {
                isEditMode = false;
                selectedAction = ImageEditAction.none;
                croppedImage = null;
                originalImagePath = null;
                tempImagePath = null;
              });

              // Dispose crop controller
              cropController?.dispose();
              cropController = null;

              // Delete the actual file if it exists
              if (currentImagePath != null && currentImagePath.isNotEmpty) {
                try {
                  final file = File(currentImagePath);
                  if (file.existsSync()) {
                    file.deleteSync();
                  }
                } catch (e) {
                  // Handle error silently
                }
              }
            },
            btn1Click: () {
              Navigator.of(context).pop();
              setState(() {
                selectedAction = ImageEditAction.none;
              });
            },
          ),
    );
  }
}

class DeleteDialog extends StatelessWidget {
  final String title;
  final String subtitle;
  final String btn2Text;
  final String btn1Text;
  final VoidCallback? btn2Click;
  final VoidCallback? btn1Click;

  const DeleteDialog({
    super.key,
    required this.title,
    required this.subtitle,
    required this.btn2Text,
    required this.btn1Text,
    this.btn2Click,
    this.btn1Click,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          child: Center(
            child: Container(
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                color: AppColors.textWhiteColor,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x4D20364D),
                    blurRadius: 20.r,
                    offset: Offset.zero,
                  ),
                ],
              ),
              margin: EdgeInsets.all(16.w),
              padding: EdgeInsets.all(16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  20.verticalSpace,
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.regular14(AppColors.primaryText),
                  ),
                  24.verticalSpace,
                  Material(
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              if (btn1Click != null) {
                                btn1Click!();
                              } else {
                                Navigator.of(context).pop();
                              }
                            },
                            child: Container(
                              height: 42,
                              padding: EdgeInsets.symmetric(horizontal: 14.w),
                              decoration: BoxDecoration(
                                color: AppColors.textWhiteColor,
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(
                                  color: AppColors.primaryText,
                                  width: 1.5,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  btn1Text,
                                  style: AppTextStyleSU.semiBold16(
                                    AppColors.primaryText,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        16.horizontalSpace,
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              if (btn2Click != null) {
                                btn2Click!();
                              } else {
                                Navigator.of(context).pop();
                              }
                            },
                            child: Container(
                              height: 42,
                              padding: EdgeInsets.symmetric(horizontal: 14.w),
                              decoration: BoxDecoration(
                                color: AppColors.primaryColor,
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(
                                  color: AppColors.primaryColor,
                                  width: 1.5,
                                ),
                              ),
                              child: Center(
                                child: FittedBox(
                                  child: Text(
                                    btn2Text,
                                    style: AppTextStyleSU.semiBold16(
                                      AppColors.textWhiteColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
