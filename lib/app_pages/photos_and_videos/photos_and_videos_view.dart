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
      "images": [
        ImagePath.tempPropertyKitchenImage,
      ],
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
      "images": [
        ImagePath.denImage,
      ],
    },
    {
      "title": "Laundry & HVAC",
      "images": [
        ImagePath.tempLaundryIcon,
        ImagePath.tempLaundryIcon,
      ],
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
  final ItemScrollController horizontalScrollController = ItemScrollController();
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
              children: sections.map((section) {
                final title = section['title'];
                final images = List<String>.from(section['images']);
                return Container(
                  key: sectionKeys[title],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title != 'Video')
                      40.verticalSpace,
                      if (title != 'Video')
                        Text(
                          title,
                          style: AppTextStyleSU.semiBold20(AppColors.primaryText),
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
                    decoration: BoxDecoration(color: AppColors.primaryColor.withOpacity(0.3)),
                    child: ScrollablePositionedList.separated(
                      scrollDirection: Axis.horizontal,
                      itemScrollController: horizontalScrollController,
                      padding: EdgeInsets.only(right: 8.w, left: 145.w, bottom: 24.h),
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
                                color: isActive ? Colors.white : Colors.transparent,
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
                                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(8.r)),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                                    child: Container(
                                      width: 116.w,
                                      height: 24.h,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: AppColors.iconOverlayColor,
                                      ),
                                      child: Text(
                                        title,
                                        style: AppTextStyleSU.semiBold14(AppColors.textWhiteColor),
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
                      borderRadius: BorderRadius.horizontal(right: Radius.circular(16.r)),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                        child: Container(
                          width: 142.w,
                          height: 136.h,
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor.withOpacity(0.5),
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
                                      color: activeTitle == sections[0]['title']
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
                                borderRadius: BorderRadius.vertical(bottom: Radius.circular(8.r)),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
                                  child: Container(
                                    width: 116.w,
                                    height: 24.h,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: AppColors.iconOverlayColor,
                                    ),
                                    child: Text(
                                      sections[0]['title'],
                                      style: AppTextStyleSU.semiBold14(AppColors.textWhiteColor),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Center(
                              child: Icon(Icons.play_circle_outline, size: 28, color: Colors.white),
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
              onTap: () => NavigationService.navigateTo(AppRoutes.photoDetailsView, arguments: {
                'photo': images,
                'title': title,
              }),
              child: Stack(
                children: [
                  ClipRRect(borderRadius: BorderRadius.circular(8),child: Image.asset(images[i], fit: BoxFit.cover, width: double.infinity, height: 200)),
                  if (isVideo)
                    Positioned(top: 16.h,right: 16.w,child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), shape: BoxShape.circle),child: const Icon(Icons.volume_off, size: 24, color: Colors.white))),
                ],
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
                padding: EdgeInsets.only(left: j == 1 ? 4 : 0, right: j == 0 ? 4 : 0),
                child: GestureDetector(
                  onTap: () => NavigationService.navigateTo(AppRoutes.photoDetailsView, arguments: {
                    'photo': images,
                    'title': title,
                  }),
                  child: ClipRRect(borderRadius: BorderRadius.circular(8),child: Image.asset(images[i], fit: BoxFit.cover, width: double.infinity, height: 176.h)),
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
