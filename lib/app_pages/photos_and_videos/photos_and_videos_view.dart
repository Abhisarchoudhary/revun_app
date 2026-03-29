// import 'dart:ui';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:rypm_app/common_widget/common_appbar.dart';
// import 'package:rypm_app/routes/app_pages.dart';
// import 'package:rypm_app/theme/app_colors.dart';
// import 'package:rypm_app/utils/app_textstyle_su.dart';
// import 'package:rypm_app/utils/image_path.dart';
// import 'package:rypm_app/utils/navigation.dart';
//
// class PhotosAndVideosView extends StatefulWidget {
//   const PhotosAndVideosView({super.key});
//
//   @override
//   State<PhotosAndVideosView> createState() => _PhotosAndVideosViewState();
// }
//
// class _PhotosAndVideosViewState extends State<PhotosAndVideosView> {
//   final List<String> titles = ['Video','Exterior', 'Living room', 'Kitchen', 'Bathroom', 'Bedroom'];
//   final Map<String, GlobalKey> sectionKeys = {};
//   final ScrollController verticalScrollController = ScrollController();
//   final ScrollController horizontalScrollController = ScrollController();
//   String activeTitle = 'Video';
//
//   final images = [
//     ImagePath.tempPropertyKitchenImage,
//     ImagePath.tempPropertyKitchenImage2,
//     ImagePath.tempPropertyKitchenImage3,
//     ImagePath.tempPropertyKitchenImage,
//     // ImagePath.tempPropertyKitchenImage,
//     // ImagePath.tempPropertyKitchenImage,
//   ];
//   @override
//   void initState() {
//     super.initState();
//     for (var title in titles) {
//       sectionKeys[title] = GlobalKey();
//     }
//     verticalScrollController.addListener(onScroll);
//   }
//
//   // void onScroll() {
//   //   for (var entry in sectionKeys.entries) {
//   //     final context = entry.value.currentContext;
//   //     if (context != null) {
//   //       final box = context.findRenderObject() as RenderBox;
//   //       final position = box.localToGlobal(Offset.zero);
//   //
//   //       if (position.dy >= 0 && position.dy < 300) {
//   //         if (activeTitle != entry.key) {
//   //           setState(() {
//   //             activeTitle = entry.key;
//   //           });
//   //         }
//   //         break;
//   //       }
//   //     }
//   //   }
//   // }
//
//   void onScroll() {
//     for (var entry in sectionKeys.entries) {
//       final context = entry.value.currentContext;
//       if (context != null) {
//         final box = context.findRenderObject() as RenderBox;
//         final position = box.localToGlobal(Offset.zero);
//
//         if (position.dy >= 0 && position.dy < 300) {
//           if (activeTitle != entry.key) {
//             setState(() {
//               activeTitle = entry.key;
//             });
//             scrollThumbnailIntoView(entry.key); // NEW: scroll bottom list if off-screen
//           }
//           break;
//         }
//       }
//     }
//   }
//
//   void scrollToTitle(String title) {
//     final context = sectionKeys[title]?.currentContext;
//     if (context != null) {
//       Scrollable.ensureVisible(
//         context,
//         duration: Duration(milliseconds: 300),
//         curve: Curves.easeInOut,
//       );
//     }
//   }
//
//   void scrollThumbnailIntoView(String title) {
//     final index = titles.indexOf(title);
//
//     if (index <= 0) return; // First item is fixed, ignore it
//
//     // Calculate item position in pixels
//     final itemWidth = 100.w + 20.w; // thumbnail width + spacing
//     final itemStart = (index - 1) * itemWidth;
//     final itemEnd = itemStart + itemWidth;
//
//     final viewStart = horizontalScrollController.offset;
//     final viewEnd = viewStart + MediaQuery.of(context).size.width - 100.w; // subtract fixed first item width
//
//     if (itemStart < viewStart) {
//       // Scroll left
//       horizontalScrollController.animateTo(
//         itemStart,
//         duration: Duration(milliseconds: 300),
//         curve: Curves.easeInOut,
//       );
//     } else if (itemEnd > viewEnd) {
//       // Scroll right
//       final newOffset = itemEnd - (MediaQuery.of(context).size.width - 100.w);
//       horizontalScrollController.animateTo(
//         newOffset,
//         duration: Duration(milliseconds: 300),
//         curve: Curves.easeInOut,
//       );
//     }
//   }
//
//
//   @override
//   void dispose() {
//     verticalScrollController.removeListener(onScroll);
//     verticalScrollController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CommonAppbar(title: "Photos & Videos"),
//       body: Stack(
//         alignment: Alignment.bottomCenter,
//         fit: StackFit.expand,
//         children: [
//           SingleChildScrollView(
//             padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 130.h),
//             controller: verticalScrollController,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: titles.map((title) {
//                 return Container(
//                   key: sectionKeys[title],
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       8.verticalSpace,
//                       Visibility(
//                         visible: title != 'Video',
//                         child: Text(
//                           title,
//                           style: AppTextStyleSU.semiBold16(AppColors.primaryText),
//                         ),
//                       ),
//                       16.verticalSpace,
//                       buildImageLayout(images,title), // Replace `images` with relevant image list for this title
//                     ],
//                   ),
//                 );
//               }).toList(),
//             ),
//           ),
//           Stack(
//             alignment: Alignment.bottomLeft,
//             children: [
//               ClipRRect(
//                 child: BackdropFilter(
//                   filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
//                   child: Container(
//                     height: 160.h,
//                     padding: EdgeInsets.symmetric(vertical: 10.h),
//                     decoration: BoxDecoration(color: AppColors.primaryColor.withOpacity(0.5)),
//                     child: ListView.separated(
//                       scrollDirection: Axis.horizontal,
//                       controller: horizontalScrollController,
//                       padding: EdgeInsets.only(right: 8.w,left: 145.w,bottom: 24.h),
//                       itemCount: titles.length - 1,
//                       separatorBuilder: (context, index) => 10.horizontalSpace,
//                       itemBuilder: (context, index) {
//                         final titleIndex = index + 1;
//                         final title = titles[titleIndex];
//                         final isActive = activeTitle == title;
//
//                         return GestureDetector(
//                           onTap: () => scrollToTitle(title),
//                           child: Container(
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(8.r),
//                               border: Border.all(
//                                 color: isActive ? Colors.white : Colors.transparent,
//                               ),
//                             ),
//                             child: Stack(
//                               alignment: Alignment.bottomCenter,
//                               children: [
//                                 ClipRRect(
//                                   borderRadius: BorderRadius.circular(8.r),
//                                   child: Image.asset(
//                                     ImagePath.tempPropertyKitchenImage,
//                                     height: 116.h,
//                                     width: 116.w,
//                                     fit: BoxFit.cover,
//                                   ),
//                                 ),
//                                 ClipRRect(
//                                   borderRadius: BorderRadius.vertical(bottom: Radius.circular(8.r)),
//                                   child: BackdropFilter(
//                                     filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
//                                     child: Container(
//                                       width: 116.w,
//                                       height: 24.h,
//                                       alignment: Alignment.center,
//                                       decoration: BoxDecoration(
//                                         color: AppColors.iconOverlayColor,
//                                       ),
//                                       child: Text(
//                                         title,
//                                         style: AppTextStyleSU.semiBold14(AppColors.textWhiteColor),
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                 ),
//               ),
//               Padding(
//                 padding: EdgeInsets.only(bottom: 24.h),
//                 child: Stack(
//                   children: [
//                     // 🔹 Blurred Background
//                     ClipRRect(
//                       borderRadius: BorderRadius.horizontal(right: Radius.circular(16.r)),
//                       child: BackdropFilter(
//                         filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15), // background blur
//                         child: Container(
//                           width: 142.w,
//                           height: 136.h,
//                           padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
//                           decoration: BoxDecoration(
//                             color: AppColors.primaryColor.withOpacity(0.5),
//                             // borderRadius: BorderRadius.horizontal(right: Radius.circular(16.r)),
//                           ),
//                         ),
//                       ),
//                     ),
//
//                     // 🔹 Main Gesture Container with clear image and content
//                     GestureDetector(
//                       onTap: () => scrollToTitle(titles[0]),
//                       child: Container(
//                         width: 142.w,
//                         height: 136.h,
//                         padding: EdgeInsets.fromLTRB(16.w, 10.h, 10.w, 10.h),
//                         // padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
//                         child: Stack(
//                           children: [
//                             // 🔹 Image (clean)
//                             Positioned.fill(
//                               child: ClipRRect(
//                                 borderRadius: BorderRadius.circular(8.r),
//                                 child: Container(
//                                   decoration: BoxDecoration(
//                                     color: Colors.transparent,
//                                     border: Border.all(
//                                       color: activeTitle == titles[0] ? Colors.white : Colors.transparent,
//                                     ),
//                                   ),
//                                   child: Image.asset(
//                                     ImagePath.tempPropertyKitchenImage,
//                                     fit: BoxFit.cover,
//                                   ),
//                                 ),
//                               ),
//                             ),
//
//                             // 🔹 Bottom Text Overlay (clean)
//                             Align(
//                               alignment: Alignment.bottomCenter,
//                               child: ClipRRect(
//                                 borderRadius: BorderRadius.vertical(bottom: Radius.circular(8.r)),
//                                 child: BackdropFilter(
//                                   filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
//                                   child: Container(
//                                     width: 116.w,
//                                     height: 24.h,
//                                     alignment: Alignment.center,
//                                     decoration: BoxDecoration(
//                                       color: AppColors.iconOverlayColor,
//                                     ),
//                                     child: Text(
//                                       titles[0],
//                                       style: AppTextStyleSU.semiBold14(AppColors.textWhiteColor),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ),
//
//                             // 🔹 Play Icon (clean)
//                             Center(
//                               child: Icon(
//                                 Icons.play_circle_outline,
//                                 size: 28,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget buildImageLayout(List<String> images,String title) {
//     bool isVideo = title == 'Video';
//     List<Widget> imageWidgets = [];
//     int i = 0;
//
//     while (i < images.length) {
//       if (i % 3 == 0) {
//         // Full-width image
//         imageWidgets.add(
//           Padding(
//             padding: const EdgeInsets.only(bottom: 8),
//             child: GestureDetector(
//               onTap: () => NavigationService.navigateTo(AppRoutes.photoDetailsView,arguments: {
//                 'photo': images,
//                 'title': title
//               }),
//               child: Stack(
//                 alignment: Alignment.center,
//                 children: [
//                   Image.asset(
//                     images[i],
//                     fit: BoxFit.cover,
//                     width: double.infinity,
//                     height: 200,
//                   ),
//                   Visibility(visible: isVideo,child: Icon(Icons.play_circle_outline,size: 34,color: Colors.white,),),
//                 ],
//               ),
//             ),
//           ),
//         );
//         i++;
//       } else {
//         // Two half-width images in a row
//         List<Widget> rowChildren = [];
//
//         for (int j = 0; j < 2 && i < images.length; j++, i++) {
//           rowChildren.add(
//             Expanded(
//               child: Padding(
//                 padding: EdgeInsets.only(left: j == 1 ? 4 : 0, right: j == 0 ? 4 : 0),
//                 child: GestureDetector(
//                   onTap: () => NavigationService.navigateTo(AppRoutes.photoDetailsView,arguments: {
//                     'photo': images,
//                     'title': title
//                   }),
//                   child: Stack(
//                     alignment: Alignment.center,
//                     children: [
//                       Image.asset(
//                         images[i],
//                         fit: BoxFit.cover,
//                         width: double.infinity,
//                         height: 150,
//                       ),
//                       Visibility(visible: isVideo,child: Icon(Icons.play_circle_outline,size: 28,color: Colors.white,),),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           );
//         }
//
//         imageWidgets.add(
//           Padding(
//             padding: const EdgeInsets.only(bottom: 8),
//             child: Row(
//               children: rowChildren,
//             ),
//           ),
//         );
//       }
//     }
//
//     return Column(children: imageWidgets);
//   }
//
// }
//

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

