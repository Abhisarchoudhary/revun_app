import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/profile/widgets/privacy_security_sheet.dart';
import 'package:revun/app_pages/profile_view/widgets/mute_notifications_dialog.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/chat_services.dart';
import 'package:revun/api/api_service/tour_and_task_services.dart';
import 'package:revun/models/tour_and_task/agent_ratings_response.dart';
import 'package:revun/app_pages/agent_profile_view/report_user_view.dart';
import 'package:revun/app_pages/chat/cubit/chat/chat_cubit.dart';
import 'package:revun/app_pages/chat/widgets/chat/channel_page.dart';
import 'package:revun/app_pages/photos_and_videos/photo_details_view.dart';
import 'package:revun/app_pages/property_details/owner_properties_page.dart';
import 'package:revun/app_pages/property_details/video_details_view.dart';
import 'package:revun/app_pages/property_details/widgets/review_dialog_widget.dart';
import 'package:revun/common_widget/app_common_text_button.dart';
import 'package:revun/common_widget/app_loader.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:revun/services/chottu_link_service.dart';
import 'package:share_plus/share_plus.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

class ProfileScreen extends StatefulWidget {
  final bool isReviews;

  /// When true the screen auto-scrolls to the tours section after load.
  final bool isTours;
  final String? userId;
  final String? userName;

  const ProfileScreen({
    super.key,
    this.isReviews = false,
    this.isTours = false,
    this.userId,
    this.userName,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _controller;
  final ScrollController _scrollController = ScrollController();

  // Anchors the reviews/ratings section so tapping the rating stat can scroll
  // straight to it.
  final GlobalKey _reviewsKey = GlobalKey();

  // Anchors the tours section for the tours stat tap.
  final GlobalKey _toursKey = GlobalKey();

  bool isShowVideo = false;
  bool isExpanded = false;
  bool _isReported = false;
  bool _isMuted = false;
  bool showMore = false;

  static const String _unmuteIconSvg =
      '<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">'
      '<path d="M11.667 17.4993H8.33363M15.0003 6.66602C15.0003 5.33993 14.4735 4.06816 13.5358 3.13048C12.5982 2.1928 11.3264 1.66602 10.0003 1.66602C8.67422 1.66602 7.40245 2.1928 6.46477 3.13048C5.52708 4.06816 5.0003 5.33993 5.0003 6.66602C5.0003 9.24117 4.35069 11.0043 3.62502 12.1705C3.01291 13.1542 2.70685 13.6461 2.71807 13.7833C2.7305 13.9352 2.76268 13.9932 2.88511 14.084C2.99568 14.166 3.49413 14.166 4.49101 14.166H15.5096C16.5065 14.166 17.0049 14.166 17.1155 14.084C17.2379 13.9932 17.2701 13.9352 17.2825 13.7833C17.2938 13.6461 16.9877 13.1542 16.3756 12.1705C15.6499 11.0043 15.0003 9.24117 15.0003 6.66602Z" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>'
      '</svg>';

  AgentRatingsData? _ratings;
  bool _isLoadingRatings = false;

  RatedAgent? get _agent => _ratings?.agent;

  String get _profiledUserName {
    final apiName = _agent?.fullName;
    if (apiName != null && apiName.isNotEmpty) return apiName;
    return widget.userName ?? 'Andres H';
  }

  /// [_profiledUserName] with the last name abbreviated to its first letter,
  /// e.g. "Paramveer Singh" -> "Paramveer S".
  String get _profiledUserNameShort {
    final parts = _profiledUserName.trim().split(RegExp(r'\s+'));
    if (parts.length < 2 || parts.last.isEmpty) return _profiledUserName.trim();
    final last = parts.removeLast();
    return '${parts.join(' ')} ${last[0]}';
  }

  @override
  void initState() {
    _controller = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (widget.isReviews) {
        _maybeScrollToReviews();
      } else if (widget.isTours) {
        _scrollToTours();
      }
    });
    _fetchAgentRatings();
    super.initState();
  }

