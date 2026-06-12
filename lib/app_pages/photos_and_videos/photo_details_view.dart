import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:photo_view/photo_view.dart';
import 'package:revun/common_widget/flutter_flow_video_player.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:video_player/video_player.dart';

class PhotoDetailsView extends StatefulWidget {
  final List<String> photoUrl;
  final String title;
  final String? initialImagePath;

  const PhotoDetailsView({
    super.key,
    required this.photoUrl,
    required this.title,
    this.initialImagePath,
  });

  @override
  State<PhotoDetailsView> createState() => _PhotoDetailsViewState();
}

class _PhotoDetailsViewState extends State<PhotoDetailsView> {
  // Your sections
  final List<Map<String, dynamic>> sections = [
    {"title": "Video", "images": [ImagePath.tempPropertyKitchenImage]},
    {"title": "Living room", "images": [
      ImagePath.tempLivingRoomIcon,
      ImagePath.tempLivingRoomImage1,
      ImagePath.tempLivingRoomImage2,
    ]},
    {"title": "Kitchen", "images": [
      ImagePath.tempPropertyKitchenImage,
      ImagePath.tempPropertyKitchenImage2,
      ImagePath.tempPropertyKitchenImage3,
      ImagePath.tempPropertyKitchenImage,
    ]},
    {"title": "Bedrooms", "images": [
      ImagePath.tempBedRoomIcon,
      ImagePath.tempBathroomImage1,
      ImagePath.tempBathroomImage2,
      ImagePath.tempBedRoomIcon,
      ImagePath.tempBathroomImage1,
    ]},
    {"title": "Bathroom", "images": [
      ImagePath.tempBathroomIcon,
      ImagePath.tempBathroomImage1,
      ImagePath.tempBathroomImage2,
      ImagePath.tempBathroomIcon,
      ImagePath.tempBathroomImage1,
    ]},
    {"title": "Den", "images": [ImagePath.denImage]},
    {"title": "Laundry & HVAC", "images": [
      ImagePath.tempLaundryIcon,
      ImagePath.tempLaundryIcon,
    ]},
    {"title": "Parking & Transport", "images": [
      ImagePath.tempEntranceImage,
      ImagePath.tempLaundryIcon,
      ImagePath.tempEntranceImage,
    ]},
    {"title": "Outdoor Amenities", "images": [
      ImagePath.outdoorAmenitiesImage,
      ImagePath.recreationalAmenitiesImage,
      ImagePath.outdoorAmenitiesImage,
      ImagePath.recreationalAmenitiesImage,
    ]},
    {"title": "Recreational Amenities", "images": [
      ImagePath.recreationalAmenitiesImage,
      ImagePath.outdoorAmenitiesImage,
      ImagePath.recreationalAmenitiesImage,
      ImagePath.outdoorAmenitiesImage,
    ]},
  ];

  late List<String> flatImages;
  late List<String> flatTitles;

  int currentIndex = 0;
  bool showTag = true;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();

    // Build flat image + title arrays
    flatImages = [];
    flatTitles = [];

    if (widget.photoUrl.isNotEmpty) {
      flatImages.addAll(widget.photoUrl);
      flatTitles.addAll(List.filled(widget.photoUrl.length, widget.title));
    } else {
      for (var section in sections) {
        for (var img in section["images"]) {
          flatImages.add(img);
          flatTitles.add(section["title"]);
        }
      }
    }

    final initialPath = widget.initialImagePath;
    if (initialPath != null) {
      final matchIndex = _findInitialIndex(initialPath, widget.title);
      if (matchIndex != -1) currentIndex = matchIndex;
    }
    _pageController = PageController(initialPage: currentIndex);

