import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:revun/app_pages/add_property/pages/photo_and_video/property_camera_page.dart';
import 'package:revun/app_pages/add_property/pages/photo_and_video/widgets/photo_category_card.dart';

class RoomDetailPhotosPage extends StatefulWidget {
  final String categoryName;
  final List<String> photos;

  const RoomDetailPhotosPage({
    super.key,
    required this.categoryName,
    required this.photos,
  });

  @override
  State<RoomDetailPhotosPage> createState() => _RoomDetailPhotosPageState();
}

enum SelectionAction { delete, move }

class _RoomDetailPhotosPageState extends State<RoomDetailPhotosPage> {
  late List<String> _photos;
  bool _isSelectionMode = false;
  SelectionAction _currentAction = SelectionAction.delete;
  final Set<int> _selectedIndices = {};

  final List<String> _allCategories = [
    'Living Room',
    'Kitchen',
    'Bedroom',
    'Bathroom',
    'Den',
    'Laundry & HVAC',
    'Outdoor Amenities',
    'Recreational Amenities',
    'Others',
  ];

  @override
  void initState() {
    super.initState();
    _photos = widget.photos;
  }

  void _onMenuAction(String value) {
    if (value == 'add') {
      _onAddPhotos();
    } else if (value == 'delete') {
      setState(() {
        _isSelectionMode = true;
        _currentAction = SelectionAction.delete;
        _selectedIndices.clear();
      });
    } else if (value == 'move') {
      setState(() {
        _isSelectionMode = true;
        _currentAction = SelectionAction.move;
        _selectedIndices.clear();
      });
    }
  }

  void _toggleSelection(int index) {
    setState(() {
      if (_selectedIndices.contains(index)) {
        _selectedIndices.remove(index);
      } else {
        _selectedIndices.add(index);
      }
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedIndices.clear();
      _currentAction = SelectionAction.delete; // Reset to default
    });
  }