  Future<void> _fetchAgentRatings() async {
    final agentId = widget.userId;
    if (agentId == null || agentId.isEmpty) return;

    setState(() => _isLoadingRatings = true);
    final response = await TourAndTaskServices.fetchAgentRatings(agentId);
    if (!mounted) return;
    setState(() {
      _ratings = response?.data;
      _isLoadingRatings = false;
    });
    // Loader is gone and the scroll view is built now — honor a
    // deep-link-to-reviews / -tours entry once the new frame is laid out.
    if (widget.isReviews) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _maybeScrollToReviews();
      });
    } else if (widget.isTours) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToTours();
      });
    }
  }

  void _maybeScrollToReviews() {
    // Use the keyed reviews section (reliable) instead of a fixed offset, so an
    // `isReviews` entry always lands on the reviews at the bottom.
    _scrollToReviews();
  }

  /// Scroll the page down to bring the reviews/ratings section into view.
  void _scrollToReviews() {
    final ctx = _reviewsKey.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  /// Scroll the page down to bring the tours section into view.
  void _scrollToTours() {
    final ctx = _toursKey.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _openProfileChat() async {
    final userId = widget.userId;
    if (userId == null || userId.isEmpty) {
      ShowAppMessage.showToast(
        AppLocalizations.of(context).profileUnavailable,
        type: ToastType.error,
      );
      return;
    }

    final chatState = context.read<ChatCubit>().state;
    if (!chatState.isConnected || chatState.client == null) {
      ShowAppMessage.showToast(
        AppLocalizations.of(context).profileChatNotConnected,
        type: ToastType.error,
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (_) => const AppLoader(),
    );

    try {
      final channelResponse = await ChatService.getOrCreateOneToOneChannel(
        otherUserId: userId,
        otherUserType: 'user',
      );

      if (channelResponse == null || channelResponse.data == null) {
        if (mounted) Navigator.of(context, rootNavigator: true).pop();
        ShowAppMessage.showToast(
          AppLocalizations.of(context).profileFailedToOpenChat,
          type: ToastType.error,
        );
        return;
      }

      final channelData = channelResponse.data!;
      final client = chatState.client!;
      final channel = client.channel(
        channelData.streamChannelType,
        id: channelData.channelId,
      );
      await channel.watch();

      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();

      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (_) => StreamChat(
                client: client,
                child: StreamChannel(
                  channel: channel,
                  child: const ChannelPage(),
                ),
              ),
        ),
      );
    } catch (e) {
      debugPrint('Failed to open chat: $e');
      if (mounted) Navigator.of(context, rootNavigator: true).pop();
      ShowAppMessage.showToast(
        AppLocalizations.of(context).profileFailedToOpenChat,
        type: ToastType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).profileTitle,
        actions: [
          GestureDetector(
            onTap: () => _showProfileMenu(context),
            child: Padding(
              padding: EdgeInsets.only(right: 16),
              child: Icon(Icons.more_vert, color: AppColors.primaryText),
            ),
          ),
        ],
      ),

      // Fetch the agent profile first; show a loader until it returns so the
      // UI never flashes placeholder data before the real values arrive.
      body:
          _isLoadingRatings
              ? const AppLoader()
              : SingleChildScrollView(
                controller: _scrollController,
                child: Column(
                  children: [
                    16.verticalSpace,
                    _buildHeader(),
                    24.verticalSpace,
                    _disclaimer(),
                    32.verticalSpace,
                    _statItem(),
                    40.verticalSpace,
                    _buildIntroductionTab(),
                    40.verticalSpace,
                    KeyedSubtree(key: _toursKey, child: _tours()),
                    40.verticalSpace,
                    KeyedSubtree(key: _reviewsKey, child: _buildReviewsTab()),
                    42.verticalSpace,
                  ],
                ),
              ),
    );
  }

  Widget _buildAvatar(
    String? url, {
    required double size,
    required String fallbackAsset,
  }) {
    final fallback = Image.asset(
      fallbackAsset,
      height: size.h,
      width: size.w,
      fit: BoxFit.cover,
    );
    if (url == null || url.isEmpty) return fallback;
    return Image.network(
      url,
      height: size.h,
      width: size.w,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => fallback,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return SizedBox(
          height: size.h,
          width: size.w,
          child: const Center(
            child: SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      },
    );
  }

  String _relativeTime(DateTime? date) {
    if (date == null) return '';
    final diff = DateTime.now().difference(date);
    if (diff.inDays >= 365) {
      final years = (diff.inDays / 365).floor();
      return '$years year${years == 1 ? '' : 's'} ago';
    }
    if (diff.inDays >= 30) {
      final months = (diff.inDays / 30).floor();
      return '$months month${months == 1 ? '' : 's'} ago';
    }
    if (diff.inDays >= 1) {
      return '${diff.inDays} day${diff.inDays == 1 ? '' : 's'} ago';
    }
    if (diff.inHours >= 1) {
      return '${diff.inHours} hour${diff.inHours == 1 ? '' : 's'} ago';
    }
    if (diff.inMinutes >= 1) {
      return '${diff.inMinutes} minute${diff.inMinutes == 1 ? '' : 's'} ago';
    }
    return 'Just now';
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          Stack(
            children: [
              ClipOval(
                child: _buildAvatar(
                  _agent?.profile?.avatar,
                  size: 120,
                  fallbackAsset: ImagePath.profileImageRounded,
                ),
              ),
              if (_agent?.profile?.isVerified ?? true)
                Positioned(
                  bottom: 10,
                  right: 4,
                  child: SvgIcon(
                    assetPath: ImagePath.verifiedBlueIcon,
                    height: 24.h,
                    width: 24.w,
                  ),
                ),
            ],
          ),
          16.horizontalSpace,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              26.verticalSpace,
              Text(
                _profiledUserNameShort,
                style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
              ),
              8.verticalSpace,
              GestureDetector(
                onTap: _openProfileChat,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 11.w,
                    vertical: 11.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.backButtonBGColor,
                    borderRadius: BorderRadius.circular(50.r),
                  ),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        ImagePath.chatBottomIcon,
                        height: 21.h,
                        width: 21.w,
                        colorFilter: const ColorFilter.mode(
                          AppColors.primaryColor,
                          BlendMode.srcIn,
                        ),
                      ),
                      11.horizontalSpace,
                      Text(
                        AppLocalizations.of(context).profileChat,
                        style: AppTextStyleSU.regular16(AppColors.primaryColor),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _disclaimer() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
      decoration: BoxDecoration(
        color: AppColors.dividerColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(width: 1, color: AppColors.fieldBorderColor),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).profileKeepCommunicationDisclaimer,
                style: AppTextStyleSU.regular14(
                  AppColors.secondaryText,
                  textHeight: 1.4,
                ),
              ),
              12.verticalSpace,
              GestureDetector(
                onTap: () => PrivacySecurityPage.show(context),
                child: Text(
                  AppLocalizations.of(context).profileLearnMore,
                  style: AppTextStyleSU.semiBold16(AppColors.newPrimaryColor),
                ),
              ),
            ],
          ),
          Positioned(
            right: 0,
            top: 0,
            child: GestureDetector(
              onTap: () {},
              child: Icon(
                Icons.close,
                size: 20,
                color: AppColors.lightGrayBorderColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statItem() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: IntrinsicHeight(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: InkWell(
                onTap: _scrollToReviews,
                child: Column(
                  children: [
                    Text(
                      (_ratings?.averageRating ?? 4.7).toStringAsFixed(1),
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                    ),
                    8.verticalSpace,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      textBaseline: TextBaseline.ideographic,
                      children: [
                        SvgPicture.string(
                          '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.35742 0.987305C7.61541 0.404412 8.38459 0.404412 8.64258 0.987305L10.0498 4.16797C10.3085 4.75291 10.8466 5.1684 11.4824 5.24707L14.8174 5.65918C15.3937 5.73044 15.6939 6.52581 15.2119 6.99121L12.7461 9.36914C12.287 9.81193 12.0868 10.4642 12.2061 11.0908L12.8613 14.5264C12.9939 15.2225 12.3061 15.6348 11.8242 15.3535L8.89355 13.6436C8.33923 13.3199 7.66077 13.3199 7.10645 13.6436L4.17578 15.3535C3.69395 15.6348 3.00606 15.2225 3.13867 14.5264L3.79395 11.0908C3.91315 10.4642 3.71298 9.81193 3.25391 9.36914L0.788086 6.99121C0.306062 6.5258 0.606334 5.73044 1.18262 5.65918L4.51758 5.24707C5.15338 5.1684 5.6915 4.75291 5.9502 4.16797L7.35742 0.987305Z" stroke="#6A7282" stroke-width="1.1"/>
</svg>
''',
                        ),
                        4.horizontalSpace,
                        Padding(
                          padding: const EdgeInsets.only(top: 3.0),
                          child: Text(
                            AppLocalizations.of(context).profileRating,
                            style: AppTextStyleSU.regular16(
                              AppColors.subTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(horizontal: 12),
              width: 1,
              color: AppColors.lightGrayBorderColor,
            ),
            Expanded(
              child: InkWell(
                onTap: _scrollToTours,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "${_ratings?.toursCount ?? 1358}",
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                    ),
                    8.verticalSpace,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.string(
                          '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M3.75 16.5V6C3.75 3.879 3.75 2.81775 4.40925 2.15925C5.06775 1.5 6.129 1.5 8.25 1.5H9.75C11.871 1.5 12.9323 1.5 13.5908 2.15925C14.25 2.81775 14.25 3.879 14.25 6V16.5H3.75Z" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M2.25 16.5H15.75M9 3.75V9.75M12 6.75H6M6 8.25V5.25C6 4.00875 6.25875 3.75 7.5 3.75H10.5C11.7412 3.75 12 4.00875 12 5.25V8.25C12 9.49125 11.7412 9.75 10.5 9.75H7.5C6.25875 9.75 6 9.49125 6 8.25Z" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M6.00502 12.75H5.99902" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                        ),
                        4.horizontalSpace,
                        Padding(
                          padding: const EdgeInsets.only(top: 3.0),
                          child: Text(
                            AppLocalizations.of(context).profileTours,
                            style: AppTextStyleSU.regular16(
                              AppColors.subTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(horizontal: 12),
              width: 1,
              color: AppColors.lightGrayBorderColor,
            ),
            Expanded(
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => OwnerPropertiesPage(),
                    ),
                  );
                },
                child: Column(
                  children: [
                    Text(
                      "${_ratings?.listingsCount ?? 6}",
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                    ),
                    8.verticalSpace,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.string(
                          '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_30894_1414)">
<path d="M8.62432 1.56821L14.6407 6.3171C14.7947 6.43842 14.907 6.60473 14.9621 6.79287C15.0171 6.98101 15.0121 7.18163 14.9479 7.36682C14.8836 7.552 14.7631 7.71254 14.6033 7.82609C14.4436 7.93965 14.2523 8.00057 14.0563 8.00038H13.5993V10.4501C13.5993 12.4294 13.5993 13.4198 12.9841 14.0343C12.3695 14.6495 11.3792 14.6495 9.39982 14.6495H6.60019C4.62084 14.6495 3.63047 14.6495 3.01595 14.0343C2.40073 13.4198 2.40073 12.4294 2.40073 10.4501V8.00038H1.94369C1.74766 8.00057 1.55645 7.93965 1.39666 7.82609C1.23687 7.71254 1.11645 7.552 1.05215 7.36682C0.987858 7.18163 0.982886 6.98101 1.03793 6.79287C1.09298 6.60473 1.2053 6.43842 1.35927 6.3171L7.37568 1.56821C7.55353 1.42788 7.77346 1.35156 8 1.35156C8.22654 1.35156 8.44648 1.42788 8.62432 1.56821Z" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.74954 14.6494V11.4998C9.74954 10.8454 9.74954 10.5185 9.60886 10.2749C9.51672 10.1153 9.3842 9.98282 9.22461 9.89068C8.98104 9.75 8.65419 9.75 7.99977 9.75C7.34536 9.75 7.0185 9.75 6.77493 9.89068C6.61535 9.98282 6.48282 10.1153 6.39068 10.2749C6.25 10.5185 6.25 10.8454 6.25 11.4998V14.6494" stroke="#6A7282" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_30894_1414">
<rect width="16" height="16" fill="white"/>
</clipPath>
</defs>
</svg>
''',
                        ),
                        4.horizontalSpace,
                        Padding(
                          padding: const EdgeInsets.only(top: 3.0),
                          child: Text(
                            AppLocalizations.of(context).profileListings,
                            style: AppTextStyleSU.regular16(
                              AppColors.subTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntroductionTab() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).profileIntroduction,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          24.verticalSpace,
          isShowVideo
              ? Container(height: 297.h, child: VideoPlayerScreen())
              : ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => VideoDetailsView(),
                      ),
                    );
                  },
                  child: Image.asset(
                    ImagePath.ownerVideoImage,
                    height: 297,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

          const SizedBox(height: 16),

          Text(
            (_agent?.profile?.bio?.isNotEmpty ?? false)
                ? _agent!.profile!.bio!
                : AppLocalizations.of(context).profileIntroductionBody,
            style: AppTextStyleSU.regular16(
              AppColors.primaryText,
              textHeight: 1.4,
            ),
            maxLines: isExpanded ? null : 3,
            overflow: isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
          ),
          8.verticalSpace,
          GestureDetector(
            onTap: () {
              setState(() {
                isExpanded = !isExpanded;
              });
            },
            child: Text(
              isExpanded
                  ? AppLocalizations.of(context).profileReadLess
                  : AppLocalizations.of(context).profileReadMore,
              style: AppTextStyleSU.semiBold16(AppColors.secondaryText),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tours() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            AppLocalizations.of(context).profileTours,
            style: AppTextStyleSU.semiBold18(AppColors.primaryText),
          ),
        ),
        16.verticalSpace,
        SizedBox(
          height: 446.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 16),
            itemCount: 5,
            itemBuilder: (context, index) {
              return _tourCard();
            },
          ),
        ),
      ],
    );
  }

  Widget _tourCard() {
    return Container(
      width: 304.w,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(width: 1, color: AppColors.fieldBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: Image.asset(
                  ImagePath.ownerVideoImage,
                  height: 340.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned.fill(
                child: Center(
                  child: Container(
                    height: 80.h,
                    width: 80.w,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.play_arrow, color: Colors.white),
                  ),
                ),
              ),
              Positioned(
                bottom: 12,
                left: 12,
                right: 12,
                child: Row(
                  children: [
                    Icon(Icons.remove_red_eye, color: Colors.white, size: 16),
                    4.horizontalSpace,
                    Text("1259", style: AppTextStyleSU.regular12(Colors.white)),
                    12.horizontalSpace,
                    Icon(Icons.favorite_border, color: Colors.white, size: 16),
                    4.horizontalSpace,
                    Text("130", style: AppTextStyleSU.regular12(Colors.white)),
                    12.horizontalSpace,
                    Icon(Icons.share, color: Colors.white, size: 16),
                    4.horizontalSpace,
                    Text("53", style: AppTextStyleSU.regular12(Colors.white)),
                  ],
                ),
              ),
            ],
          ),
          24.verticalSpace,
          Row(
            children: [
              Container(
                height: 48.h,
                width: 48.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                  image: DecorationImage(
                    image: AssetImage(ImagePath.propertyTempImage),
                    fit: BoxFit.fill,
                  ),
                ),
              ),
              8.horizontalSpace,
              SizedBox(
                height: 48,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Anywhere St, Toronto",
                      style: AppTextStyleSU.semiBold16(AppColors.primaryColor),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    8.verticalSpace,
                    Row(
                      children: [
                        SvgPicture.string(
                          '''<svg width="21" height="18" viewBox="0 0 21 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M2.13477 6.76367H18.3594C19.3824 6.76391 20.2402 7.65442 20.2402 8.7793V16.9443C20.2402 17.0695 20.1479 17.1445 20.0664 17.1445C19.985 17.1443 19.8936 17.0693 19.8936 16.9443V15.3301H0.600586V16.9443C0.600586 17.0695 0.508217 17.1445 0.426758 17.1445C0.34532 17.1444 0.25293 17.0694 0.25293 16.9443V8.7793C0.25293 7.65427 1.11151 6.76367 2.13477 6.76367ZM0.600586 14.9297H19.6396V14.6758H19.8936V12.6084H0.600586V14.9297Z" fill="#001D3D" stroke="#001D3D" stroke-width="0.506757"/>
<path d="M3.46765 0.25293H17.0292C17.6122 0.25293 18.1291 0.403283 18.4921 0.631836C18.8585 0.862613 19.036 1.14921 19.036 1.42285V4.81348C19.0327 4.81623 19.0289 4.82104 19.0223 4.8252C18.9869 4.84753 18.9221 4.8691 18.8378 4.86914H15.8671C15.8678 4.85896 15.869 4.84839 15.869 4.83789C15.869 4.68836 15.8416 4.54052 15.785 4.39941H15.786L15.3339 3.26074C15.1767 2.86644 14.8305 2.55723 14.4081 2.34961C13.9827 2.14052 13.4579 2.02344 12.9042 2.02344H7.5907C7.03659 2.02348 6.51214 2.14146 6.08679 2.35059C5.66468 2.55822 5.31866 2.86678 5.16199 3.26074L4.70984 4.39941C4.65341 4.54092 4.62585 4.68909 4.62585 4.83887C4.62586 4.84949 4.62807 4.85983 4.62878 4.87012H1.65906C1.57457 4.87012 1.50997 4.84754 1.47449 4.8252C1.46745 4.82076 1.46321 4.81631 1.45984 4.81348V1.42285C1.45997 1.14893 1.63841 0.862567 2.00476 0.631836C2.36773 0.403282 2.88473 0.25293 3.46765 0.25293Z" fill="#001D3D" stroke="#001D3D" stroke-width="0.506757"/>
</svg>
''',
                        ),
                        13.horizontalSpace,
                        Text(
                          "3",
                          style: AppTextStyleSU.regular18(
                            AppColors.primaryColor,
                          ),
                        ),
                        16.horizontalSpace,
                        SvgPicture.string(
                          '''<svg width="21" height="21" viewBox="0 0 21 21" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M4.24109 6.26855C4.4334 6.26855 4.58969 6.42489 4.58972 6.61719C4.58972 6.80952 4.43342 6.96582 4.24109 6.96582C4.04879 6.96579 3.89246 6.8095 3.89246 6.61719C3.89249 6.4249 4.04881 6.26859 4.24109 6.26855Z" fill="#001D3D" stroke="#001D3D" stroke-width="0.506757"/>
<path d="M4.26282 0.25293C5.11806 0.25293 5.81448 0.949463 5.81458 1.80469C5.81458 2.65999 5.11812 3.35645 4.26282 3.35645C3.40759 3.35635 2.71106 2.65993 2.71106 1.80469C2.71115 0.949521 3.40765 0.253023 4.26282 0.25293Z" fill="#001D3D" stroke="#001D3D" stroke-width="0.506757"/>
<path d="M8.44666 3.8584C9.63386 3.8584 10.5999 4.82455 10.6 6.01172C10.6 7.199 9.63393 8.16504 8.44666 8.16504C7.25948 8.16491 6.29333 7.19892 6.29333 6.01172C6.29346 4.82462 7.25956 3.85852 8.44666 3.8584Z" fill="#001D3D" stroke="#001D3D" stroke-width="0.506757"/>
<path d="M9.38049 9.91797V15.0801C9.38025 15.2725 9.22431 15.4277 9.03186 15.4277H5.42249C5.23007 15.4277 5.0741 15.2724 5.07385 15.0801V9.91797H9.38049Z" fill="#001D3D" stroke="#001D3D" stroke-width="0.506757"/>
<path d="M15.7357 0.25293C16.9227 0.253135 17.8879 1.2192 17.8881 2.40625V9.91895H19.3451C19.8696 9.91896 20.2952 10.3446 20.2953 10.8691C20.2953 11.3937 19.8697 11.8193 19.3451 11.8193H11.0951V9.91895H17.1918V8.16895H16.3373C16.1448 8.16895 15.9888 8.01378 15.9886 7.82129C15.9886 7.62869 16.1447 7.47266 16.3373 7.47266H17.1918V2.40625C17.1916 1.60324 16.5387 0.9504 15.7357 0.950195C14.9326 0.950195 14.2788 1.60311 14.2787 2.40625V3.00781C14.2787 3.20041 14.1227 3.35645 13.9301 3.35645C13.7377 3.35622 13.5824 3.20027 13.5824 3.00781V2.40625C13.5825 1.21908 14.5485 0.25293 15.7357 0.25293Z" fill="#001D3D" stroke="#001D3D" stroke-width="0.506757"/>
<path d="M1.20312 9.91797H3.35645V11.8184H1.20312C0.678576 11.8183 0.25293 11.3927 0.25293 10.8682C0.252992 10.3436 0.678603 9.91803 1.20312 9.91797Z" fill="#001D3D" stroke="#001D3D" stroke-width="0.506757"/>
<path d="M3.35388 13.5293V15.0811C3.35388 16.2161 4.27651 17.1394 5.4115 17.1396H9.02185C10.1569 17.1395 11.0795 16.2162 11.0795 15.0811V13.5293H18.9115L18.4467 15.8574C18.2427 16.8769 17.6439 17.7697 16.8402 18.3389L16.5951 18.5117L16.807 18.7246L17.6683 19.5859H18.7279C18.9204 19.586 19.0756 19.742 19.0756 19.9346C19.0754 20.127 18.9203 20.2821 18.7279 20.2822H17.5248C17.4324 20.2822 17.344 20.2459 17.2787 20.1807L16.0365 18.9385L15.9261 18.8291L15.7787 18.877C15.3893 19.0037 14.9832 19.0791 14.5648 19.0791H5.96521C5.54685 19.0791 5.14066 19.0037 4.75134 18.877L4.60291 18.8291L3.25134 20.1807C3.18602 20.2459 3.09763 20.2822 3.00525 20.2822H1.80212C1.60964 20.2822 1.45364 20.127 1.45349 19.9346C1.45349 19.742 1.60955 19.586 1.80212 19.5859H2.86169L3.72302 18.7246L3.93494 18.5117L3.68982 18.3389C2.88613 17.7697 2.28732 16.8769 2.08337 15.8574L1.61853 13.5293H3.35388Z" fill="#001D3D" stroke="#001D3D" stroke-width="0.506757"/>
</svg>
''',
                        ),
                        13.horizontalSpace,
                        Text(
                          "2",
                          style: AppTextStyleSU.regular18(
                            AppColors.primaryColor,
                          ),
                        ),
                      ],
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

  Widget _buildReviewsTab() {
    return SizedBox(
      width: getScreenWidth(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Text(
                  AppLocalizations.of(context).profileReviews,
                  style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                ),
                Spacer(),
                Icon(Icons.star, color: AppColors.newPrimaryColor),
                Icon(Icons.star, color: AppColors.newPrimaryColor),
                Icon(Icons.star, color: AppColors.newPrimaryColor),
                Icon(Icons.star, color: AppColors.newPrimaryColor),
                Icon(Icons.star_half, color: AppColors.newPrimaryColor),
              ],
            ),
          ),

          16.verticalSpace,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.only(left: 16, right: 16),
            child: Row(children: _buildReviewCards()),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildReviewCards() {
    final reviews = _ratings?.reviews ?? const [];

    if (reviews.isEmpty) {
      if (_isLoadingRatings) {
        return [
          SizedBox(
            width: 320,
            height: 214,
            child: const Center(child: CircularProgressIndicator()),
          ),
        ];
      }
      return _staticReviewCards();
    }

    final visible = showMore ? reviews : reviews.take(5).toList();
    return [
      ...visible.map(
        (review) => _reviewItem(
          name: review.tenant?.fullName ?? '',
          title: review.rating > 0 ? '${review.rating}★' : '',
          avatarUrl: review.tenant?.profilePhoto,
          avatar: ImagePath.ownerTempImage2,
          text: review.comment ?? '',
          timeAgo: _relativeTime(review.createdAt),
        ),
      ),
      if (reviews.length > 5)
        AppCommonTextButton(
          width: 180,
          fontStyle: AppTextStyleSU.semiBold16(AppColors.primaryText),
          text:
              showMore
                  ? AppLocalizations.of(context).profileShowLess
                  : AppLocalizations.of(context).profileShowMore,
          onPressed: () {
            setState(() {
              showMore = !showMore;
            });
          },
        ),
    ];
  }

  List<Widget> _staticReviewCards() {
    return [
      _reviewItem(
        name: "James C",
        title: "Landlord",
        avatar: ImagePath.ownerTempImage2,
        text:
            "“John took great care of the property and was easy to communicate with. Very reliable and low-maintenance tenant.”",
      ),
      _reviewItem(
        name: "Olivia B",
        title: "Plumber",
        avatar: ImagePath.ownerTempImage3,
        text:
            "“John was a responsible tenant who paid rent on time. He kept the unit clean and followed all house rules.”",
      ),
      _reviewItem(
        name: "James C",
        title: "Manager",
        avatar: ImagePath.profileImage1,
        text: "John took great care of the property...",
      ),
      _reviewItem(
        name: "Olivia B",
        title: "Tenant",
        avatar: ImagePath.ownerTempImage2,
        text:
            "“John was a responsible tenant who paid rent on time. He kept the unit clean and followed all house rules.”",
      ),
      _reviewItem(
        name: "James C",
        title: "Agent",
        avatar: ImagePath.ownerTempImage3,
        text:
            "“John was a responsible tenant who paid rent on time. He kept the unit clean and followed all house rules.”",
      ),
      if (showMore)
        _reviewItem(
          name: "James C",
          title: "Server",
          avatar: ImagePath.ownerTempImage2,
          text: "John took great care of the property...",
        ),
      if (showMore)
        _reviewItem(
          name: "Olivia B",
          title: "Driver",
          avatar: ImagePath.ownerTempImage3,
          text:
              "“John was a responsible tenant who paid rent on time. He kept the unit clean and followed all house rules.”",
        ),
      if (showMore)
        _reviewItem(
          name: "James C",
          title: "Gardener",
          avatar: ImagePath.profileImage1,
          text:
              "“John was a responsible tenant who paid rent on time. He kept the unit clean and followed all house rules.”",
        ),
      AppCommonTextButton(
        width: 180,
        fontStyle: AppTextStyleSU.semiBold16(AppColors.primaryText),
        text:
            showMore
                ? AppLocalizations.of(context).profileShowLess
                : AppLocalizations.of(context).profileShowMore,
        onPressed: () {
          setState(() {
            showMore = !showMore;
          });
        },
      ),
    ];
  }

  Widget _reviewItem({
    required String name,
    required String title,
    required String avatar,
    required String text,
    String? avatarUrl,
    String? timeAgo,
  }) {
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (context) => ReviewDialogWidget(avatar: avatar),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        width: 320,
        height: 214,
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.fieldBorderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text,
              style: AppTextStyleSU.regular16(
                AppColors.primaryColor,
                textHeight: 1.8,
              ),
              maxLines: 4,
            ),
            16.verticalSpace,
            Row(
              children: [
                Stack(
                  children: [
                    ClipOval(
                      child: _buildAvatar(
                        avatarUrl,
                        size: 42,
                        fallbackAsset: avatar,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: SvgIcon(
                        assetPath: ImagePath.verifiedBlueIcon,
                        height: 16.h,
                        width: 16.w,
                      ),
                    ),
                  ],
                ),
                12.horizontalSpace,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        text: name,
                        style: AppTextStyleSU.regular16(AppColors.primaryColor),
                        children: [
                          TextSpan(
                            text: " ($title)",
                            style: AppTextStyleSU.regular12(
                              AppColors.primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    8.verticalSpace,
                    Text(
                      (timeAgo != null && timeAgo.isNotEmpty)
                          ? timeAgo
                          : AppLocalizations.of(context).profileThreeDaysAgo,
                      style: AppTextStyleSU.regular14(AppColors.subTextColor),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showProfileMenu(BuildContext context) {
    showGeneralDialog(
      barrierLabel: AppLocalizations.of(context).profileMenuBarrierLabel,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.2),
      transitionDuration: Duration(milliseconds: 200),
      context: context,
      pageBuilder: (_, __, ___) {
        return Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: EdgeInsets.only(top: 120, right: 16),
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 230,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [BoxShadow(blurRadius: 20, color: Colors.black12)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _menuItem(
                      AppLocalizations.of(context).profileMenuCalls,
                      ImagePath.callIcon,
                      onTap: () {
                        NavigationService.goBack;
                        NavigationService.navigateTo(AppRoutes.callHistoryView);
                      },
                    ),
                    _menuItem(
                      AppLocalizations.of(context).profileMenuEvents,
                      ImagePath.ownerCalenderIcon,
                      onTap: () {
                        NavigationService.goBack;
                        NavigationService.navigateTo(
                          AppRoutes.eventHistoryView,
                        );
                      },
                    ),
                    _menuItem(
                      AppLocalizations.of(context).profileMenuPayments,
                      ImagePath.paymentsIcon,
                      onTap: () {
                        NavigationService.goBack;
                        NavigationService.navigateTo(
                          AppRoutes.transactionsHistoryView,
                        );
                      },
                    ),
                    _menuItem(
                      AppLocalizations.of(context).profileMenuDocumentsMedia,
                      ImagePath.documentAndMediaIcon,
                      onTap: () {
                        NavigationService.goBack;
                        NavigationService.navigateTo(
                          AppRoutes.documentsMediaView,
                        );
                      },
                    ),
                    _menuItem(
                      _isMuted
                          ? 'Unmute'
                          : AppLocalizations.of(context).profileMenuMute,
                      ImagePath.muteIcon,
                      iconWidget:
                          _isMuted
                              ? SvgPicture.string(
                                _unmuteIconSvg,
                                width: 20,
                                height: 20,
                              )
                              : null,
                      onTap: () async {
                        NavigationService.goBack;
                        if (_isMuted) {
                          setState(() => _isMuted = false);
                          ShowAppMessage.showToast('Notifications unmuted');
                          return;
                        }
                        final period = await MuteNotificationsDialog.show(
                          NavigationService.context,
                        );
                        if (period == null) return;
                        setState(() => _isMuted = true);
                        ShowAppMessage.showToast(
                          period == 'Forever'
                              ? 'Notifications muted'
                              : 'Notifications muted for $period',
                        );
                      },
                    ),
                    _menuItem(
                      AppLocalizations.of(context).profileMenuShareProfile,
                      ImagePath.shareIcon,
                      onTap: () {
                        NavigationService.goBack;
                        _shareProfile();
                      },
                    ),
                    Container(
                      height: 3.h,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        boxShadow: const [
                          BoxShadow(
                            offset: Offset(3, 6),
                            blurRadius: 14,
                            spreadRadius: 0,
                            color: Color(0x1A505050),
                          ),
                          BoxShadow(
                            offset: Offset(11, 23),
                            blurRadius: 25,
                            spreadRadius: 0,
                            color: Color(0x17505050),
                          ),
                          BoxShadow(
                            offset: Offset(25, 51),
                            blurRadius: 34,
                            spreadRadius: 0,
                            color: Color(0x0D505050),
                          ),
                          BoxShadow(
                            offset: Offset(45, 91),
                            blurRadius: 41,
                            spreadRadius: 0,
                            color: Color(0x03505050),
                          ),
                          BoxShadow(
                            offset: Offset(71, 142),
                            blurRadius: 45,
                            spreadRadius: 0,
                            color: Color(0x00505050),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () async {
                        Navigator.of(context).pop();
                        final result = await Navigator.of(context).pushNamed(
                          AppRoutes.reportUserView,
                          arguments: ReportUserArgs(
                            userName: _profiledUserName,
                            agentId: widget.userId,
                          ),
                        );
                        if (result == true && mounted) {
                          setState(() => _isReported = true);
                        }
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            SvgPicture.asset(
                              ImagePath.reportIcon,
                              width: 20,
                              height: 22,
                              fit: BoxFit.fill,
                            ),
                            8.horizontalSpace,
                            Text(
                              AppLocalizations.of(context).profileReport,
                              style: AppTextStyleSU.regular16(
                                AppColors.errorColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_isReported)
                      InkWell(
                        onTap: () {
                          Navigator.of(context).pop();
                          setState(() => _isReported = false);
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Text(
                                AppLocalizations.of(context).profileUnblock,
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, anim, __, child) {
        return FadeTransition(
          opacity: anim,
          child: ScaleTransition(
            scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
            child: child,
          ),
        );
      },
    );
  }

  /// Shares the viewed agent's profile via a Chottu deep link
  /// (`revun.chottu.link/profile/<userId>?name=<displayName>`).
  void _shareProfile() {
    final userId = widget.userId;
    if (userId == null || userId.isEmpty) {
      ShowAppMessage.showToast(
        AppLocalizations.of(context).profileUnavailable,
        type: ToastType.error,
      );
      return;
    }
    final query = {'name': _profiledUserName};
    // Canonical short link is built synchronously (instant share)...
    final link =
        Uri.parse(
          ChottuLinkService.shortLink('profile/$userId'),
        ).replace(queryParameters: query).toString();
    // ...and registered with Chottu in the background (best-effort).
    ChottuLinkService.generateLink(path: 'profile/$userId', queryParams: query);
    // iOS needs a non-zero source rect for the share popover.
    final box = context.findRenderObject() as RenderBox?;
    SharePlus.instance.share(
      ShareParams(
        text: "Check out $_profiledUserName's profile on Revun\n$link",
        sharePositionOrigin:
            box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      ),
    );
  }

  Widget _menuItem(
    String title,
    String iconPath, {
    VoidCallback? onTap,
    Widget? iconWidget,
  }) {
    return InkWell(
      onTap:
          onTap ??
          () {
            NavigationService.goBack;
            print("Tapped → $title");
          },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            iconWidget ?? SvgPicture.asset(iconPath, width: 20, height: 20),
            8.horizontalSpace,
            Text(title, style: AppTextStyleSU.regular16(AppColors.primaryText)),
          ],
        ),
      ),
    );
  }
}
