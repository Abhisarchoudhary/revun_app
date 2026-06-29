import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/reels/reel.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:video_player/video_player.dart';

/// A single full-screen reel page: looping video with an Instagram-style
/// overlay (top bar, right action rail, property info, CTA buttons).
///
/// The [controller] is owned by the parent feed, which preloads a window of
/// reels so playback starts from frame 0 the instant this page becomes active.
class ReelItem extends StatefulWidget {
  final Reel reel;
  final VideoPlayerController? controller;
  final bool isActive;

  /// Bottom inset so the CTA buttons clear the app's bottom navigation bar.
  final double bottomInset;

  /// Whether this reel is currently saved (bookmark filled). Owned by the feed
  /// so an Undo can restore it.
  final bool isSaved;

  /// Whether the current user has already reserved this reel's property. When
  /// true the Reserve CTA is hidden (mirrors the Property Details bottom bar).
  final bool isReserved;

  final ValueChanged<bool>? onLike;
  final VoidCallback? onShare;
  final VoidCallback? onReserve;
  final VoidCallback? onScheduleTour;
  final VoidCallback? onPropertyTap;
  final VoidCallback? onAgentTap;
  final VoidCallback? onSave;

  const ReelItem({
    super.key,
    required this.reel,
    required this.controller,
    required this.isActive,
    this.bottomInset = 0,
    this.isSaved = false,
    this.isReserved = false,
    this.onLike,
    this.onShare,
    this.onReserve,
    this.onScheduleTour,
    this.onPropertyTap,
    this.onAgentTap,
    this.onSave,
  });

  @override
  State<ReelItem> createState() => _ReelItemState();
}

class _ReelItemState extends State<ReelItem> {
  bool _manuallyPaused = false;
  late bool _liked;

  @override
  void initState() {
    super.initState();
    // Seed the like icon from the backend's `isLiked`; local taps own it after.
    _liked = widget.reel.isLiked;
  }

  @override
  void didUpdateWidget(covariant ReelItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Re-activated by the feed → parent resumes playback, clear manual pause.
    if (widget.isActive && !oldWidget.isActive && _manuallyPaused) {
      setState(() => _manuallyPaused = false);
    }
  }

  void _togglePlayback() {
    final controller = widget.controller;
    if (controller == null || !controller.value.isInitialized) return;
    setState(() {
      if (controller.value.isPlaying) {
        controller.pause();
        _manuallyPaused = true;
      } else {
        controller.play();
        _manuallyPaused = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _togglePlayback,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildVideoLayer(),
          _buildBottomScrim(),
          if (widget.isActive && _manuallyPaused) _buildPlayOverlay(),
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildVideoLayer() {
    final controller = widget.controller;
    final initialized = controller != null && controller.value.isInitialized;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Thumbnail underlay keeps a frame visible until the video paints.
        _buildThumbnail(showLoader: !initialized),
        if (initialized)
          FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: controller.value.size.width,
              height: controller.value.size.height,
              child: VideoPlayer(controller),
            ),
          ),
      ],
    );
  }