class PhotosAndVideosView extends StatefulWidget {
  const PhotosAndVideosView({super.key});

  @override
  State<PhotosAndVideosView> createState() => _PhotosAndVideosViewState();
}

class _PhotosAndVideosViewState extends State<PhotosAndVideosView> {
  final List<Map<String, dynamic>> sections = [
    {
      "title": "Video",
      "images": [ImagePath.tempPropertyKitchenImage],
    },
    // {
    //   "title": "Exterior",
    //   "images": [
    //     ImagePath.propertyTempImage,
    //     ImagePath.propertyTempImage1,
    //     ImagePath.propertyTempImage2,
    //     ImagePath.propertyTempImage1,
    //     ImagePath.propertyTempImage,
    //     ImagePath.propertyTempImage1,
    //     ImagePath.propertyTempImage2,
    //     ImagePath.propertyTempImage1,
    //   ],
    // },
    {
      "title": "Living room",
      "images": [
        ImagePath.tempLivingRoomIcon,
        ImagePath.tempLivingRoomImage1,
        ImagePath.tempLivingRoomImage2,
      ],
    },
    {
      "title": "Kitchen",
      "images": [
        ImagePath.tempPropertyKitchenImage,
        ImagePath.tempPropertyKitchenImage2,
        ImagePath.tempPropertyKitchenImage3,
        ImagePath.tempPropertyKitchenImage,
      ],
    },
    {
      "title": "Bedrooms",
      "images": [
        ImagePath.tempBedRoomIcon,
        ImagePath.tempBathroomImage1,
        ImagePath.tempBathroomImage2,
        ImagePath.tempBedRoomIcon,
        ImagePath.tempBathroomImage1,
      ],
    },
    {
      "title": "Bathroom",
      "images": [
        ImagePath.tempBathroomIcon,
        ImagePath.tempBathroomImage1,
        ImagePath.tempBathroomImage2,
        ImagePath.tempBathroomIcon,
        ImagePath.tempBathroomImage1,
      ],
    },
    {
      "title": "Den",
      "images": [ImagePath.denImage],
    },
    {
      "title": "Laundry & HVAC",
      "images": [ImagePath.tempLaundryIcon, ImagePath.tempLaundryIcon],
    },
    {
      "title": "Parking & Transport",
      "images": [
        ImagePath.tempEntranceImage,
        ImagePath.tempLaundryIcon,
        ImagePath.tempEntranceImage,
      ],
    },
    {
      "title": "Outdoor Amenities",
      "images": [
        ImagePath.outdoorAmenitiesImage,
        ImagePath.recreationalAmenitiesImage,
        ImagePath.outdoorAmenitiesImage,
        ImagePath.recreationalAmenitiesImage,
      ],
    },
    {
      "title": "Recreational Amenities",
      "images": [
        ImagePath.recreationalAmenitiesImage,
        ImagePath.outdoorAmenitiesImage,
        ImagePath.recreationalAmenitiesImage,
        ImagePath.outdoorAmenitiesImage,
      ],
    },
    // {
    //   "title": "Barbecue area",
    //   "images": [
    //     ImagePath.tempBarbecueAreaImage,
    //   ],
    // },
    // {
    //   "title": "Rooftop patio",
    //   "images": [
    //     ImagePath.tempRooftopPatioImage,
    //   ],
    // },
    // {
    //   "title": "Outdoor pool",
    //   "images": [
    //     ImagePath.tempOutdoorPoolImage,
    //   ],
    // },
    // {
    //   "title": "Outdoor games",
    //   "images": [
    //     ImagePath.tempOutdoorGamesImage,
    //   ],
    // },
    // {
    //   "title": "Patio",
    //   "images": [
    //     ImagePath.tempPatioImage,
    //   ],
    // },
    // {
    //   "title": "Child play area",
    //   "images": [
    //     ImagePath.tempChildPlayAreaImage,
    //   ],
    // },
    // {
    //   "title": "Cabanas",
    //   "images": [
    //     ImagePath.tempCabanasImage,
    //   ],
    // },
    // {
    //   "title": "Fire pit",
    //   "images": [
    //     ImagePath.tempFirePitImage,
    //   ],
    // },
    // {
    //   "title": "Jacuzzi",
    //   "images": [
    //     ImagePath.tempJacuzziImage,
    //   ],
    // },
    // {
    //   "title": "Garden/Lawn",
    //   "images": [
    //     ImagePath.tempGardenImage,
    //   ],
    // },
    // {
    //   "title": "Sport facilities",
    //   "images": [
    //     ImagePath.tempSportFacilitiesImage,
    //   ],
    // },
    // {
    //   "title": "Outdoor light",
    //   "images": [
    //     ImagePath.tempOutdoorLightImage,
    //   ],
    // },
    // {
    //   "title": "Fencing",
    //   "images": [
    //     ImagePath.tempFencingImage,
    //   ],
    // },
    // {
    //   "title": "Etc",
    //   "images": [
    //     ImagePath.tempOtherImage,
    //     ImagePath.tempOtherImage1,
    //     ImagePath.tempOtherImage2,
    //     ImagePath.tempParkingIcon,
    //     ImagePath.tempOutdoorAmenitiesIcon,
    //     ImagePath.temprRecreationalAmenitiesIcon,
    //     ImagePath.tempLaundryIcon,
    //   ],
    // },
  ];