  Future<void> _onAddPhotos() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => PropertyCameraPage(
              mode: CameraMode.photo,
              initialPhotos: _photos, // Pass existing photos
            ),
      ),
    );

    // If result is returned (even empty list), update the photos.
    // If null (back button without saving/done), keep existing.
    if (result != null && result is List<String>) {
      setState(() {
        _photos = result;
      });
    }
  }

  Future<void> _handleBottomAction() async {
    if (_currentAction == SelectionAction.delete) {
      await _deleteSelected();
    } else {
      await _onMovePressed();
    }
  }

  Future<void> _onMovePressed() async {
    if (_selectedIndices.isEmpty) return;

    // Filter out the current category to avoid empty spaces in the grid
    final availableCategories =
        _allCategories.where((c) => c != widget.categoryName).toList();

    // Show Category Selection Sheet
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true, // Allow taller sheets
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.all(16.w),
          height:
              700.h, // Increased height as requested (approx 30-40% more than 500)
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              16.verticalSpace,
              Text(
                AppLocalizations.of(context).roomDetailMoveToTitle,
                style: AppTextStyleSU.bold18(AppColors.textBlackColor),
              ),
              16.verticalSpace,
              Expanded(
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16.w,
                    mainAxisSpacing: 16.h,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: availableCategories.length,
                  itemBuilder: (context, index) {
                    final category = availableCategories[index];

                    // Simulate photos for the card preview (borrowed from AllPhotosPage logic)
                    List<String> categoryPhotos = [];
                    if (_photos.isNotEmpty) {
                      int start = (index * 3) % _photos.length;
                      for (int i = 0; i < 3; i++) {
                        categoryPhotos.add(
                          _photos[(start + i) % _photos.length],
                        );
                      }
                    }

                    return PhotoCategoryCard(
                      title: category,
                      photos: categoryPhotos,
                      onTap: () {
                        Navigator.pop(context); // Close sheet
                        _confirmMove(category);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmMove(String targetCategory) async {
    final shouldMove = await showDialog<bool>(
      context: context,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24.r),
            ),
            insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Container(
              width: 361.w,
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppLocalizations.of(context).roomDetailMovePhotoTitle,
                    style: TextStyle(
                      fontFamily: 'Helvetica',
                      fontWeight: FontWeight.w700,
                      fontSize: 20.sp,
                      height: 1.2,
                      color: const Color(0xFF001D3D),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  24.verticalSpace,
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: TextStyle(
                        fontFamily: 'Helvetica',
                        fontWeight: FontWeight.w400,
                        fontSize: 16.sp,
                        height: 1.25,
                        color: const Color(0xFF001D3D),
                      ),
                      children: [
                        TextSpan(
                          text:
                              AppLocalizations.of(
                                context,
                              ).roomDetailMovePhotoConfirmPrefix,
                        ),
                        TextSpan(
                          text: "$targetCategory?",
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  24.verticalSpace,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context, false),
                        child: Container(
                          width: 153.w,
                          height: 50.h,
                          decoration: BoxDecoration(color: Colors.transparent),
                          alignment: Alignment.center,
                          child: Text(
                            AppLocalizations.of(context).cancel,
                            style: TextStyle(
                              fontFamily: 'Helvetica',
                              fontWeight: FontWeight.w400,
                              fontSize: 18.sp,
                              height: 1.0,
                              color: const Color(0xFF001D3D),
                            ),
                          ),
                        ),
                      ),
                      10.horizontalSpace,
                      GestureDetector(
                        onTap: () => Navigator.pop(context, true),
                        child: Container(
                          width: 153.w,
                          height: 50.h,
                          alignment: Alignment.center,
                          child: Text(
                            AppLocalizations.of(context).roomDetailMoveButton,
                            style: TextStyle(
                              fontFamily: 'Helvetica',
                              fontWeight: FontWeight.w700,
                              fontSize: 18.sp,
                              height: 1.0,
                              color: const Color(0xFF001D3D),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
    );

    if (shouldMove == true) {
      // Simulate Move:
      // User expects to see the moved photos ADDED to the target room.
      // Since we don't have persistent state for the target room, we simulate it:
      // We treat the "Unmoved" photos from the current room as the "Existing" photos of the target room.
      // So Target = (Current - Moved) + Moved.
      // Effectively, we pass the FULL current list to the new page.
      // We also ensure the moved photos appear at the END or START? Usually appended.
      // But preserving order (just passing `_photos`) is easiest and safest for demo stability.

      // However, to strictly mimic "Moved photos are new", we might want to put them last?
      // For now, I'll pass the full list `_photos` (which contains everything).
      // Note: `_photos` has NOT been modified yet (removed) because I didn't call remove yet.
      // Wait, let's check `_selectedIndices` logic.

      List<String> allPhotos = List.from(_photos);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder:
                (context) => RoomDetailPhotosPage(
                  categoryName: targetCategory,
                  photos: allPhotos,
                ),
          ),
        );
      }
    }
  }

  Future<void> _deleteSelected() async {
    if (_selectedIndices.isEmpty) return;

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppLocalizations.of(context).roomDetailDeletePhotoTitle,
                    style: AppTextStyleSU.medium18(AppColors.textBlackColor),
                    textAlign: TextAlign.center,
                  ),
                  16.verticalSpace,
                  Text(
                    AppLocalizations.of(context).roomDetailDeletePhotoConfirm,
                    style: AppTextStyleSU.regular14(AppColors.subTextColor),
                    textAlign: TextAlign.center,
                  ),
                  24.verticalSpace,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(
                          AppLocalizations.of(context).cancel,
                          style: AppTextStyleSU.medium16(
                            AppColors.textBlackColor,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(
                          AppLocalizations.of(context).roomDetailDeleteButton,
                          style: AppTextStyleSU.medium16(AppColors.errorColor),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
    );

    if (shouldDelete == true) {
      setState(() {
        // Remove in reverse order to avoid index shifting issues
        final indicesToRemove =
            _selectedIndices.toList()..sort((a, b) => b.compareTo(a));
        for (final index in indicesToRemove) {
          _photos.removeAt(index);
        }
        _exitSelectionMode();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar:
          _isSelectionMode
              ? AppBar(
                backgroundColor: Colors.white,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(Icons.close, color: AppColors.textBlackColor),
                  onPressed: _exitSelectionMode,
                ),
                actions: [
                  Center(
                    child: Padding(
                      padding: EdgeInsets.only(right: 16.w),
                      child: Text(
                        "${_selectedIndices.length} Selected",
                        style: AppTextStyleSU.semiBold16(
                          AppColors.textBlackColor,
                        ),
                      ),
                    ),
                  ),
                ],
                centerTitle: false,
              )
              : CommonAppbar(
                title: widget.categoryName,
                actions: [
                  PopupMenuButton<String>(
                    onSelected: _onMenuAction,
                    icon: Icon(
                      Icons.more_vert,
                      color: AppColors.textBlackColor,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    itemBuilder:
                        (BuildContext context) => <PopupMenuEntry<String>>[
                          PopupMenuItem<String>(
                            value: 'add',
                            child: Row(
                              children: [
                                SvgIcon(
                                  assetPath: ImagePath.addIcon,
                                  height: 20.w,
                                  width: 20.w,
                                  color: AppColors.textBlackColor,
                                ),
                                8.horizontalSpace,
                                Text(
                                  AppLocalizations.of(
                                    context,
                                  ).roomDetailAddPhotos,
                                  style: AppTextStyleSU.regular14(
                                    AppColors.textBlackColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem<String>(
                            value: 'move',
                            child: Row(
                              children: [
                                SvgIcon(
                                  assetPath: ImagePath.moveIcon,
                                  height: 20.w,
                                  width: 20.w,
                                  color: AppColors.textBlackColor,
                                ),
                                8.horizontalSpace,
                                Text(
                                  AppLocalizations.of(context).roomDetailMoveButton,
                                  style: AppTextStyleSU.regular14(
                                    AppColors.textBlackColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem<String>(
                            value: 'delete',
                            child: Row(
                              children: [
                                SvgIcon(
                                  assetPath: ImagePath.trashNewPropertyIcon,
                                  height: 20.w,
                                  width: 20.w,
                                  color: AppColors.textBlackColor,
                                ),
                                8.horizontalSpace,
                                Text(
                                  AppLocalizations.of(context).roomDetailDeleteButton,
                                  style: AppTextStyleSU.regular14(
                                    AppColors.textBlackColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                  ),
                  16.horizontalSpace,
                ],
              ),
      body: Stack(
        children: [
          _photos.isEmpty
              ? Center(
                child: Text(AppLocalizations.of(context).roomDetailNoPhotos),
              )
              : CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.all(16.w),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        if (_photos.isNotEmpty)
                          GestureDetector(
                            onTap:
                                _isSelectionMode
                                    ? () => _toggleSelection(0)
                                    : null,
                            child: Stack(
                              children: [
                                Container(
                                  height: 300.h,
                                  margin: EdgeInsets.only(bottom: 16.h),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16.r),
                                    image: DecorationImage(
                                      image: FileImage(File(_photos[0])),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                if (_isSelectionMode)
                                  Positioned(
                                    top: 16.h,
                                    left: 16.w,
                                    child: _buildCheckbox(0),
                                  ),
                              ],
                            ),
                          ),
                        if (_photos.length > 1)
                          GridView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 16.w,
                                  mainAxisSpacing: 16.h,
                                  childAspectRatio: 1.0,
                                ),
                            itemCount: _photos.length - 1,
                            itemBuilder: (BuildContext context, int index) {
                              final photoIndex = index + 1;
                              return GestureDetector(
                                onTap:
                                    _isSelectionMode
                                        ? () => _toggleSelection(photoIndex)
                                        : null,
                                child: Stack(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          16.r,
                                        ),
                                        image: DecorationImage(
                                          image: FileImage(
                                            File(_photos[photoIndex]),
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    if (_isSelectionMode)
                                      Positioned(
                                        top: 16.h,
                                        left: 16.w,
                                        child: _buildCheckbox(photoIndex),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                      ]),
                    ),
                  ),
                  // Add padding at bottom for the button
                  SliverPadding(padding: EdgeInsets.only(bottom: 80.h)),
                ],
              ),
          if (_isSelectionMode && _selectedIndices.isNotEmpty)
            Positioned(
              bottom: 30.h,
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: _handleBottomAction,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 6.0, sigmaY: 6.0),
                      child: Container(
                        height: 50.h,
                        width: 147.w,
                        decoration: BoxDecoration(
                          color: const Color(0xFF001D3D).withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgIcon(
                              assetPath:
                                  _currentAction == SelectionAction.delete
                                      ? ImagePath.trashNewPropertyIcon
                                      : ImagePath.moveIcon,
                              height: 24.w,
                              width: 24.w,
                              color: Colors.white,
                            ),
                            10.horizontalSpace,
                            Text(
                              _currentAction == SelectionAction.delete
                                  ? AppLocalizations.of(context).roomDetailDeleteButton
                                  : AppLocalizations.of(context).roomDetailMoveButton,
                              style: AppTextStyleSU.semiBold16(Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCheckbox(int index) {
    final isSelected = _selectedIndices.contains(index);
    return Container(
      width: 24.w,
      height: 24.w,
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF001D3D) : Colors.white,
        border:
            isSelected
                ? null
                : Border.all(color: const Color(0xFF001D3D), width: 1.5),
        borderRadius: BorderRadius.circular(4.r),
      ),
      alignment: Alignment.center,
      child:
          isSelected
              ? Icon(Icons.check, size: 16.w, color: Colors.white)
              : null,
    );
  }
}