  Widget _buildThumbnail({required bool showLoader}) {
    final thumb = widget.reel.thumbnailUrl;
    return Container(
      color: AppColors.blackColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (thumb != null && thumb.isNotEmpty)
            CachedNetworkImage(imageUrl: thumb, fit: BoxFit.cover),
          if (showLoader)
            const Center(
              child: SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.textWhiteColor,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomScrim() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: 320.h,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              AppColors.blackColor.withValues(alpha: 0.55),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayOverlay() {
    return Center(
      child: Container(
        width: 72.w,
        height: 72.w,
        decoration: BoxDecoration(
          color: AppColors.textWhiteColor.withValues(alpha: 0.25),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.play_arrow_rounded,
          color: AppColors.textWhiteColor,
          size: 44.sp,
        ),
      ),
    );
  }

  Widget _buildBottomSection() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            left: 16.w,
            right: 16.w,
            bottom: widget.bottomInset + 16.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: _buildPropertyInfo()),
                  16.horizontalSpace,
                  _buildActionRail(),
                ],
              ),
              16.verticalSpace,
              _buildCtaButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPropertyInfo() {
    final property = widget.reel.property;
    final beds = property?.bedrooms ?? '0';
    final baths = _trimNumber(property?.bathrooms);
    final address = property?.address ?? '';
    final thumb = property?.thumbnailUrl;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SvgPicture.string(
              '''<svg width="21" height="18" viewBox="0 0 21 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M2.13477 6.76414H18.3594C19.3824 6.76438 20.2402 7.65489 20.2402 8.77977V16.9448C20.2402 17.07 20.1479 17.145 20.0664 17.145C19.985 17.1448 19.8936 17.0698 19.8936 16.9448V15.3306H0.600586V16.9448C0.600586 17.07 0.508217 17.145 0.426758 17.145C0.34532 17.1449 0.25293 17.0699 0.25293 16.9448V8.77977C0.25293 7.65474 1.11151 6.76414 2.13477 6.76414ZM0.600586 14.9302H19.6396V14.6763H19.8936V12.6089H0.600586V14.9302Z" fill="white" stroke="white" stroke-width="0.506757"/>
<path d="M3.46777 0.253036H17.0293C17.6123 0.253036 18.1292 0.40339 18.4922 0.631943C18.8587 0.86272 19.0361 1.14931 19.0361 1.42296V4.81358C19.0328 4.81634 19.0291 4.82115 19.0225 4.8253C18.987 4.84763 18.9222 4.8692 18.8379 4.86925H15.8672C15.8679 4.85907 15.8691 4.84849 15.8691 4.838C15.8691 4.68847 15.8417 4.54063 15.7852 4.39952H15.7861L15.334 3.26085C15.1768 2.86655 14.8306 2.55734 14.4082 2.34972C13.9828 2.14063 13.458 2.02354 12.9043 2.02354H7.59082C7.03672 2.02358 6.51226 2.14156 6.08691 2.35069C5.6648 2.55833 5.31879 2.86689 5.16211 3.26085L4.70996 4.39952C4.65353 4.54102 4.62598 4.6892 4.62598 4.83897C4.62598 4.84959 4.62819 4.85993 4.62891 4.87022H1.65918C1.57469 4.87022 1.51009 4.84764 1.47461 4.8253C1.46757 4.82086 1.46333 4.81641 1.45996 4.81358V1.42296C1.4601 1.14904 1.63853 0.862674 2.00488 0.631943C2.36785 0.403389 2.88485 0.253036 3.46777 0.253036Z" fill="white" stroke="white" stroke-width="0.506757"/>
</svg>
''',
            ),
            6.horizontalSpace,
            Text(
              beds,
              style: AppTextStyleSU.semiBold14(AppColors.textWhiteColor),
            ),
            20.horizontalSpace,
            SvgPicture.string(
              '''<svg width="21" height="21" viewBox="0 0 21 21" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M4.24023 6.26918C4.43254 6.26918 4.58884 6.42551 4.58887 6.61781C4.58887 6.81014 4.43256 6.96645 4.24023 6.96645C4.04793 6.96641 3.8916 6.81012 3.8916 6.61781C3.89163 6.42553 4.04795 6.26921 4.24023 6.26918Z" fill="white" stroke="white" stroke-width="0.506757"/>
<path d="M4.26172 0.25293C5.11696 0.25293 5.81338 0.949463 5.81348 1.80469C5.81348 2.65999 5.11702 3.35645 4.26172 3.35645C3.40649 3.35635 2.70996 2.65993 2.70996 1.80469C2.71005 0.949521 3.40655 0.253023 4.26172 0.25293Z" fill="white" stroke="white" stroke-width="0.506757"/>
<path d="M8.44727 3.85881C9.63447 3.85881 10.6005 4.82496 10.6006 6.01213C10.6006 7.19941 9.63454 8.16545 8.44727 8.16545C7.26009 8.16533 6.29395 7.19933 6.29395 6.01213C6.29407 4.82504 7.26017 3.85894 8.44727 3.85881Z" fill="white" stroke="white" stroke-width="0.506757"/>
<path d="M9.37988 9.91826V15.0804C9.37964 15.2728 9.2237 15.428 9.03125 15.428H5.42188C5.22946 15.428 5.07349 15.2727 5.07324 15.0804V9.91826H9.37988Z" fill="white" stroke="white" stroke-width="0.506757"/>
<path d="M15.7354 0.25293C16.9224 0.253135 17.8876 1.2192 17.8877 2.40625V9.91895H19.3447C19.8693 9.91896 20.2949 10.3446 20.2949 10.8691C20.2949 11.3937 19.8693 11.8193 19.3447 11.8193H11.0947V9.91895H17.1914V8.16895H16.3369C16.1444 8.16895 15.9884 8.01378 15.9883 7.82129C15.9883 7.62869 16.1443 7.47266 16.3369 7.47266H17.1914V2.40625C17.1913 1.60324 16.5383 0.9504 15.7354 0.950195C14.9322 0.950195 14.2784 1.60311 14.2783 2.40625V3.00781C14.2783 3.20041 14.1223 3.35645 13.9297 3.35645C13.7373 3.35622 13.582 3.20027 13.582 3.00781V2.40625C13.5822 1.21908 14.5482 0.25293 15.7354 0.25293Z" fill="white" stroke="white" stroke-width="0.506757"/>
<path d="M1.20312 9.91826H3.35645V11.8186H1.20312C0.678576 11.8186 0.25293 11.393 0.25293 10.8685C0.252992 10.3439 0.678603 9.91832 1.20312 9.91826Z" fill="white" stroke="white" stroke-width="0.506757"/>
<path d="M3.35449 13.5291V15.0809C3.35449 16.2159 4.27712 17.1393 5.41211 17.1395H9.02246C10.1575 17.1394 11.0801 16.216 11.0801 15.0809V13.5291H18.9121L18.4473 15.8573C18.2433 16.8767 17.6445 17.7695 16.8408 18.3387L16.5957 18.5116L16.8076 18.7244L17.6689 19.5858H18.7285C18.921 19.5858 19.0762 19.7419 19.0762 19.9344C19.076 20.1268 18.921 20.282 18.7285 20.2821H17.5254C17.433 20.2821 17.3446 20.2457 17.2793 20.1805L16.0371 18.9383L15.9268 18.8289L15.7793 18.8768C15.39 19.0036 14.9838 19.0789 14.5654 19.0789H5.96582C5.54746 19.0789 5.14128 19.0036 4.75195 18.8768L4.60352 18.8289L3.25195 20.1805C3.18663 20.2457 3.09824 20.2821 3.00586 20.2821H1.80273C1.61025 20.282 1.45425 20.1269 1.4541 19.9344C1.4541 19.7418 1.61016 19.5858 1.80273 19.5858H2.8623L3.72363 18.7244L3.93555 18.5116L3.69043 18.3387C2.88674 17.7695 2.28793 16.8767 2.08398 15.8573L1.61914 13.5291H3.35449Z" fill="white" stroke="white" stroke-width="0.506757"/>
</svg>
''',
            ),
            6.horizontalSpace,
            Text(
              baths,
              style: AppTextStyleSU.semiBold14(AppColors.textWhiteColor),
            ),
          ],
        ),
        24.verticalSpace,
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPropertyTap,
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: SizedBox(
                  width: 40.w,
                  height: 40.w,
                  child:
                      (thumb != null && thumb.isNotEmpty)
                          ? CachedNetworkImage(
                            imageUrl: thumb,
                            fit: BoxFit.cover,
                          )
                          : Container(color: AppColors.lightText),
                ),
              ),
              10.horizontalSpace,
              Expanded(
                child: Text(
                  address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyleSU.regular14(AppColors.textWhiteColor),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionRail() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildAgentAvatar(),
        32.verticalSpace,
        _railIcon(
          icon:
              _liked
                  ? '''<svg width="25" height="26" viewBox="0 0 25 26" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M22.4566 21.3655C22.1939 23.0729 20.7248 24.3333 18.9973 24.3333H3.33333C2.04467 24.3333 1 23.2887 1 22V13.8333C1 12.5447 2.04467 11.5 3.33333 11.5H6.07515C6.5362 11.5 6.95401 11.2285 7.14126 10.8072L11.2469 1.56948C11.4008 1.22318 11.7442 1 12.1232 1C13.712 1 15 2.28799 15 3.87681V8C15 8.64433 15.5223 9.16667 16.1667 9.16667H20.2537C22.3988 9.16667 24.0392 11.0787 23.713 13.1989L22.4566 21.3655Z" fill="white"/>
<path d="M6.83333 24.3333V11.5M1 13.8333V22C1 23.2887 2.04467 24.3333 3.33333 24.3333H18.9973C20.7248 24.3333 22.1939 23.0729 22.4566 21.3655L23.713 13.1989C24.0392 11.0787 22.3988 9.16667 20.2537 9.16667H16.1667C15.5223 9.16667 15 8.64433 15 8V3.87681C15 2.28799 13.712 1 12.1232 1C11.7442 1 11.4008 1.22318 11.2469 1.56948L7.14126 10.8072C6.95401 11.2285 6.5362 11.5 6.07515 11.5H3.33333C2.04467 11.5 1 12.5447 1 13.8333Z" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''
                  : '''<svg width="28" height="28" viewBox="0 0 28 28" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M8.16732 25.6668V12.8335M2.33398 15.1668V23.3335C2.33398 24.6222 3.37865 25.6668 4.66732 25.6668H20.3313C22.0588 25.6668 23.5279 24.4064 23.7906 22.699L25.047 14.5324C25.3732 12.4122 23.7328 10.5002 21.5877 10.5002H17.5007C16.8563 10.5002 16.334 9.97783 16.334 9.3335V5.21031C16.334 3.62149 15.046 2.3335 13.4572 2.3335C13.0782 2.3335 12.7348 2.55667 12.5809 2.90297L8.47525 12.1407C8.28799 12.562 7.87019 12.8335 7.40913 12.8335H4.66732C3.37865 12.8335 2.33398 13.8782 2.33398 15.1668Z" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
          onTap: () {
            setState(() => _liked = !_liked);
            widget.onLike?.call(_liked);
          },
        ),
        32.verticalSpace,
        Transform.flip(
          flipX: false,
          child: _railIcon(
            icon:
                '''<svg width="24" height="22" viewBox="0 0 24 22" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M21.7566 11.5237C22.0414 11.2796 22.1838 11.1575 22.236 11.0122C22.2818 10.8848 22.2818 10.7453 22.236 10.6178C22.1838 10.4726 22.0414 10.3505 21.7566 10.1064L11.8741 1.63567C11.3838 1.21544 11.1387 1.00533 10.9311 1.00018C10.7508 0.995706 10.5785 1.07495 10.4645 1.2148C10.3333 1.37573 10.3333 1.69859 10.3333 2.34431V7.35544C7.84288 7.79114 5.56353 9.05309 3.86966 10.9479C2.02296 13.0136 1.00144 15.687 1 18.4578V19.1718C2.22423 17.6971 3.75276 16.5043 5.48088 15.6753C7.00448 14.9444 8.65149 14.5114 10.3333 14.3973V19.2858C10.3333 19.9315 10.3333 20.2543 10.4645 20.4153C10.5785 20.5551 10.7508 20.6344 10.9311 20.6299C11.1387 20.6247 11.3838 20.4146 11.8741 19.9944L21.7566 11.5237Z" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
            onTap: widget.onShare,
          ),
        ),
        32.verticalSpace,
        _railIcon(
          icon:
              widget.isSaved
                  ? '''<svg width="19" height="23" viewBox="0 0 19 23" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M1 6.6C1 4.63982 1 3.65972 1.38148 2.91103C1.71703 2.25247 2.25247 1.71703 2.91103 1.38148C3.65972 1 4.63982 1 6.6 1H11.7333C13.6935 1 14.6736 1 15.4223 1.38148C16.0809 1.71703 16.6163 2.25247 16.9519 2.91103C17.3333 3.65972 17.3333 4.63982 17.3333 6.6V22L9.16667 17.3333L1 22V6.6Z" fill="white" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''
                  : '''<svg width="19" height="23" viewBox="0 0 19 23" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M1 6.6C1 4.63982 1 3.65972 1.38148 2.91103C1.71703 2.25247 2.25247 1.71703 2.91103 1.38148C3.65972 1 4.63982 1 6.6 1H11.7333C13.6935 1 14.6736 1 15.4223 1.38148C16.0809 1.71703 16.6163 2.25247 16.9519 2.91103C17.3333 3.65972 17.3333 4.63982 17.3333 6.6V22L9.16667 17.3333L1 22V6.6Z" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
          onTap: () => widget.onSave?.call(),
        ),
      ],
    );
  }

  /// Avatar for the agent assigned to this property's scheduled tour. Shows the
  /// agent photo when available (else a person placeholder) and opens the
  /// agent's profile on tap.
  Widget _buildAgentAvatar() {
    final agent = widget.reel.property?.tourScheduled?.agent;
    final image = agent?.image;
    final hasAgent = agent?.id != null && agent!.id!.isNotEmpty;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: hasAgent ? widget.onAgentTap : null,
      child: Container(
        width: 44.w,
        height: 44.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.textWhiteColor,
          border: Border.all(color: AppColors.textWhiteColor, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child:
            (image != null && image.isNotEmpty)
                ? CachedNetworkImage(
                  imageUrl: image,
                  fit: BoxFit.cover,
                  errorWidget:
                      (_, __, ___) => Icon(
                        Icons.person,
                        color: AppColors.lightText,
                        size: 26.sp,
                      ),
                )
                : Icon(Icons.person, color: AppColors.lightText, size: 26.sp),
      ),
    );
  }

  Widget _railIcon({required String icon, VoidCallback? onTap}) {
    return InkResponse(
      onTap: onTap,
      radius: 22.r,
      child: SvgPicture.string(icon),
    );
  }

  Widget _buildCtaButtons() {
    // Mirror the Property Details bottom bar: a scheduled tour hides Schedule,
    // an existing reservation hides Reserve, and both → no CTA row at all.
    final bool showSchedule = widget.reel.property?.tourScheduled == null;
    final bool showReserve = !widget.isReserved;

    if (!showSchedule && !showReserve) return const SizedBox.shrink();

    final reserveButton = AppCommonButton(
      text: AppLocalizations.of(context).tourReserve,
      onPressed: widget.onReserve ?? () {},
      backgroundColor: Colors.transparent,
      borderColor: AppColors.textWhiteColor,
      borderRadius: BorderRadius.circular(8.r),
      fontStyle: AppTextStyleSU.semiBold16(AppColors.textWhiteColor),
      padding: EdgeInsets.zero,
      height: 36.h,
    );

    final scheduleButton = AppCommonButton(
      text: AppLocalizations.of(context).propertyDetailsScheduleTour,
      onPressed: widget.onScheduleTour ?? () {},
      backgroundColor: AppColors.textWhiteColor,
      borderColor: AppColors.textWhiteColor,
      borderRadius: BorderRadius.circular(8.r),
      fontStyle: AppTextStyleSU.semiBold16(AppColors.primaryColor),
      padding: EdgeInsets.zero,
      height: 36.h,
    );

    if (!showSchedule) {
      return SizedBox(width: double.infinity, child: reserveButton);
    }
    if (!showReserve) {
      return SizedBox(width: double.infinity, child: scheduleButton);
    }

    return Row(
      children: [
        Expanded(child: reserveButton),
        12.horizontalSpace,
        Expanded(child: scheduleButton),
      ],
    );
  }

  String _trimNumber(num? value) {
    if (value == null) return '0';
    if (value == value.toInt()) return value.toInt().toString();
    return value.toString();
  }
}
