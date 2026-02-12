import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/add_property/pages/photo_and_video/widgets/photo_category_card.dart';
import 'package:rypm_app/app_pages/add_property/pages/photo_and_video/add_video_page.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/app_pages/add_property/add_property_cubit.dart';
import 'package:rypm_app/app_pages/add_property/pages/photo_and_video/property_camera_page.dart';
import 'package:rypm_app/app_pages/add_property/pages/photo_and_video/review_photos_page.dart';
import 'package:rypm_app/app_pages/add_property/pages/photo_and_video/room_detail_photos_page.dart';

class AllPhotosPage extends StatefulWidget {
  final List<String> allPhotos;

  const AllPhotosPage({
    super.key,
    required this.allPhotos,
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
  
  late List<String> _currentPhotos;

  @override
  void initState() {
    super.initState();
    _currentPhotos = List.from(widget.allPhotos);
  }

  Future<void> _onAddMore() async {
    // Navigate to Camera to take more photos
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PropertyCameraPage(
          mode: CameraMode.photo,
          navigateToReview: true, // Go to Review page to manage new selection
          initialPhotos: _currentPhotos,
        ),
      ),
    );

    // If result comes back from Review/Camera flow (which might be complex with our new routing)
    // Actually, PropertyCameraPage might navigate to ReviewPage, which navigates to AllPhotosPage (NEW instance).
    // So if we push PropertyCameraPage, we might end up with a new AllPhotosPage on top.
    
    // BUT we cleared the stack in ReviewPage to come HERE.
    // So if we push Camera -> Review -> (Confirm) -> AllPhotos (Clear Stack until SelectTour)
    // That works! It will replace THIS AllPhotosPage with a NEW AllPhotosPage.
    
    // So we don't need to handle result here, because the flow will redirect.
  }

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
                 // Logic to add more photos
                 _onAddMore();
              },
              child: Container(
                width: 40.w,
                height: 40.h,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                ),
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
                if (_currentPhotos.isNotEmpty) {
                    // Just cycle through photos to fill cards for demo
                    int start = (index * 3) % _currentPhotos.length;
                    for (int i = 0; i < 3; i++) {
                        categoryPhotos.add(_currentPhotos[(start + i) % _currentPhotos.length]);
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
                        builder: (context) => RoomDetailPhotosPage(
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
                        builder: (context) => const AddVideoPage(),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(16.r),
                ),
                16.verticalSpace,
                const PercentageStepIndicator(
                  totalSteps: 6,
                  currentStep: 6, // Assuming photos is step 6
                  percentageCompleted: 10,
                ),
                24.verticalSpace,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
