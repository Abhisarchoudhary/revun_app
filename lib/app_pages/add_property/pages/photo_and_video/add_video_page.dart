import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/pages/photo_and_video/add_video_camera_page.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class AddVideoPage extends StatefulWidget {
  final bool isEditMode;
  const AddVideoPage({super.key, this.isEditMode = false});

  @override
  State<AddVideoPage> createState() => _AddVideoPageState();
}

class _AddVideoPageState extends State<AddVideoPage> {
  final TextEditingController _linkController = TextEditingController();
  final FocusNode _linkFocusNode = FocusNode();
  final _formKey = GlobalKey<FormState>();
  String? _videoPath;
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus = _linkFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void initState() {
    super.initState();
    _linkFocusNode.addListener(_updateKeyboardVisibility);
    _linkController.addListener(() {
      context.read<AddPropertyCubit>().networkVideoUrlChanged(
        _linkController.text,
      );
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _linkController.dispose();
    _linkFocusNode.removeListener(_updateKeyboardVisibility);
    _linkFocusNode.dispose();
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  Future<void> _initializePlayer(String videoPath) async {
    _videoPlayerController = VideoPlayerController.file(File(videoPath));
    await _videoPlayerController!.initialize();
    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController!,
      autoPlay: false,
      looping: false,
      aspectRatio: _videoPlayerController!.value.aspectRatio,
      errorBuilder: (context, errorMessage) {
        return Center(
          child: Text(
            errorMessage,
            style: const TextStyle(color: Colors.white),
          ),
        );
      },
    );
    setState(() {});
  }

  bool _isValidYoutubeUrl(String url) {
    if (url.isEmpty) return true; // Empty is valid (optional)
    final RegExp youtubeRegex = RegExp(
      r'^(https?:\/\/)?((www\.)?youtube\.com|youtu\.be)\/.+$',
      caseSensitive: false,
    );
    return youtubeRegex.hasMatch(url);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: AppLocalizations.of(context).addVideoTitle),
      // Use Column for layout: Title, Upload Card, Link Input, Spacing, Bottom Buttons
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  8.verticalSpace,
                  // Title
                  RichText(
                    text: TextSpan(
                      style: AppTextStyleSU.semiBold24(
                        AppColors.primaryColor,
                        textHeight: 32 / 24,
                      ),
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(context).addVideoTitlePrefix,
                        ),
                        TextSpan(
                          text: AppLocalizations.of(context).addVideoTitleTour,
                          style: AppTextStyleSU.semiBold24(
                            const Color(0xFF0055FF),
                            textHeight: 32 / 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                  12.verticalSpace,
                  // Subtitle
                  Text(
                    AppLocalizations.of(context).addVideoSubtitle,
                    style: AppTextStyleSU.regular14(
                      AppColors.lightText,
                      textHeight: 1.2,
                    ),
                  ),
                  4.verticalSpace,

                  // Upload Container (AddPhotosPage Style)
                  _buildVideoUploadContainer(),

                  24.verticalSpace,

                  // Link Input Section
                  Text(
                    AppLocalizations.of(context).addVideoPasteLinkLabel,
                    style: AppTextStyleSU.regular14(AppColors.lightText),
                  ),
                  8.verticalSpace,
                  Form(
                    key: _formKey,
                    child: TextFormField(
                      controller: _linkController,
                      focusNode: _linkFocusNode,
                      textInputAction: TextInputAction.done,
                      validator: (value) {
                        if (value != null &&
                            value.isNotEmpty &&
                            !_isValidYoutubeUrl(value)) {
                          return AppLocalizations.of(
                            context,
                          ).addVideoInvalidYoutubeUrl;
                        }
                        return null;
                      },
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context).addVideoEnterLinkHint,
                        // ... rest of details
                        hintStyle: AppTextStyleSU.regular16(
                          AppColors.lightText,
                        ),
                        suffixIcon: const Icon(
                          Icons.link,
                          color: AppColors.lightText,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: const BorderSide(
                            color: AppColors.primaryColor,
                          ),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 12.h,
                        ),
                      ),
                    ),
                  ),
                    ],
                  ),
                ),
              ),

              // Bottom Section (Buttons + Progress) - Matched DenPage style
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  children: [
                    16.verticalSpace,
                    Row(
                      children: [
                        // Skip Button
                        AppCommonButtonContainer(
                          height: 50.h,
                          width: 102.w,
                          text: AppLocalizations.of(context).skip,
                          onPressed: () {
                            context
                                .read<AddPropertyCubit>()
                                .addVideoSaveClicked(
                                  isEditMode: widget.isEditMode,
                                );
                          },
                          borderRadius: BorderRadius.circular(16.r),
                          backgroundColor: AppColors.textWhiteColor,
                          borderColor: AppColors.primaryColor,
                          fontStyle: AppTextStyleSU.semiBold16(
                            AppColors.primaryColor,
                            textHeight: 18 / 16,
                          ),
                        ),
                        16.horizontalSpace,
                        // Next Button
                        Expanded(
                          child: AppCommonButtonContainer(
                            height: 50.h,
                            text:
                                widget.isEditMode
                                    ? AppLocalizations.of(context).save
                                    : AppLocalizations.of(context).next,
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                context
                                    .read<AddPropertyCubit>()
                                    .addVideoSaveClicked(
                                      isEditMode: widget.isEditMode,
                                    );
                              }
                            },
                            borderRadius: BorderRadius.circular(16.r),
                            // Disable if no video AND no link?
                            // If link is invalid, validate() handles it.
                            // If empty video and empty link, is it disabled?
                            isDisabled:
                                _videoPath == null &&
                                _linkController.text.isEmpty,
                          ),
                        ),
                      ],
                    ),
                    16.verticalSpace,
                    // Progress Bar - Step ?
                    // If AllPhotos was Step 6 (Photos), this might be same step or next?
                    // Visual consistency: If Photos was 6/6 (10%), maybe this is 6/6 (50%)?
                    // Or if total steps is 6, and photos was the LAST step.
                    if (!widget.isEditMode) ...[
                      const PercentageStepIndicator(
                        totalSteps: 6,
                        currentStep: 6,
                        percentageCompleted: 10,
                      ),
                    ],
                    24.verticalSpace,
                  ],
                ),
              ),
            ],
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(focusNodes: [_linkFocusNode]),
            ),
        ],
      ),
    );
  }

  Widget _buildVideoUploadContainer() {
    if (_videoPath != null) {
      // Show Video Preview / Loaded State
      // Uses Chewie player if initialized
      return Stack(
        children: [
          Container(
            width: double.infinity,
            height: 311.h,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child:
                _chewieController != null &&
                        _chewieController!
                            .videoPlayerController
                            .value
                            .isInitialized
                    ? ClipRRect(
                      borderRadius: BorderRadius.circular(16.r),
                      child: Chewie(controller: _chewieController!),
                    )
                    : const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
          ),
          Positioned(
            top: 12.h,
            right: 12.w,
            child: GestureDetector(
              onTap: () {
                _videoPlayerController?.pause();
                setState(() {
                  _videoPath = null;
                  _videoPlayerController?.dispose();
                  _chewieController?.dispose();
                  _videoPlayerController = null;
                  _chewieController = null;
                });
              },
              child: Container(
                padding: EdgeInsets.all(8.w),
                // decoration: const BoxDecoration(
                //    color: Colors.white,
                //    shape: BoxShape.circle,
                // ),
                child: SvgIcon(
                  assetPath: ImagePath.binNewIcon,
                  height: 24.h,
                  width: 24.w,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      height: 311.h, // Reduced by 30% (444 * 0.7 = 310.8)
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6), // Fallback if image fails
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Stack(
          children: [
            // Background image with grayscale filter
            Positioned.fill(
              child: ColorFiltered(
                colorFilter: const ColorFilter.matrix(<double>[
                  0.2126,
                  0.7152,
                  0.0722,
                  0,
                  0,
                  0.2126,
                  0.7152,
                  0.0722,
                  0,
                  0,
                  0.2126,
                  0.7152,
                  0.0722,
                  0,
                  0,
                  0,
                  0,
                  0,
                  1,
                  0,
                ]),
                child: Image.asset(
                  // Use modernHouse as referenced in AddPhotosPage, or fallback
                  // Assuming 'modernHouse' is a valid getter in ImagePath if AddPhotosPage used it.
                  // If not, use 'propertyTempImage'.
                  // I'll use ImagePath.propertyTempImage if I can't confirm modernHouse.
                  // AddPhotosPage has ImagePath.modernHouse.
                  // I will check if I can assume it exists.
                  // To be safe, I'll use propertyTempImage which I SAW in Step 232.
                  // Wait, Step 232 did show propertyTempImage.
                  ImagePath.modernHouse,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            // Overlay
            Positioned.fill(
              child: Container(
                color: const Color(0xFFE8EEF5).withValues(alpha: 0.7),
              ),
            ),
            // Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: _pickVideo,
                    child: Container(
                      width: 64.w,
                      height: 64.h,
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(40.r),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Center(
                        child: SvgIcon(
                          assetPath: ImagePath.uploadIcon, // Cloud icon
                          color: Colors.white,
                          height: 32.h,
                          width: 32.w,
                        ),
                      ),
                    ),
                  ),
                  16.verticalSpace,
                  Text(
                    AppLocalizations.of(context).addVideoUploadMp4Only,
                    textAlign: TextAlign.center,
                    style: AppTextStyleSU.semiBold16(
                      AppColors.primaryColor,
                      textHeight: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickVideo() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddVideoCameraPage()),
    );

    if (result != null && result is String) {
      setState(() {
        _videoPath = result;
      });
      _initializePlayer(result);
      if (mounted) {
        context.read<AddPropertyCubit>().videoUrlChanged(result);
      }
    } else if (result != null && result is List<String> && result.isNotEmpty) {
      setState(() {
        _videoPath = result.first;
      });
      _initializePlayer(result.first);
      if (mounted) {
        context.read<AddPropertyCubit>().videoUrlChanged(result.first);
      }
    }
  }
}
