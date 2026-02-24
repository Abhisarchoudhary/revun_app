import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/add_property/pages/photo_and_video/widgets/photo_category_card.dart';
import 'package:rypm_app/app_pages/add_property/pages/photo_and_video/add_video_page.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';
import 'package:rypm_app/app_pages/add_property/pages/photo_and_video/room_detail_photos_page.dart';

class AllPhotosPage extends StatefulWidget {
  final List<String> allPhotos;
  final bool isEditMode;

  const AllPhotosPage({
    super.key,
    required this.allPhotos,
    this.isEditMode = false,
  });

  @override
  State<AllPhotosPage> createState() => _AllPhotosPageState();
}

class _AllPhotosPageState extends State<AllPhotosPage> {
  final List<String> _categories = [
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: "All photos",
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: GestureDetector(
              onTap: () {
                // Logic to add more photos? Typically would go back to camera/gallery.
                // For now, maybe just pop back to Review?
                Navigator.pop(context);
              },
              child: Container(
                width: 40.w,
                height: 40.h,
                decoration: const BoxDecoration(shape: BoxShape.circle),
                child: Icon(
                  Icons.add,
                  size: 24.w,
                  color: const Color(0xFF001D3D), // AppColors.primaryColor
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(16.w),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16.w,
                mainAxisSpacing: 16.h,
                childAspectRatio: 1.0, // Square cards
              ),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                // Determine photos for this category
                // Since we don't have categorization logic, populate with subsets of available photos
                // to demonstrate.
                List<String> categoryPhotos = [];
                if (widget.allPhotos.isNotEmpty) {
                  // Just cycle through photos to fill cards for demo
                  int start = (index * 3) % widget.allPhotos.length;
                  for (int i = 0; i < 3; i++) {
                    categoryPhotos.add(
                      widget.allPhotos[(start + i) % widget.allPhotos.length],
                    );
                  }
                  // Avoid showing dupes if total photos < 3?
                  // If total photos is small, we just repeat them across categories for visual fullness as requested.
                }

                return PhotoCategoryCard(
                  title: _categories[index],
                  photos: categoryPhotos,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => RoomDetailPhotosPage(
                              categoryName: _categories[index],
                              photos: categoryPhotos,
                            ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Bottom Section (Button + Progress)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: [
                16.verticalSpace,
                AppCommonButtonContainer(
                  height: 50.h,
                  width: double.infinity,
                  text: "Next",
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) =>
                                AddVideoPage(isEditMode: widget.isEditMode),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(16.r),
                ),
                if (!widget.isEditMode) ...[
                  16.verticalSpace,
                  const PercentageStepIndicator(
                    totalSteps: 6,
                    currentStep: 6, // Assuming photos is step 6
                    percentageCompleted: 10,
                  ),
                ],
                24.verticalSpace,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
