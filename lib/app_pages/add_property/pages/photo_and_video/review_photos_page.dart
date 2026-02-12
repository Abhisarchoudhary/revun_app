import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/app_pages/add_property/add_property_cubit.dart';
import 'package:rypm_app/routes/app_pages.dart';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reorderable_grid_view/reorderable_grid_view.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';
import 'package:rypm_app/app_pages/add_property/pages/photo_and_video/property_camera_page.dart';
import 'package:rypm_app/app_pages/add_property/pages/photo_and_video/all_photos_page.dart';

class ReviewPhotosPage extends StatefulWidget {
  final List<String> initialPhotos;

  const ReviewPhotosPage({
    super.key,
    required this.initialPhotos,
  });

  @override
  State<ReviewPhotosPage> createState() => _ReviewPhotosPageState();
}

class _ReviewPhotosPageState extends State<ReviewPhotosPage> {
  late List<String> _photos;

  @override
  void initState() {
    super.initState();
    _photos = List.from(widget.initialPhotos);
  }

  void _onDelete(int index) {
    setState(() {
      _photos.removeAt(index);
    });
  }

  Future<void> _onConfirm() async {
    // Save to Cubit
    context.read<AddPropertyCubit>().updatePhotoList(_photos);
    
    // Navigate to AllPhotosPage and remove previous photo-related pages from stack
    // This allows the user to go back from subsequent pages directly to AllPhotosPage
    // bypassing the CameraPage/AddPhotosPage which might be causing issues.
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => AllPhotosPage(allPhotos: _photos),
        settings: const RouteSettings(name: AppRoutes.allPhotosPage),
      ),
      (route) => route.settings.name == AppRoutes.selectTourSchedulePage,
    );
  }

  Future<void> _onAddMore() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PropertyCameraPage(
          mode: CameraMode.photo,
          navigateToReview: false,
          initialPhotos: _photos,
        ),
      ),
    );

    if (result != null && result is List<String> && mounted) {
      setState(() {
        _photos = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: "Add Photo",
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: GestureDetector(
              onTap: _onAddMore,
              child: Container(
                width: 40.w,
                height: 40.h,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.add,
                  size: 24.w,
                  color: AppColors.primaryColor,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ReorderableGridView.count(
              padding: EdgeInsets.all(16.w),
              crossAxisCount: 2,
              mainAxisSpacing: 16.h,
              crossAxisSpacing: 15.w,
              childAspectRatio: 173 / 173,
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  final element = _photos.removeAt(oldIndex);
                  _photos.insert(newIndex, element);
                });
              },
              dragWidgetBuilder: (index, child) {
                // Active Lift Effect: Scale up, add shadow, and reduce opacity
                return Transform.scale(
                  scale: 1.15, // 115% scale
                  child: Opacity(
                    opacity: 0.85, // Slight transparency
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 20,
                            spreadRadius: 4,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16.r),
                        child: child,
                      ),
                    ),
                  ),
                );
              },
              children: [
                for (int i = 0; i < _photos.length; i++)
                  Container(
                    key: ValueKey(_photos[i]), // Key is required for reordering
                    child: Stack(
                      children: [
                        // Image
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16.r),
                            image: DecorationImage(
                              image: FileImage(File(_photos[i])),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        // Delete Button
                        Positioned(
                          top: 12.h,
                          right: 12.w,
                          child: GestureDetector(
                            onTap: () => _onDelete(i),
                            child: SvgIcon(
                              assetPath: ImagePath.binNewIcon,
                              height: 32.h,
                              width: 32.w,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          // Confirm Button
          Container(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
            color: Colors.white,
            child: AppCommonButtonContainer(
              height: 50.h,
              text: "Confirm & Arrange",
              isDisabled: _photos.length < 5,
              onPressed: () => _onConfirm(),
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),
        ],
      ),
    );
  }
}