    // Hide tag after 3 sec
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() => showTag = false);
    });
  }

  int _findInitialIndex(String path, String title) {
    for (var i = 0; i < flatImages.length; i++) {
      if (flatImages[i] == path && flatTitles[i] == title) return i;
    }
    for (var i = 0; i < flatImages.length; i++) {
      if (flatImages[i] == path) return i;
    }
    return -1;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_outlined,
              color: Colors.white, size: 17),
        ),
        title: Text(
          flatTitles[currentIndex],
          style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor),
        ),
        centerTitle: true,
        actions: [
          Container(
            padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 8.w),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(.3),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Row(
              children: [
                SvgPicture.asset(ImagePath.galleryIcon,
                    height: 14.h, width: 14.w),
                4.horizontalSpace,
                Text(
                  "${currentIndex + 1} / ${flatImages.length}",
                  style: AppTextStyleSU.semiBold12(AppColors.textWhiteColor),
                ),
              ],
            ),
          ),
        ],
      ),

      body: SizedBox(
        height: MediaQuery.of(context).size.height * .79,
        child: PageView.builder(
          controller: _pageController,
          itemCount: flatImages.length,
          onPageChanged: (i) {
            setState(() => currentIndex = i);
          },
          itemBuilder: (context, index) {
            final title = flatTitles[index];
            final img = flatImages[index];

            final isUrl =
                img.startsWith('http://') || img.startsWith('https://');
            return title == "Video"
                ? const VideoPlayerScreen()
                : Stack(
              alignment: Alignment.center,
              children: [
                PhotoView(
                  imageProvider:
                      isUrl
                          ? CachedNetworkImageProvider(img)
                              as ImageProvider<Object>
                          : AssetImage(img),
                  customSize: Size(
                    MediaQuery.of(context).size.width, 352.h,
                  ),
                  initialScale: PhotoViewComputedScale.contained,
                  minScale: PhotoViewComputedScale.covered,
                  maxScale: PhotoViewComputedScale.covered * 2,
                ),
                // Image.asset(img,fit: BoxFit.cover,),
                if (showTag)
                  Positioned(
                    bottom: 100.h,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 16.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withOpacity(.5),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Text(
                        AppLocalizations.of(context).photosAndVideosCover,
                        style: AppTextStyleSU.regular16(
                            AppColors.textWhiteColor),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _controller;
  late Future<void> _initializeVideoPlayerFuture;

  @override
  void initState() {
    super.initState();

    // Create and store the VideoPlayerController. The VideoPlayerController
    // offers several different constructors to play videos from assets, files,
    // or the internet.
    _controller = VideoPlayerController.networkUrl(
      Uri.parse(
        'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
      ),
      // videoPlayerOptions: VideoPlayerOptions(),
      viewType: VideoViewType.platformView,
    );
    _controller.setVolume(1.0);
    _controller.play();

    _initializeVideoPlayerFuture = _controller.initialize();
  }

  @override
  void dispose() {
    // Ensure disposing of the VideoPlayerController to free up resources.
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Complete the code in the next step.
    // Use a FutureBuilder to display a loading spinner while waiting for the
    // VideoPlayerController to finish initializing.
    // return FutureBuilder(
    //   future: _initializeVideoPlayerFuture,
    //   builder: (context, snapshot) {
    //     if (snapshot.connectionState == ConnectionState.done) {
    //       // If the VideoPlayerController has finished initialization, use
    //       // the data it provides to limit the aspect ratio of the video.
    //       return Center(
    //         child: Column(
    //           crossAxisAlignment: CrossAxisAlignment.center,
    //           mainAxisAlignment: MainAxisAlignment.center,
    //           children: [
    //             AspectRatio(
    //               aspectRatio: _controller.value.aspectRatio,
    //               // Use the VideoPlayer widget to display the video.
    //               child: VideoPlayer(_controller),
    //             ),
    //             VideoProgressIndicator(_controller, allowScrubbing: true),
    //           ],
    //         ),
    //       );
    //     } else {
    //       // If the VideoPlayerController is still initializing, show a
    //       // loading spinner.
    //       return const Center(child: CircularProgressIndicator());
    //     }
    //   },
    // );
    return Center(
      child: FlutterFlowVideoPlayer(
        path: 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
        videoType: VideoType.network,
        // width: double.infinity,
        // height: 222.0,
        autoPlay: true,
        looping: true,
        showControls: true,
        allowFullScreen: true,
        allowPlaybackSpeedMenu: false,
      ),
    );
  }
}
