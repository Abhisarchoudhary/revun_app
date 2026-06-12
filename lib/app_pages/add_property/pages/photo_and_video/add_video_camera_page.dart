import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:image_picker/image_picker.dart';

class AddVideoCameraPage extends StatefulWidget {
  const AddVideoCameraPage({super.key});

  @override
  State<AddVideoCameraPage> createState() => _AddVideoCameraPageState();
}

class _AddVideoCameraPageState extends State<AddVideoCameraPage>
    with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription>? cameras;
  bool _isFlashOn = false;
  bool _isRecording = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      cameras = await availableCameras();
      if (cameras == null || cameras!.isEmpty) {
        return;
      }

      final backCam = cameras!.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
        orElse: () => cameras!.first,
      );

      _controller = CameraController(
        backCam,
        ResolutionPreset.high,
        enableAudio: true,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      await _controller!.initialize();
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint("Camera initialization failed: $e");
    }
  }

  Future<void> _toggleFlash() async {
    if (_controller == null) return;
    setState(() {
      _isFlashOn = !_isFlashOn;
    });
    await _controller!.setFlashMode(
      _isFlashOn ? FlashMode.torch : FlashMode.off,
    );
  }

  Future<void> _startRecording() async {
    if (_controller == null || _controller!.value.isRecordingVideo) return;

    try {
      await _controller!.startVideoRecording();
      setState(() {
        _isRecording = true;
      });
    } catch (e) {
      debugPrint('Error starting video recording: $e');
    }
  }

  Future<void> _stopRecording() async {
    if (_controller == null || !_controller!.value.isRecordingVideo) return;

    try {
      final XFile videoFile = await _controller!.stopVideoRecording();
      setState(() {
        _isRecording = false;
      });

      // Return the recorded video file path to previous screen
      Navigator.pop(context, videoFile.path);
    } catch (e) {
      debugPrint('Error stopping video recording: $e');
    }
  }

  void _onCapturePressed() {
    if (_isRecording) {
      _stopRecording();
    } else {
      _startRecording();
    }
  }

  void _onGalleryPressed() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _VideoGalleryPickerSheet(
        onVideoSelected: (path) async {
          Navigator.pop(context); // Close bottom sheet
          
          if (path.isNotEmpty) {
            // Validate file extension
            final String extension = path.split('.').last.toLowerCase();
            const allowedExtensions = ['mp4', 'mov', 'm4v'];
            if (!allowedExtensions.contains(extension)) {
              ShowAppMessage.showToast(
                "Unsupported video format: .$extension",
                type: ToastType.error,
              );
              return;
            }
            Navigator.pop(context, path);
          }
        },
      ),
    );
  }

  Future<void> _onFileExplorerPressed() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.video,
    );

    if (result != null && result.files.isNotEmpty) {
      final path = result.files.first.path;
      if (path != null && mounted) {
        // Validate file extension
        final String extension = path.split('.').last.toLowerCase();
        // Allow mp4 and mov
        const allowedExtensions = ['mp4', 'mov'];
        if (!allowedExtensions.contains(extension)) {
          ShowAppMessage.showToast(
             "Unsupported video format: .$extension. Please use MP4 or MOV.",
            type: ToastType.error,
          );
          return;
        }
        Navigator.pop(context, path);
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camera preview or Placeholder
          if (_controller != null && _controller!.value.isInitialized)
            SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _controller!.value.previewSize!.height,
                  height: _controller!.value.previewSize!.width,
                  child: CameraPreview(_controller!),
                ),
              ),
            )
          else
            Container(
              color: Colors.black,
              child: Center(
                child: Text(
                  AppLocalizations.of(context).addPropertyCameraNotAvailable,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),

          // White frame overlay (border around camera preview)
          Positioned(
            top: 120.h,
            left: 16.w,
            right: 16.w,
            bottom: 140.h,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.white,
                  width: 3,
                ),
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          ),

          // App bar
          Positioned(
            top: 50.h,
            left: 16.w,
            right: 16.w,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: SvgIcon(
                    assetPath: ImagePath.backThemeIcon,
                    height: 24.h,
                    width: 24.w,
                    color: Colors.white,
                  ),
                ),
                Text(
                  AppLocalizations.of(context).addPropertyAddVideo,
                  style: AppTextStyleSU.semiBold16(Colors.white),
                ),
                GestureDetector(
                  onTap: _toggleFlash,
                  child: SvgIcon(
                    assetPath: _isFlashOn
                        ? ImagePath.flashON
                        : ImagePath.flashOFF,
                    height: 24.h,
                    width: 24.w,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Bottom controls
          Positioned(
            bottom: 40.h,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Gallery button
                GestureDetector(
                  onTap: _onGalleryPressed,
                  child: SvgIcon(
                    assetPath: ImagePath.galleryIcon,
                    height: 32.h,
                    width: 32.w,
                    color: Colors.white,
                  ),
                ),
                // Record button with red dot
                GestureDetector(
                  onTap: _onCapturePressed,
                  child: Container(
                    width: 72.w,
                    height: 72.h,
                    padding: EdgeInsets.all(6.w),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.3),
                      shape: BoxShape.circle,
                    ),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Container(
                          width: _isRecording ? 48.w : 32.w,
                          height: _isRecording ? 48.h : 32.h,
                          decoration: const BoxDecoration(
                            color: Color(0xFFEA4444), // Red dot/circle
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // File explorer button
                GestureDetector(
                  onTap: _onFileExplorerPressed,
                  child: SvgIcon(
                    assetPath: ImagePath.folderIcon,
                    height: 32.h,
                    width: 32.w,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Video Gallery Picker Bottom Sheet
class _VideoGalleryPickerSheet extends StatefulWidget {
  final Function(String) onVideoSelected;

  const _VideoGalleryPickerSheet({
    required this.onVideoSelected,
  });

  @override
  State<_VideoGalleryPickerSheet> createState() => _VideoGalleryPickerSheetState();
}

class _VideoGalleryPickerSheetState extends State<_VideoGalleryPickerSheet> {
  List<AssetEntity> _assets = [];
  List<AssetPathEntity> _albums = [];
  AssetPathEntity? _selectedAlbum;
  AssetEntity? _selectedAsset;
  bool _isLoading = true;
  bool _isSelectionMode = false;
  int _currentTab = 0; // 0 = Recent, 1 = Albums

  @override
  void initState() {
    super.initState();
    _loadAssets();
  }

  Future<void> _loadAssets() async {
    final permission = await PhotoManager.requestPermissionExtend();
    if (!permission.isAuth) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    final albums = await PhotoManager.getAssetPathList(
      type: RequestType.video,
    );

    if (albums.isNotEmpty) {
      final recentAlbum = albums.first;
      final assets = await recentAlbum.getAssetListRange(start: 0, end: 100);

      setState(() {
        _albums = albums;
        _assets = assets;
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadAlbumAssets(AssetPathEntity album) async {
    setState(() {
      _isLoading = true;
      _selectedAlbum = album;
      _currentTab = 0; // Switch back to "Recent" (now showing album content)
    });

    final assets = await album.getAssetListRange(start: 0, end: 100);
    
    setState(() {
      _assets = assets;
      _isLoading = false;
    });
  }

  void _selectVideo(AssetEntity asset) {
    setState(() {
      if (_selectedAsset == asset) {
        _selectedAsset = null;
      } else {
        _selectedAsset = asset;
      }
    });
  }

  Future<void> _confirmSelection() async {
    if (_selectedAsset != null) {
      final file = await _selectedAsset!.file;
      if (file != null) {
        widget.onVideoSelected(file.path);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
          ),
          child: Column(
            children: [
              // Drag handle
              Container(
                margin: EdgeInsets.symmetric(vertical: 12.h),
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              // Header
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: SizedBox(
                  height: 48.h,
                  child: Stack(
                    children: [
                      // Center Content (Tabs or Album name - always visible)
                      Center(
                        child: _selectedAlbum != null
                            // Show album name with back button
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _selectedAlbum = null;
                                        _loadAssets(); // Reload all recent
                                      });
                                    },
                                    child: Icon(
                                      Icons.arrow_back_ios,
                                      size: 16.w,
                                      color: AppColors.primaryColor,
                                    ),
                                  ),
                                  4.horizontalSpace,
                                  Text(
                                    _selectedAlbum!.name,
                                    style: AppTextStyleSU.semiBold16(
                                      AppColors.primaryText,
                                    ),
                                  ),
                                ],
                              )
                            // Show tabs
                            : Container(
                                padding: EdgeInsets.all(4.w),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F4F6),
                                  borderRadius: BorderRadius.circular(24.r),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildTabButton(
                                      AppLocalizations.of(
                                        context,
                                      ).addPropertyRecent,
                                      0,
                                    ),
                                    _buildTabButton(
                                      AppLocalizations.of(
                                        context,
                                      ).addPropertyAlbums,
                                      1,
                                    ),
                                  ],
                                ),
                              ),
                      ),
                      
                      // Left Content (Close button when selecting)
                      if (_selectedAsset != null)
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Icon(
                                Icons.close,
                                size: 24.w,
                                color: AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ),

                      // Right Content (Arrow)
                      Positioned(
                        right: 0,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: GestureDetector(
                            onTap: _selectedAsset != null
                                ? _confirmSelection
                                : null,
                            child: Icon(
                              Icons.chevron_right,
                              size: 28.w,
                              color: _selectedAsset != null
                                  ? AppColors.primaryColor // Dark blue when enabled
                                  : const Color(0xFFB0B0B0), // Grey when disabled
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              16.verticalSpace,
              // Content - Albums list or Video Grid
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _currentTab == 1
                        // Albums view
                        ? _albums.isEmpty
                            ? Center(
                                child: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).addPropertyNoAlbumsFound,
                                  style: AppTextStyleSU.regular16(
                                    AppColors.lightText,
                                  ),
                                ),
                              )
                            : GridView.builder(
                                controller: scrollController,
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 16.h,
                                  crossAxisSpacing: 16.w,
                                  childAspectRatio: 0.85,
                                ),
                                itemCount: _albums.length,
                                itemBuilder: (context, index) {
                                  final album = _albums[index];
                                  return GestureDetector(
                                    onTap: () => _loadAlbumAssets(album),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Album thumbnail
                                        Expanded(
                                          child: FutureBuilder<List<AssetEntity>>(
                                            future: album.getAssetListRange(
                                              start: 0,
                                              end: 1,
                                            ),
                                            builder: (context, snapshot) {
                                              if (snapshot.hasData &&
                                                  snapshot.data!.isNotEmpty) {
                                                return FutureBuilder<Uint8List?>(
                                                  future: snapshot.data!.first
                                                      .thumbnailDataWithSize(
                                                    const ThumbnailSize(300, 300),
                                                  ),
                                                  builder: (context, thumbSnapshot) {
                                                    if (thumbSnapshot.hasData &&
                                                        thumbSnapshot.data != null) {
                                                      return ClipRRect(
                                                        borderRadius:
                                                            BorderRadius.circular(12.r),
                                                        child: Image.memory(
                                                          thumbSnapshot.data!,
                                                          width: double.infinity,
                                                          fit: BoxFit.cover,
                                                        ),
                                                      );
                                                    }
                                                    return Container(
                                                      decoration: BoxDecoration(
                                                        color: Colors.grey[300],
                                                        borderRadius:
                                                            BorderRadius.circular(12.r),
                                                      ),
                                                      child: const Center(
                                                        child: Icon(
                                                          Icons.folder,
                                                          size: 40,
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                );
                                              }
                                              return Container(
                                                decoration: BoxDecoration(
                                                  color: Colors.grey[300],
                                                  borderRadius:
                                                      BorderRadius.circular(12.r),
                                                ),
                                                child: const Center(
                                                  child: Icon(
                                                    Icons.folder,
                                                    size: 40,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                        8.verticalSpace,
                                        // Album name
                                        Text(
                                          album.name,
                                          style: AppTextStyleSU.semiBold14(
                                            AppColors.primaryText,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              )
                        // Recent/Video grid view
                        : _assets.isEmpty
                            ? Center(
                                child: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).addPropertyNoVideosFound,
                                  style: AppTextStyleSU.regular16(
                                    AppColors.lightText,
                                  ),
                                ),
                              )
                            : GridView.builder(
                            controller: scrollController,
                            padding: EdgeInsets.symmetric(horizontal: 4.w),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 4.h,
                              crossAxisSpacing: 4.w,
                            ),
                            itemCount: _assets.length,
                            itemBuilder: (context, index) {
                              final asset = _assets[index];
                              final isSelected = _selectedAsset == asset;

                                return GestureDetector(
                                onTap: _isSelectionMode ? () => _selectVideo(asset) : null,
                                onLongPress: () {
                                  HapticFeedback.mediumImpact();
                                  setState(() {
                                    _isSelectionMode = true;
                                    _selectVideo(asset);
                                  });
                                },
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    // Thumbnail
                                    FutureBuilder<Uint8List?>(
                                      future: asset.thumbnailDataWithSize(
                                        const ThumbnailSize(200, 200),
                                      ),
                                      builder: (context, snapshot) {
                                        if (snapshot.hasData &&
                                            snapshot.data != null) {
                                          return Stack(
                                            fit: StackFit.expand,
                                            children: [
                                              Image.memory(
                                                snapshot.data!,
                                                fit: BoxFit.cover,
                                              ),
                                              // Video duration indicator
                                              Positioned(
                                                bottom: 4.h,
                                                right: 4.w,
                                                child: Container(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 4.w,
                                                    vertical: 2.h,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.black54,
                                                    borderRadius: BorderRadius.circular(4.r),
                                                  ),
                                                  child: Text(
                                                    _formatDuration(asset.videoDuration),
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 10.sp,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          );
                                        }
                                        return Container(
                                          color: Colors.grey[300],
                                          child: const Center(
                                            child: Icon(Icons.videocam, color: Colors.grey),
                                          ),
                                        );
                                      },
                                    ),
                                    // Selection indicator - on LEFT side
                                    if (_isSelectionMode)
                                      Positioned(
                                        top: 8.h,
                                        left: 8.w,
                                        child: Container(
                                          width: 24.w,
                                          height: 24.h,
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? AppColors.primaryColor
                                                : Colors.white
                                                    .withValues(alpha: 0.8),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: isSelected
                                                  ? AppColors.primaryColor
                                                  : Colors.grey,
                                              width: 2,
                                            ),
                                          ),
                                          child: isSelected
                                              ? Icon(
                                                  Icons.check,
                                                  size: 16.w,
                                                  color: Colors.white,
                                                )
                                              : null,
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
              SizedBox(height: MediaQuery.of(context).padding.bottom),
            ],
          ),
        );
      },
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Widget _buildTabButton(String text, int index) {
    final isSelected = _currentTab == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentTab = index;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          text,
          style: AppTextStyleSU.semiBold14(
            isSelected ? Colors.white : AppColors.primaryColor,
          ),
        ),
      ),
    );
  }
}
