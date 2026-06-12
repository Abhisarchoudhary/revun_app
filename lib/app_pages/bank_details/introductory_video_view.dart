import 'dart:developer';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:dio/dio.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/app_pages/bank_details/cubit/introductory_video_cubit.dart';
import 'package:revun/app_pages/bank_details/cubit/introductory_video_state.dart';
import 'package:revun/app_pages/bank_details/widgets/video_record_widget.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/common_widget/video_preview_widget.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

import '../../../common_widget/loading_indicator.dart';
import '../../../common_widget/app_loader.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

class IntroductoryVideoView extends StatefulWidget {
  const IntroductoryVideoView({super.key});

  @override
  State<IntroductoryVideoView> createState() => _IntroductoryVideoViewState();
}

class _IntroductoryVideoViewState extends State<IntroductoryVideoView> {
  @override
  void initState() {
    context.read<IntroductoryVideoCubit>().init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<IntroductoryVideoCubit, IntroductoryVideoState>(
      builder: (context, state) {
        // Determine if we have any video (local or from API)
        final hasLocalVideo = state.introVideoFile != null;
        final hasApiVideo = state.apiVideoUrl != null && !hasLocalVideo;
        final hasAnyVideo = state.hasVideo;
        final replaceEnabled = hasAnyVideo;
        final replaceTextColor =
            replaceEnabled ? AppColors.primaryColor : AppColors.lightText;
        final replaceIconColor = replaceTextColor;

        return Scaffold(
          appBar: CommonAppbar(
            title: AppLocalizations.of(context).bankDetailsIntroductoryVideoTitle,
            // actions: [
            //   TextButton(
            //     onPressed: () {
            //       Navigator.pop(context);
            //     },
            //     child: Text(
            //       "Skip",
            //       style: AppTextStyleSU.regular14(
            //         AppColors.primaryColor,
            //         isUnderline: true,
            //       ),
            //     ),
            //   ),
            // ],
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  24.verticalSpace,
                  // Text(
                  //   "Sample video",
                  //   style: AppTextStyleSU.semiBold18(AppColors.textBlackColor),
                  // ),
                  // 16.verticalSpace,
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      children: [
                        // Main Image
                        Image.asset(
                          ImagePath.sampleVideoImage,
                          height: 227,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),

                        // Bottom Blur Container
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: ClipRect(
                            // IMPORTANT for partial blur
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  vertical: 8.h,
                                  horizontal: 16,
                                ),
                                color: Color(0x4D001D3D), // #001D3D4D
                                child: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).bankDetailsSampleIntroductionVideo,
                                  style: AppTextStyleSU.regular16(
                                    AppColors.textWhiteColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  24.verticalSpace,
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).bankDetailsUploadShortVideoPrefix,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.subTextColor,
                            textHeight: 22 / 16,
                          ),
                          // style: TextStyle(
                          //   fontFamily: 'Helvetica',
                          //   fontWeight: FontWeight.w700,
                          //   fontSize: 16,
                          //   height: 22 / 16,
                          //   letterSpacing: 0,
                          //   color: AppColors.subTextColor,
                          // ),
                        ),
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).bankDetailsUploadShortVideoDescription,
                          style: AppTextStyleSU.regular16(
                            AppColors.subTextColor,
                            textHeight: 22 / 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Text(
                  //   "Upload a brief video introducing yourself, like the sample above. Keep it casual and under a minute!",
                  //   style: AppTextStyleSU.regular16(
                  //     AppColors.primaryText,
                  //     textHeight: 24 / 16,
                  //   ),
                  // ),
                  16.verticalSpace,

                  // Show loading while fetching initial video
                  if (state.isLoadingVideo)
                    Container(
                      height: 160.h,
                      alignment: Alignment.center,
                      child: const CircularProgressIndicator(
                        color: AppColors.primaryColor,
                      ),
                    )
                  // Show video preview (either local or from API)
                  else if (hasAnyVideo)
                    Stack(
                      children: [
                        Column(
                          children: [
                            // Show local video if available
                            if (hasLocalVideo)
                              VideoPreviewWidget(
                                height: 229.h,
                                width: double.infinity,
                                videoFile: state.introVideoFile!,
                              )
                            // Show API video if no local video
                            else if (hasApiVideo)
                              VideoPreviewWithControls(
                                height: 229.h,
                                width: double.infinity,
                                videoFile:
                                    hasLocalVideo ? state.introVideoFile : null,
                                videoUrl:
                                    hasApiVideo ? state.apiVideoUrl : null,
                              ),
                          ],
                        ),
                        // Show AppLoader overlay when uploading
                        if (state.isLoading)
                          Container(
                            height: 229.h,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            child: const AppLoader(),
                          ),
                      ],
                    )
                  // Show upload placeholder if no video
                  else
                    GestureDetector(
                      onTap: () async {
                        final result = await Navigator.push<File?>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const VideoRecordWidget(),
                          ),
                        );

                        if (result != null) {
                          context
                              .read<IntroductoryVideoCubit>()
                              .updateIntroVideo(result, context);
                        }
                      },

                      child: Container(
                        height: 229.h,
                        width: double.infinity,
                        // margin: EdgeInsets.symmetric(horizontal: 20.w),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.fieldBorderColor,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Column(
                          children: [
                            50.verticalSpace,
                            Container(
                              height: 60.h,
                              width: 60.w,
                              padding: EdgeInsets.all(8.h),

                              child: SvgPicture.asset(ImagePath.uploadIcon4),
                            ),
                            10.verticalSpace,
                            Text(
                              AppLocalizations.of(
                                context,
                              ).bankDetailsUploadYourVideo,
                              textAlign: TextAlign.center,
                              style: AppTextStyleSU.semiBold16(
                                AppColors.primaryColor,
                                // textHeight: 1.2,
                              ),
                            ),
                            5.verticalSpace,
                            Text(
                              AppLocalizations.of(context).bankDetailsInMp4Only,
                              textAlign: TextAlign.center,
                              style: AppTextStyleSU.regular16(
                                AppColors.primaryColor,
                                // textHeight: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  30.verticalSpace,
                  if (!hasLocalVideo && !hasApiVideo)
                    Row(
                      children: [
                        const Spacer(),
                        InkWell(
                          borderRadius: BorderRadius.circular(8.r),
                          onTap:
                              replaceEnabled
                                  ? () =>
                                      context
                                          .read<IntroductoryVideoCubit>()
                                          .clearIntroVideo()
                                  : null,
                          child: Opacity(
                            opacity: replaceEnabled ? 1 : 0.5,
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  ImagePath.replaceIcon2,
                                  color: replaceIconColor,
                                  height: 20.h,
                                  width: 20.w,
                                ),
                                8.horizontalSpace,
                                Text(
                                  AppLocalizations.of(context).bankDetailsReplace,
                                  style: AppTextStyleSU.regular18(
                                    replaceTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        /// 👉 Flexible space between left & right widgets
                        const Spacer(),
                        GestureDetector(
                          onTap: () async {
                            final result = await Navigator.push<File?>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const VideoRecordWidget(),
                              ),
                            );

                            if (result != null) {
                              context
                                  .read<IntroductoryVideoCubit>()
                                  .updateIntroVideo(result, context);
                            }
                          },
                          child: Container(
                            height: 50.h,
                            width: 173.w,
                            decoration: BoxDecoration(
                              color: AppColors.newPrimaryColor,
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            child: Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SvgPicture.asset(
                                    ImagePath.uploadIcon2,
                                    color: AppColors.textWhiteColor,
                                  ),
                                  8.horizontalSpace,
                                  Text(
                                    AppLocalizations.of(context).bankDetailsUpload,
                                    style: AppTextStyleSU.semiBold18(
                                      AppColors.textWhiteColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // AppCommonButton(
                        //   height: 50.h,
                        //   width: 173.w,

                        //   onPressed: () {
                        //     context
                        //         .read<IntroductoryVideoCubit>()
                        //         .onNextButtonPressed(context);
                        //   },
                        //   text: "Upload",
                        // ),
                        //  InkWell(
                        //       //     onTap: () async {
                        //       //       final result = await Navigator.push<File?>(
                        //       //         context,
                        //       //         MaterialPageRoute(
                        //       //           builder: (_) => const VideoRecordWidget(),
                        //       //         ),
                        //       //       );

                        //       //       if (result != null) {
                        //       //         context
                        //       //             .read<IntroductoryVideoCubit>()
                        //       //             .updateIntroVideo(result);
                        //       //       }
                        //       //     },
                        //       //     child: Row(
                        //       //       children: [
                        //       //         SvgPicture.asset(ImagePath.uploadIcon2),
                        //       //         8.horizontalSpace,
                        //       //         Text(
                        //       //           "Upload",
                        //       //           style: AppTextStyleSU.semiBold18(
                        //       //             AppColors.primaryColor,
                        //       //           ),
                        //       //         ),
                        //       //       ],
                        //       //     ),
                        //       //   )
                        // AppCommonButton(
                        //   height: 50.h,
                        //   width: 173.w,
                        //   isDisabled: !hasAnyVideo,
                        //   onDisablePressed: () {
                        //     ShowAppMessage.showToast(
                        //       "Please add video first",
                        //       type: ToastType.error,
                        //     );
                        //   },
                        //   backgroundColor:
                        //       hasAnyVideo
                        //           ? AppColors.primaryColor
                        //           : AppColors.buttonDisabledColor,
                        //   textColor:
                        //       hasAnyVideo
                        //           ? AppColors.textWhiteColor
                        //           : AppColors.buttonDisabledColor,
                        //   text: "",
                        //   fontStyle: AppTextStyleSU.semiBold18(
                        //     AppColors.textWhiteColor,
                        //   ),
                        //   onPressed: () {
                        //     if (!hasAnyVideo) return;

                        //     if (hasLocalVideo) {
                        //       context
                        //           .read<IntroductoryVideoCubit>()
                        //           .onNextButtonPressed(context);
                        //     } else {
                        //       Navigator.pop(context);
                        //     }
                        //   },
                        //   child:
                        //       state.isLoading
                        //           ? const LoadingIndicator()
                        //           : const Text("Save"),
                        // ),
                      ],
                    )
                  else
                    Row(
                      children: [
                        // const Spacer(),
                        30.horizontalSpace,
                        InkWell(
                          borderRadius: BorderRadius.circular(8.r),
                          onTap:
                              replaceEnabled
                                  ? () =>
                                      context
                                          .read<IntroductoryVideoCubit>()
                                          .clearIntroVideo()
                                  : null,
                          child: Opacity(
                            opacity: replaceEnabled ? 1 : 0.5,
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  ImagePath.replaceIcon2,
                                  color: replaceIconColor,
                                  height: 20.h,
                                  width: 20.w,
                                ),
                                8.horizontalSpace,
                                Text(
                                  AppLocalizations.of(context).bankDetailsReplace,
                                  style: AppTextStyleSU.regular18(
                                    replaceTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        /// 👇 Ye space add karega
                        const Spacer(),
                      ],
                    ),

                  // Padding(
                  //   padding: EdgeInsets.symmetric(horizontal: 45.w),
                  //   child: Row(
                  //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //     children: [
                  //       InkWell(
                  //         borderRadius: BorderRadius.circular(8.r),
                  //         onTap:
                  //             replaceEnabled
                  //                 ? () =>
                  //                     context
                  //                         .read<IntroductoryVideoCubit>()
                  //                         .clearIntroVideo()
                  //                 : null,
                  //         child: Opacity(
                  //           opacity: replaceEnabled ? 1 : 0.5,
                  //           child: Row(
                  //             children: [
                  //               SvgPicture.asset(
                  //                 ImagePath.replaceIcon2,
                  //                 color: replaceIconColor,
                  //                 height: 20.h,
                  //                 width: 20.w,
                  //               ),
                  //               8.horizontalSpace,
                  //               Text(
                  //                 "Replace",
                  //                 style: AppTextStyleSU.regular18(
                  //                   replaceTextColor,
                  //                 ),
                  //               ),
                  //             ],
                  //           ),
                  //         ),
                  //       ),
                  //       // 40.horizontalSpace,
                  //       // if (!hasLocalVideo && !hasApiVideo)
                  //       //   InkWell(
                  //       //     onTap: () async {
                  //       //       final result = await Navigator.push<File?>(
                  //       //         context,
                  //       //         MaterialPageRoute(
                  //       //           builder: (_) => const VideoRecordWidget(),
                  //       //         ),
                  //       //       );

                  //       //       if (result != null) {
                  //       //         context
                  //       //             .read<IntroductoryVideoCubit>()
                  //       //             .updateIntroVideo(result);
                  //       //       }
                  //       //     },
                  //       //     child: Row(
                  //       //       children: [
                  //       //         SvgPicture.asset(ImagePath.uploadIcon2),
                  //       //         8.horizontalSpace,
                  //       //         Text(
                  //       //           "Upload",
                  //       //           style: AppTextStyleSU.semiBold18(
                  //       //             AppColors.primaryColor,
                  //       //           ),
                  //       //         ),
                  //       //       ],
                  //       //     ),
                  //       //   )
                  //       // else
                  //       AppCommonButton(
                  //         height: 50.h,
                  //         width: 173.w,
                  //         isDisabled: !hasAnyVideo,
                  //         onDisablePressed: () {
                  //           ShowAppMessage.showToast(
                  //             "Please add video first",
                  //             type: ToastType.error,
                  //           );
                  //         },
                  //         backgroundColor:
                  //             hasAnyVideo
                  //                 ? AppColors.primaryColor
                  //                 : AppColors.buttonDisabledColor,

                  //         textColor:
                  //             hasAnyVideo
                  //                 ? AppColors.textWhiteColor
                  //                 : AppColors.buttonDisabledColor,

                  //         text: "",
                  //         fontStyle: AppTextStyleSU.semiBold18(
                  //           AppColors.textWhiteColor,
                  //         ),
                  //         onPressed: () {
                  //           if (hasAnyVideo) {
                  //             if (hasLocalVideo) {
                  //               context
                  //                   .read<IntroductoryVideoCubit>()
                  //                   .onNextButtonPressed(context);
                  //             } else {
                  //               Navigator.pop(context);
                  //             }
                  //           }
                  //         },
                  //         child:
                  //             state.isLoading
                  //                 ? const LoadingIndicator()
                  //                 : const Text("Save"),
                  //       ),

                  //       // DownloadIntroVideoButton(
                  //       //   videoFile: state.introVideoFile,
                  //       //   remoteVideoUrl: state.apiVideoUrl,
                  //       // ),
                  //     ],
                  //   ),
                  //   // const Spacer(),
                  // ),
                ],
              ),
            ),
          ),

          // bottomNavigationBar: Padding(
          //   padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 24.h),
          //   child: Column(
          //     mainAxisSize: MainAxisSize.min, // 👈 Keeps it at the bottom
          //     children: [
          //       AppCommonButton(
          //         height: 50.h,
          //         isDisabled: !hasAnyVideo,
          //         onDisablePressed: () {
          //           ShowAppMessage.showToast(
          //             "Please add video first",
          //             type: ToastType.error,
          //           );
          //         },
          //         backgroundColor:
          //             hasAnyVideo
          //                 ? AppColors.primaryColor
          //                 : AppColors.buttonDisabledColor,

          //         textColor:
          //             hasAnyVideo
          //                 ? AppColors.textWhiteColor
          //                 : AppColors.buttonDisabledColor,

          //         width: double.infinity,
          //         text: "",
          //         fontStyle: AppTextStyleSU.semiBold18(
          //           AppColors.textWhiteColor,
          //         ),
          //         onPressed: () {
          //           if (hasAnyVideo) {
          //             if (hasLocalVideo) {
          //               context
          //                   .read<IntroductoryVideoCubit>()
          //                   .onNextButtonPressed(context);
          //             } else {
          //               Navigator.pop(context);
          //             }
          //           }
          //         },
          //         child:
          //             state.isLoading
          //                 ? const LoadingIndicator()
          //                 : const Text("Save"),
          //       ),
          //       16.verticalSpace,
          //       // const HalfStepIndicator(index: 10, totalSteps: 10),
          //       // 24.verticalSpace,
          //     ],
          //   ),
          // ),
        );
      },
    );
  }
}

// class NetworkVideoPreviewWidget extends StatefulWidget {
//   final String videoUrl;
//   final double height;
//   final double width;
class DownloadIntroVideoButton extends StatefulWidget {
  final File? videoFile;
  final String? remoteVideoUrl;

  const DownloadIntroVideoButton({
    super.key,
    this.videoFile,
    this.remoteVideoUrl,
  });

  bool get hasSource => videoFile != null || remoteVideoUrl != null;

  @override
  State<DownloadIntroVideoButton> createState() =>
      _DownloadIntroVideoButtonState();
}

class _DownloadIntroVideoButtonState extends State<DownloadIntroVideoButton> {
  static final Dio _dio = Dio();
  static const MethodChannel _channel = MethodChannel('introductory_video');
  bool _isDownloading = false;

  Future<void> _handleDownload() async {
    await Permission.storage.request();
    await Permission.photos.request();
    if (_isDownloading || !widget.hasSource) return;
    setState(() => _isDownloading = true);
    log('✅ Download started');

    String? videoPath;
    bool deleteTempFile = false;

    try {
      if (widget.videoFile != null) {
        log('📁 Using local video file');
        videoPath = widget.videoFile!.path;
        log('  - Video path: $videoPath');

        // Verify file exists
        final fileExists = await File(videoPath).exists();
        log('  - File exists: $fileExists');
        if (!fileExists) {
          throw Exception('Video file not found');
        }

        final fileSize = await File(videoPath).length();
        log('  - File size: ${fileSize} bytes');
      } else if (widget.remoteVideoUrl != null) {
        log('🌐 Downloading remote video');
        log('  - URL: ${widget.remoteVideoUrl}');
        videoPath = await _downloadRemoteVideo(widget.remoteVideoUrl!);
        deleteTempFile = true;
        log('  - Downloaded to: $videoPath');
      }

      if (videoPath == null || videoPath.isEmpty) {
        log('❌ Video path is null or empty');
        throw Exception('Video not available');
      }

      // Verify file exists before saving
      final file = File(videoPath);
      final fileExists = await file.exists();
      log('📋 Verifying file before saving');
      log('  - File path: $videoPath');
      log('  - File exists: $fileExists');

      if (!fileExists) {
        log('❌ File does not exist at path: $videoPath');
        throw Exception('Video file not found');
      }

      final fileSize = await file.length();
      log('  - File size: $fileSize bytes');

      log('💾 Saving video to gallery...');
      final saved = await _saveVideoToGallery(videoPath);
      print("saved: $saved");

      if (saved) {
        log('✅ Video saved successfully');
        ShowAppMessage.showToast(
          AppLocalizations.of(context).bankDetailsVideoSavedToPhotos,
          type: ToastType.success,
        );
      } else {
        log('❌ Failed to save video (returned false)');
        ShowAppMessage.showToast(
          AppLocalizations.of(context).bankDetailsUnableToSaveVideo,
          type: ToastType.error,
        );
      }
    } catch (e) {
      print("error: $e");
      ShowAppMessage.showToast(
        AppLocalizations.of(context).bankDetailsVideoDownloadFailed,
        type: ToastType.error,
      );
    } finally {
      if (deleteTempFile && videoPath != null) {
        log('🧹 Cleaning up temporary file: $videoPath');
        try {
          final file = File(videoPath);
          if (await file.exists()) {
            await file.delete();
            log('  - Temporary file deleted');
          } else {
            log('  - Temporary file already deleted');
          }
        } catch (e) {
          log('  - Error deleting temp file: $e');
        }
      }

      if (mounted) {
        setState(() => _isDownloading = false);
        log('✅ Download process completed');
      }
    }
  }

  Future<String?> _downloadRemoteVideo(String url) async {
    log('📡 Starting remote video download');
    log('  - URL: $url');

    try {
      final directory = await getTemporaryDirectory();
      log('  - Temp directory: ${directory.path}');

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final target = File('${directory.path}/intro_video_$timestamp.mp4');
      log('  - Target path: ${target.path}');

      log('  - Starting download...');
      await _dio.download(
        url,
        target.path,
        onReceiveProgress: (received, total) {
          if (total > 0) {
            final progress = (received / total * 100).toStringAsFixed(1);
            log('  - Download progress: $progress% ($received/$total bytes)');
          }
        },
      );
      log('  - Download completed');

      // Verify download completed
      final exists = await target.exists();
      log('  - File exists after download: $exists');

      if (!exists) {
        log('❌ Downloaded file not found at: ${target.path}');
        throw Exception('Downloaded file not found');
      }

      final fileSize = await target.length();
      log('  - Downloaded file size: $fileSize bytes');
      log('✅ Remote video download successful');

      return target.path;
    } catch (e, stackTrace) {
      log('❌ Error downloading remote video: $e');
      log('  - Stack trace: $stackTrace');
      throw Exception('Failed to download video: $e');
    }
  }

  Future<bool> _saveVideoToGallery(String path) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'saveIntroductoryVideo',
        {'path': path},
      );
      return result == true;
    } on PlatformException catch (e) {
      debugPrint('Platform error saving video: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      debugPrint('Error saving video: $e');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.hasSource && !_isDownloading;

    return InkWell(
      borderRadius: BorderRadius.circular(8.r),
      onTap: isEnabled ? _handleDownload : null,
      child: Row(
        children: [
          SvgPicture.asset(ImagePath.downloadIcon, height: 20.h, width: 20.w),
          8.horizontalSpace,
          Text(
            AppLocalizations.of(context).bankDetailsDownload,
            style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
          ),
        ],
      ),
    );
  }
}

//
//   const NetworkVideoPreviewWidget({
//     Key? key,
//     required this.videoUrl,
//     required this.height,
//     required this.width,
//   }) : super(key: key);
//
//   @override
//   State<NetworkVideoPreviewWidget> createState() => _NetworkVideoPreviewWidgetState();
// }
//
// class _NetworkVideoPreviewWidgetState extends State<NetworkVideoPreviewWidget> {
//   late VideoPlayerController _controller;
//   bool _isInitialized = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _controller = VideoPlayerController.network(widget.videoUrl)
//       ..initialize().then((_) {
//         setState(() {
//           _isInitialized = true;
//         });
//       });
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: widget.height,
//       width: widget.width,
//       decoration: BoxDecoration(
//         color: Colors.black12,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: _isInitialized
//           ? ClipRRect(
//         borderRadius: BorderRadius.circular(12),
//         child: AspectRatio(
//           aspectRatio: _controller.value.aspectRatio,
//           child: VideoPlayer(_controller),
//         ),
//       )
//           : const Center(
//         child: CircularProgressIndicator(),
//       ),
//     );
//   }
// }

class VideoPreviewWithControls extends StatefulWidget {
  final File? videoFile;
  final String? videoUrl;
  final double height;
  final double width;

  const VideoPreviewWithControls({
    Key? key,
    this.videoFile,
    this.videoUrl,
    required this.height,
    required this.width,
  }) : super(key: key);

  @override
  State<VideoPreviewWithControls> createState() =>
      _VideoPreviewWithControlsState();
}

class _VideoPreviewWithControlsState extends State<VideoPreviewWithControls> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  void _initializeVideo() {
    if (widget.videoFile != null) {
      _controller = VideoPlayerController.file(widget.videoFile!)
        ..initialize().then((_) {
          setState(() {
            _isInitialized = true;
          });
        });
    } else if (widget.videoUrl != null) {
      _controller = VideoPlayerController.network(widget.videoUrl!)
        ..initialize().then((_) {
          setState(() {
            _isInitialized = true;
          });
        });
    }

    _controller.addListener(() {
      final isPlaying = _controller.value.isPlaying;
      if (isPlaying != _isPlaying) {
        setState(() {
          _isPlaying = isPlaying;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
      } else {
        _controller.play();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      width: widget.width,
      // margin: EdgeInsets.symmetric(horizontal: 20.w),
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (_isInitialized)
              // Use SizedBox to force the exact dimensions
              SizedBox(
                height: widget.height,
                width: widget.width,
                child: FittedBox(
                  fit: BoxFit.cover, // This will cover the entire container
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: _controller.value.size.width,
                    height: _controller.value.size.height,
                    child: VideoPlayer(_controller),
                  ),
                ),
              )
            else
              Center(child: LoadingIndicator()),

            // Play/Pause overlay
            if (_isInitialized)
              Positioned.fill(
                child: GestureDetector(
                  onTap: _togglePlayPause,
                  child: Container(
                    color: Colors.transparent,
                    child: Center(
                      child: AnimatedOpacity(
                        opacity: !_isPlaying ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 300),
                        child: Container(
                          height: 60.h,
                          width: 60.w,
                          // decoration: BoxDecoration(
                          //   color: Colors.black54,
                          //   shape: BoxShape.circle,
                          // ),
                          child: Center(
                            child:
                                _isPlaying
                                    ? Icon(
                                      Icons.pause,
                                      color: Colors.white,
                                      size: 40.h,
                                    )
                                    : SvgPicture.asset(
                                      'assets/profile/Svg/play.svg',
                                      height: 40.h,
                                      width: 40.w,
                                      colorFilter: const ColorFilter.mode(
                                        Colors.white,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // Video progress bar at bottom (uncomment if needed)
            // if (_isInitialized)
            //   Positioned(
            //     bottom: 0,
            //     left: 0,
            //     right: 0,
            //     child: VideoProgressIndicator(
            //       _controller,
            //       allowScrubbing: true,
            //       padding: EdgeInsets.symmetric(vertical: 8.h),
            //       colors: VideoProgressColors(
            //         playedColor: Theme.of(context).primaryColor,
            //         bufferedColor: Colors.grey.shade300,
            //         backgroundColor: Colors.grey.shade200,
            //       ),
            //     ),
            //   ),
          ],
        ),
      ),
    );
  }
}
