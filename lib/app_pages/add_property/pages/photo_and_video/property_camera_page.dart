import 'dart:io';
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart';

import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:revun/app_pages/add_property/pages/photo_and_video/review_photos_page.dart';

enum CameraMode { photo, video }

class PropertyCameraPage extends StatefulWidget {
  final CameraMode mode;

  final bool navigateToReview;
  final List<String>? initialPhotos;
  final bool isEditMode;

  const PropertyCameraPage({
    super.key,
    this.mode = CameraMode.photo,
    this.navigateToReview = true,
    this.initialPhotos,
    this.isEditMode = false,
  });

  @override
  State<PropertyCameraPage> createState() => _PropertyCameraPageState();
}

class _PropertyCameraPageState extends State<PropertyCameraPage>
    with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription>? cameras;
  bool _isFlashOn = false;
  bool _isRecording = false;
  bool _showTips = true;
  List<String> _currentPhotos = [];

  bool _isCameraAvailable = false;

  @override
  void initState() {
    super.initState();
    _currentPhotos =
        widget.initialPhotos != null ? List.from(widget.initialPhotos!) : [];
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showTips = false;
        });
      }
    });
  }

  Future<void> _initCamera() async {
    try {
      cameras = await availableCameras();
      if (cameras == null || cameras!.isEmpty) {
        if (mounted) {
          setState(() {
            _isCameraAvailable = false;
          });
        }
        return;
      }

      final backCam = cameras!.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
        orElse: () => cameras!.first,
      );

      _controller = CameraController(
        backCam,
        ResolutionPreset.high,
        enableAudio: widget.mode == CameraMode.video,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _controller!.initialize();
      if (mounted) {
        setState(() {
          _isCameraAvailable = true;
        });
      }
    } catch (e) {
      debugPrint("Camera initialization failed: $e");
      if (mounted) {
        setState(() {
          _isCameraAvailable = false;
        });
      }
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

  Future<void> _capturePhoto() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
    );

    try {
      final file = await _controller!.takePicture().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Camera capture timed out');
        },
      );

      if (mounted) {
        Navigator.of(context).pop(); // Close loading
        setState(() {
          _currentPhotos.add(file.path);
        });

        if (widget.navigateToReview) {
          // Release camera before navigating
          await _controller?.dispose();
          _controller = null;

          // Go to Review Page
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => ReviewPhotosPage(
                    initialPhotos: _currentPhotos,
                    isEditMode: widget.isEditMode,
                  ),
            ),
          );

          // Re-init camera when coming back
          if (mounted) {
            await _initCamera();
          }

          if (result != null && result is List<String> && mounted) {
            Navigator.pop(context, result);
          }
        } else {
          // Return the full updated list
          Navigator.pop(context, _currentPhotos);
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // Close loading
      }
      debugPrint('Error capturing photo: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to capture photo: $e')));
    }
  }

  Future<void> _startVideoRecording() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    if (_isRecording) return;

    try {
      await _controller!.startVideoRecording();
      setState(() {
        _isRecording = true;
      });
    } catch (e) {
      debugPrint('Error starting video: $e');
    }
  }

  Future<void> _stopVideoRecording() async {
    if (_controller == null || !_isRecording) return;

    try {
      final file = await _controller!.stopVideoRecording();
      setState(() {
        _isRecording = false;
      });
      if (mounted) {
        Navigator.pop(context, [file.path]);
      }
    } catch (e) {
      debugPrint('Error stopping video: $e');
    }
  }

  void _onCapturePressed() {
    if (widget.mode == CameraMode.photo) {
      _capturePhoto();
    } else {
      if (_isRecording) {
        _stopVideoRecording();
      } else {
        _startVideoRecording();
      }
    }
  }

  void _onGalleryPressed() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => _GalleryPickerSheet(
            preselectedPaths: _currentPhotos,
            onImagesSelected: (paths) async {
              Navigator.pop(context); // Close bottom sheet

              setState(() {
                _currentPhotos = paths;
              });

              if (paths.isNotEmpty) {
                if (widget.navigateToReview) {
                  // Release camera before navigating
                  await _controller?.dispose();
                  _controller = null;

                  // Go to Review Page
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => ReviewPhotosPage(
                            initialPhotos: paths,
                            isEditMode: widget.isEditMode,
                          ),
                    ),
                  );

                  // Re-init camera when coming back
                  if (mounted) {
                    await _initCamera();
                  }

                  if (result != null && result is List<String> && mounted) {
                    Navigator.pop(context, result);
                  }
                } else {
                  // Return selection
                  Navigator.pop(context, paths);
                }
              }
            },
          ),
    );
  }

  Future<void> _onFileExplorerPressed() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.image,
    );

    if (result != null && result.files.isNotEmpty) {
      final paths =
          result.files
              .where((f) => f.path != null)
              .map((f) => f.path!)
              .toList();

      if (paths.isNotEmpty && mounted) {
        setState(() {
          _currentPhotos = paths;
        });

        if (widget.navigateToReview) {
          // Release camera before navigating
          await _controller?.dispose();
          _controller = null;

          // Go to Review Page
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => ReviewPhotosPage(
                    initialPhotos: paths,
                    isEditMode: widget.isEditMode,
                  ),
            ),
          );

          // Re-init camera when coming back
          if (mounted) {
            await _initCamera();
          }

          if (result != null && result is List<String> && mounted) {
            Navigator.pop(context, result);
          }
        } else {
          Navigator.pop(context, paths);
        }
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
          if (_controller != null &&
              _controller!.value.isInitialized &&
              _controller!.value.previewSize != null)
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
                  AppLocalizations.of(context).propertyCameraNotAvailable,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),

          // Blue frame overlay
          Positioned(
            top: 120.h,
            left: 16.w,
            right: 16.w,
            bottom: 140.h,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 3),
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
                  AppLocalizations.of(context).propertyCameraAddPhoto,
                  style: AppTextStyleSU.semiBold16(Colors.white),
                ),
                GestureDetector(
                  onTap: _toggleFlash,
                  child: SvgIcon(
                    assetPath:
                        _isFlashOn ? ImagePath.flashON : ImagePath.flashOFF,
                    height: 24.h,
                    width: 24.w,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Tips overlay
          if (_showTips)
            Positioned(
              bottom: 200.h,
              left: 20.w,
              right: 20.w,
              child: Container(
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24.r),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Spacer(),
                        Text(
                          AppLocalizations.of(context).propertyCameraTipsTitle,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _showTips = false;
                            });
                          },
                          child: SvgIcon(
                            assetPath: ImagePath.closeIcon,
                            height: 16.h,
                            width: 16.w,
                            color: AppColors.primaryColor,
                          ),
                        ),
                      ],
                    ),
                    16.verticalSpace,
                    _buildTipItem(
                      AppLocalizations.of(context).propertyCameraTipLighting,
                    ),
                    8.verticalSpace,
                    _buildTipItem(
                      AppLocalizations.of(context).propertyCameraTipSteady,
                    ),
                  ],
                ),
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
                // Capture button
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
                      decoration: BoxDecoration(
                        color: _isRecording ? Colors.red : Colors.white,
                        shape:
                            widget.mode == CameraMode.video && _isRecording
                                ? BoxShape.rectangle
                                : BoxShape.circle,
                        borderRadius:
                            widget.mode == CameraMode.video && _isRecording
                                ? BorderRadius.circular(8.r)
                                : null,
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

  Widget _buildTipItem(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("•  ", style: AppTextStyleSU.regular14(AppColors.primaryText)),
        Expanded(
          child: Text(
            text,
            style: AppTextStyleSU.regular14(
              AppColors.primaryText,
              textHeight: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}

// Gallery Picker Bottom Sheet
class _GalleryPickerSheet extends StatefulWidget {
  final Function(List<String>) onImagesSelected;
  final List<String> preselectedPaths;

  const _GalleryPickerSheet({
    required this.onImagesSelected,
    this.preselectedPaths = const [],
  });

  @override
  State<_GalleryPickerSheet> createState() => _GalleryPickerSheetState();
}

class _GalleryPickerSheetState extends State<_GalleryPickerSheet> {
  List<AssetEntity> _assets = [];
  List<AssetPathEntity> _albums = [];
  AssetPathEntity? _selectedAlbum;
  final Set<AssetEntity> _selectedAssets = {};
  final Set<String> _externalSelectedPaths = {};
  final Map<String, Uint8List> _thumbnailCache =
      {}; // Thumbnail cache for faster loading

  bool _isLoading = true;
  bool _isSelectionMode = false; // Track if in selection mode
  int _currentTab = 0; // 0 = Recent, 1 = Albums

  @override
  void initState() {
    super.initState();
    _externalSelectedPaths.addAll(widget.preselectedPaths);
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

    final albums = await PhotoManager.getAssetPathList(type: RequestType.image);

    if (albums.isNotEmpty) {
      final recentAlbum = albums.first;
      final assets = await recentAlbum.getAssetListRange(start: 0, end: 100);

      // Show grid immediately - thumbnails load lazily per item
      setState(() {
        _albums = albums;
        _assets = assets;
        _isLoading = false;
      });

      // Match preselected assets in background
      _matchPreselectedAssets();
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Match preselected paths to assets in background (non-blocking)
  Future<void> _matchPreselectedAssets() async {
    if (_externalSelectedPaths.isEmpty) return;

    for (final asset in _assets) {
      final file = await asset.file;
      if (file != null && _externalSelectedPaths.contains(file.path)) {
        if (mounted) {
          setState(() {
            _selectedAssets.add(asset);
            _externalSelectedPaths.remove(file.path);
            if (_selectedAssets.isNotEmpty) {
              _isSelectionMode = true;
            }
          });
        }
      }
    }
  }

  Future<void> _loadAlbumAssets(AssetPathEntity album) async {
    setState(() {
      _isLoading = true;
      _selectedAlbum = album;
      _currentTab = 0; // Switch back to "Recent" (now showing album content)
    });

    final assets = await album.getAssetListRange(start: 0, end: 100);

    // Show grid immediately - thumbnails load lazily per item
    setState(() {
      _assets = assets;
      _isLoading = false;
    });
  }

  void _toggleSelection(AssetEntity asset) {
    setState(() {
      if (_selectedAssets.contains(asset)) {
        _selectedAssets.remove(asset);
        // Also ensure we remove it from external if it somehow was there (unlikely if we moved it)
      } else {
        _selectedAssets.add(asset);
      }
    });
  }

  Future<void> _confirmSelection() async {
    final List<String> paths = [];

    // Add external paths (ones we didn't find in the gallery grid)
    paths.addAll(_externalSelectedPaths);

    // Add selected assets
    for (final asset in _selectedAssets) {
      final file = await asset.file;
      if (file != null) {
        paths.add(file.path);
      }
    }
    widget.onImagesSelected(paths);
  }

  int get _totalSelectedCount =>
      _selectedAssets.length + _externalSelectedPaths.length;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75, // Reduced by 15%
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
                      // Center Content
                      Center(
                        child:
                            _isSelectionMode
                                // Selection mode: show count
                                ? Text(
                                  '$_totalSelectedCount selected',
                                  style: AppTextStyleSU.semiBold16(
                                    AppColors.primaryText,
                                  ),
                                )
                                : _selectedAlbum != null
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
                                // Normal mode: show tabs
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
                                        ).propertyCameraTabRecent,
                                        0,
                                      ),
                                      _buildTabButton(
                                        AppLocalizations.of(
                                          context,
                                        ).propertyCameraTabAlbums,
                                        1,
                                      ),
                                    ],
                                  ),
                                ),
                      ),

                      // Left Content (Close button in selection mode)
                      if (_isSelectionMode)
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: GestureDetector(
                              onTap: () {
                                // Clear all selections and exit selection mode
                                setState(() {
                                  _selectedAssets.clear();
                                  _isSelectionMode = false;
                                });
                              },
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
                            onTap:
                                _isSelectionMode && _totalSelectedCount >= 5
                                    ? _confirmSelection
                                    : null,
                            child: Icon(
                              Icons.chevron_right,
                              size: 28.w,
                              color:
                                  _isSelectionMode && _totalSelectedCount >= 5
                                      ? AppColors
                                          .primaryColor // Dark blue when enabled
                                      : const Color(
                                        0xFFB0B0B0,
                                      ), // Grey when disabled
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              16.verticalSpace,
              // Content - Albums grid or Photos Grid
              Expanded(
                child:
                    _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _currentTab == 1
                        // Albums view
                        ? _albums.isEmpty
                            ? Center(
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).propertyCameraNoAlbums,
                                style: AppTextStyleSU.regular16(
                                  AppColors.lightText,
                                ),
                              ),
                            )
                            : GridView.builder(
                              controller: scrollController,
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                              return FutureBuilder<File?>(
                                                future:
                                                    snapshot.data!.first.file,
                                                builder: (
                                                  context,
                                                  fileSnapshot,
                                                ) {
                                                  if (fileSnapshot.hasData &&
                                                      fileSnapshot.data !=
                                                          null) {
                                                    return ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12.r,
                                                          ),
                                                      child: Image.file(
                                                        fileSnapshot.data!,
                                                        width: double.infinity,
                                                        fit: BoxFit.cover,
                                                      ),
                                                    );
                                                  }
                                                  return Container(
                                                    decoration: BoxDecoration(
                                                      color: Colors.grey[300],
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12.r,
                                                          ),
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
                        // Recent/Photo grid view
                        : _assets.isEmpty
                        ? Center(
                          child: Text(
                            AppLocalizations.of(context).propertyCameraNoPhotos,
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
                            final isSelected = _selectedAssets.contains(asset);

                            return GestureDetector(
                              onTap:
                                  _isSelectionMode
                                      ? () => _toggleSelection(asset)
                                      : null, // Single tap does nothing in normal mode
                              onLongPress: () {
                                // Long-press enters selection mode and selects this image
                                HapticFeedback.mediumImpact();
                                setState(() {
                                  _isSelectionMode = true;
                                  _selectedAssets.add(asset);
                                });
                              },
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  // Thumbnail - lazy load with FutureBuilder
                                  _thumbnailCache.containsKey(asset.id)
                                      ? Image.memory(
                                        _thumbnailCache[asset.id]!,
                                        fit: BoxFit.cover,
                                        gaplessPlayback: true,
                                      )
                                      : FutureBuilder<Uint8List?>(
                                        future: asset.thumbnailDataWithSize(
                                          const ThumbnailSize(200, 200),
                                          quality: 80,
                                        ),
                                        builder: (context, snapshot) {
                                          if (snapshot.hasData &&
                                              snapshot.data != null) {
                                            // Cache the thumbnail
                                            _thumbnailCache[asset.id] =
                                                snapshot.data!;
                                            return Image.memory(
                                              snapshot.data!,
                                              fit: BoxFit.cover,
                                              gaplessPlayback: true,
                                            );
                                          }
                                          // Loading placeholder
                                          return Container(
                                            color: Colors.grey[300],
                                            child: Center(
                                              child: SizedBox(
                                                width: 20.w,
                                                height: 20.h,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: Colors.grey[400],
                                                    ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                  // Selection indicator - only show in selection mode
                                  if (_isSelectionMode)
                                    Positioned(
                                      top: 8.h,
                                      left: 8.w,
                                      child: AnimatedScale(
                                        scale: 1.0,
                                        duration: const Duration(
                                          milliseconds: 200,
                                        ),
                                        child: Container(
                                          width: 24.w,
                                          height: 24.h,
                                          decoration: BoxDecoration(
                                            color:
                                                isSelected
                                                    ? AppColors.primaryColor
                                                    : Colors.white.withValues(
                                                      alpha: 0.8,
                                                    ),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color:
                                                  isSelected
                                                      ? AppColors.primaryColor
                                                      : Colors.grey,
                                              width: 2,
                                            ),
                                          ),
                                          child:
                                              isSelected
                                                  ? Icon(
                                                    Icons.check,
                                                    size: 16.w,
                                                    color: Colors.white,
                                                  )
                                                  : null,
                                        ),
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
          boxShadow:
              isSelected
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