  final Map<String, GlobalKey> sectionKeys = {};
  final ScrollController verticalScrollController = ScrollController();
  final ItemScrollController horizontalScrollController =
      ItemScrollController();
  String activeTitle = 'Video';

  @override
  void initState() {
    super.initState();
    for (var s in sections) {
      sectionKeys[s['title']] = GlobalKey();
    }
    verticalScrollController.addListener(onScroll);
  }

  void onScroll() {
    for (var entry in sectionKeys.entries) {
      final context = entry.value.currentContext;
      if (context != null) {
        final box = context.findRenderObject() as RenderBox;
        final position = box.localToGlobal(Offset.zero);

        if (position.dy >= 0 && position.dy < 300) {
          if (activeTitle != entry.key) {
            setState(() => activeTitle = entry.key);
            _scrollToAndCenterItem(entry.key);
          }
          break;
        }
      }
    }
  }

  void scrollToTitle(String title) {
    final context = sectionKeys[title]?.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _scrollToAndCenterItem(String title) {
    final index = sections.indexWhere((e) => e['title'] == title);
    horizontalScrollController.scrollTo(
      index: index,
      duration: Duration(seconds: 1),
      curve: Curves.easeInOut,
      alignment: 0.71, // 0.0 for top, 0.5 for center, 1.0 for bottom
    );
  }

  // void scrollThumbnailIntoView(String title) {
  //   final index = sections.indexWhere((e) => e['title'] == title);
  //   if (index <= 0) return;
  //
  //   final itemWidth = 142.w + 20.w;
  //   final itemStart = (index - 1) * itemWidth;
  //   final itemEnd = itemStart + itemWidth;
  //
  //   final viewStart = horizontalScrollController.offset;
  //   final viewEnd = viewStart + MediaQuery.of(context).size.width - 160.w;
  //
  //   if (itemStart < viewStart) {
  //     horizontalScrollController.animateTo(
  //       itemStart,
  //       duration: const Duration(milliseconds: 300),
  //       curve: Curves.easeInOut,
  //     );
  //   } else if (itemEnd > viewEnd) {
  //     final newOffset = itemEnd - (MediaQuery.of(context).size.width - 160.w);
  //     horizontalScrollController.animateTo(
  //       newOffset,
  //       duration: const Duration(milliseconds: 300),
  //       curve: Curves.easeInOut,
  //     );
  //   }
  // }

  @override
  void dispose() {
    verticalScrollController.removeListener(onScroll);
    verticalScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Photos & Videos"),
      body: Stack(
        alignment: Alignment.bottomCenter,
        fit: StackFit.expand,
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 165.h),
            controller: verticalScrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children:
                  sections.map((section) {
                    final title = section['title'];
                    final images = List<String>.from(section['images']);
                    return Container(
                      key: sectionKeys[title],
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (title != 'Video') 40.verticalSpace,
                          if (title != 'Video')
                            Text(
                              title,
                              style: AppTextStyleSU.semiBold20(
                                AppColors.primaryText,
                              ),
                            ),
                          24.verticalSpace,
                          buildImageLayout(images, title),
                        ],
                      ),
                    );
                  }).toList(),
            ),
          ),
          Stack(
            alignment: Alignment.bottomLeft,
            children: [
              ClipRRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                  child: Container(
                    height: 160.h,
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    decoration: BoxDecoration(
                      color: AppColors.newSurfaceColor.withValues(alpha: 0.3),
                    ),
                    child: ScrollablePositionedList.separated(
                      scrollDirection: Axis.horizontal,
                      itemScrollController: horizontalScrollController,
                      padding: EdgeInsets.only(
                        right: 8.w,
                        left: 145.w,
                        bottom: 24.h,
                      ),
                      itemCount: sections.length - 1,
                      separatorBuilder: (context, index) => 10.horizontalSpace,
                      itemBuilder: (context, index) {
                        final titleIndex = index + 1;
                        final section = sections[titleIndex];
                        final title = section['title'];
                        final thumb = section['images'].first;
                        final isActive = activeTitle == title;

                        return GestureDetector(
                          onTap: () => scrollToTitle(title),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(
                                color:
                                    isActive
                                        ? Colors.white
                                        : Colors.transparent,
                              ),
                            ),
                            child: Stack(
                              alignment: Alignment.bottomCenter,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8.r),
                                  child: Image.asset(
                                    thumb,
                                    height: 116.h,
                                    width: 116.w,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                ClipRRect(
                                  borderRadius: BorderRadius.vertical(
                                    bottom: Radius.circular(8.r),
                                  ),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(
                                      sigmaX: 15,
                                      sigmaY: 15,
                                    ),
                                    child: Container(
                                      width: 116.w,
                                      height: 24.h,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: AppColors.iconOverlayColor,
                                      ),
                                      child: Text(
                                        title,
                                        style: AppTextStyleSU.semiBold14(
                                          AppColors.textWhiteColor,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(bottom: 24.h),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.horizontal(
                        right: Radius.circular(16.r),
                      ),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                        child: Container(
                          width: 142.w,
                          height: 136.h,
                          decoration: BoxDecoration(
                            color: AppColors.newPrimaryColor.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => scrollToTitle(sections[0]['title']),
                      child: Container(
                        width: 142.w,
                        height: 136.h,
                        padding: EdgeInsets.fromLTRB(16.w, 10.h, 10.w, 10.h),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8.r),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.transparent,
                                    border: Border.all(
                                      color:
                                          activeTitle == sections[0]['title']
                                              ? Colors.white
                                              : Colors.transparent,
                                    ),
                                  ),
                                  child: Image.asset(
                                    sections[0]['images'].first,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: ClipRRect(
                                borderRadius: BorderRadius.vertical(
                                  bottom: Radius.circular(8.r),
                                ),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(
                                    sigmaX: 7.1,
                                    sigmaY: 7.1,
                                  ),
                                  child: Container(
                                    width: 116.w,
                                    height: 24.h,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: AppColors.iconOverlayColor,
                                    ),
                                    child: Text(
                                      sections[0]['title'],
                                      style: AppTextStyleSU.semiBold14(
                                        AppColors.textWhiteColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Center(
                              child: Icon(
                                Icons.play_circle_outline,
                                size: 28,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildImageLayout(List<String> images, String title) {
    bool isVideo = title == 'Video';
    List<Widget> imageWidgets = [];
    int i = 0;

    while (i < images.length) {
      if (i % 3 == 0) {
        imageWidgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              onTap:
                  () => NavigationService.navigateTo(
                    AppRoutes.photoDetailsView,
                    arguments: {'photo': images, 'title': title},
                  ),
              child: SizedBox(
                height: isVideo ? 361 : 280,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        images[i],
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: isVideo ? 361 : 280,
                      ),
                    ),
                    if (isVideo)
                      Align(
                        alignment: Alignment.center,
                        child: SvgPicture.string(
                          '''<svg width="50" height="50" viewBox="0 0 50 50" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M25 45C28.7428 45 32.1345 44.1227 35.1755 42.3685C38.2455 40.614 40.6432 38.2162 42.3685 35.1755C44.1227 32.1052 45 28.7135 45 25C45 21.2572 44.1227 17.8655 42.3685 14.8245C40.6432 11.7544 38.2455 9.35672 35.1755 7.63157C32.1345 5.8772 28.7428 5 25 5C21.2865 5 17.8947 5.8772 14.8245 7.63157C11.7836 9.35672 9.38597 11.7544 7.63157 14.8245C5.8772 17.8655 5 21.2572 5 25C5 28.7135 5.8772 32.1052 7.63157 35.1755C9.38597 38.2162 11.7836 40.614 14.8245 42.3685C17.8947 44.1227 21.2865 45 25 45ZM25 50C20.497 50 16.3158 48.889 12.4561 46.6668C8.62572 44.4152 5.5848 41.3742 3.33332 37.5438C1.1111 33.6842 0 29.503 0 25C0 20.4678 1.1111 16.2865 3.33332 12.4561C5.5848 8.62572 8.62572 5.59942 12.4561 3.3772C16.3158 1.12572 20.497 0 25 0C29.5322 0 33.7135 1.12572 37.5438 3.3772C41.3742 5.59942 44.4005 8.64035 46.6227 12.5C48.8742 16.3304 50 20.497 50 25C50 29.503 48.8742 33.6842 46.6227 37.5438C44.4005 41.3742 41.3597 44.4152 37.5 46.6668C33.6695 48.889 29.503 50 25 50ZM35.2192 22.2367C35.9795 22.6755 36.4912 23.2455 36.7545 23.9473C37.0175 24.649 37.0175 25.351 36.7545 26.0527C36.4912 26.7545 35.9795 27.3245 35.2192 27.7632L22.2367 35.2632C21.5057 35.6725 20.7747 35.804 20.0437 35.658C19.3129 35.5117 18.6988 35.1608 18.2017 34.6053C17.7339 34.0205 17.5 33.3187 17.5 32.5V17.5C17.5 16.6813 17.7339 15.9795 18.2017 15.3947C18.6988 14.8099 19.3129 14.4591 20.0437 14.3421C20.7747 14.1959 21.5057 14.3275 22.2367 14.7368L35.2192 22.2367Z" fill="white"/>
</svg>
''',
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
        i++;
      } else {
        List<Widget> rowChildren = [];
        for (int j = 0; j < 2 && i < images.length; j++, i++) {
          rowChildren.add(
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  left: j == 1 ? 4 : 0,
                  right: j == 0 ? 4 : 0,
                ),
                child: GestureDetector(
                  onTap:
                      () => NavigationService.navigateTo(
                        AppRoutes.photoDetailsView,
                        arguments: {'photo': images, 'title': title},
                      ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      images[i],
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: 176.h,
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        imageWidgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: rowChildren),
          ),
        );
      }
    }
    return Column(children: imageWidgets);
  }
}
