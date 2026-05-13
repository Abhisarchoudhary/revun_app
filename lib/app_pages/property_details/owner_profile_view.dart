import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/api/api_service/chat_services.dart';
import 'package:rypm_app/app_pages/agent_profile_view/report_user_view.dart';
import 'package:rypm_app/app_pages/chat/cubit/chat/chat_cubit.dart';
import 'package:rypm_app/app_pages/chat/widgets/chat/channel_page.dart';
import 'package:rypm_app/app_pages/photos_and_videos/photo_details_view.dart';
import 'package:rypm_app/app_pages/property_details/owner_properties_page.dart';
import 'package:rypm_app/app_pages/property_details/video_details_view.dart';
import 'package:rypm_app/app_pages/property_details/widgets/review_dialog_widget.dart';
import 'package:rypm_app/common_widget/app_common_text_button.dart';
import 'package:rypm_app/common_widget/app_loader.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/show_app_message.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/svg_icon.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

class OwnerProfileScreen extends StatefulWidget {
  final bool isReviews;
  final String? ownerId;
  final String? ownerName;

  const OwnerProfileScreen({
    super.key,
    this.isReviews = false,
    this.ownerId,
    this.ownerName,
  });

  @override
  State<OwnerProfileScreen> createState() => _OwnerProfileScreenState();
}

class _OwnerProfileScreenState extends State<OwnerProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _controller;
  final ScrollController _scrollController = ScrollController();

  bool isShowVideo = false;
  bool _isReported = false;

  String get _profiledUserName => widget.ownerName ?? 'Andres H';

  Future<void> _openOwnerChat() async {
    final ownerId = widget.ownerId;
    if (ownerId == null || ownerId.isEmpty) {
      ShowAppMessage.showToast('Owner unavailable', type: ToastType.error);
      return;
    }

    final chatState = context.read<ChatCubit>().state;
    if (!chatState.isConnected || chatState.client == null) {
      ShowAppMessage.showToast('Chat is not connected', type: ToastType.error);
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
        otherUserId: ownerId,
        otherUserType: 'user',
      );

      if (channelResponse == null || channelResponse.data == null) {
        if (mounted) Navigator.of(context, rootNavigator: true).pop();
        ShowAppMessage.showToast('Failed to open chat', type: ToastType.error);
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
      ShowAppMessage.showToast('Failed to open chat', type: ToastType.error);
    }
  }

  @override
  void initState() {
    _controller = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (widget.isReviews) {
        _scrollController.animateTo(
          400,
          duration: Duration(milliseconds: 200),
          curve: Curves.bounceIn,
        );
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: 'Profile',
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

      body: Column(
        children: [
          24.verticalSpace,
          _buildHeader(),
          32.verticalSpace,
          _statItem(),
          40.verticalSpace,

          // ⭐ ENTIRE SCREEN SCROLLS (NO TABS)
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 341.w, child: _buildIntroductionTab()),
                  16.horizontalSpace,
                  SizedBox(width: 341.w, child: _buildReviewsTab()),
                ],
              ),
            ),
          ),
          24.verticalSpace,
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // PROFILE HEADER
  // ------------------------------------------------------------
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          Stack(
            children: [
              // CircleAvatar(
              //   backgroundImage: AssetImage(ImagePath.profileImage1),
              //   radius: 60,
              // ),
              Container(
                height: 120.h,
                width: 120.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: AssetImage(ImagePath.profileImageRounded),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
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
                _profiledUserName,
                style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
              ),
              8.verticalSpace,
              GestureDetector(
                onTap: _openOwnerChat,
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
                        "Chat",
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

  Widget _statItem() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap:
                    () => _scrollController.animateTo(
                      400,
                      duration: Duration(milliseconds: 200),
                      curve: Curves.bounceIn,
                    ),
                child: Column(
                  children: [
                    Text(
                      "4.7",
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                    ),
                    8.verticalSpace,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      textBaseline: TextBaseline.ideographic,
                      children: [
                        SvgPicture.asset(
                          ImagePath.starOutLineIcon,
                          height: 14.h,
                          width: 14.w,
                        ),
                        4.horizontalSpace,
                        Padding(
                          padding: const EdgeInsets.only(top: 3.0),
                          child: Text(
                            "Rating",
                            style: AppTextStyleSU.regular16(
                              AppColors.lightText,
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
              child: Column(
                children: [
                  Text(
                    "1358",
                    style: AppTextStyleSU.regular18(AppColors.primaryText),
                  ),
                  8.verticalSpace,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    textBaseline: TextBaseline.ideographic,
                    children: [
                      SvgPicture.asset(
                        ImagePath.pointIcon,
                        height: 16,
                        width: 16,
                      ),
                      4.horizontalSpace,
                      Padding(
                        padding: const EdgeInsets.only(top: 3.0),
                        child: Text(
                          "Points",
                          style: AppTextStyleSU.regular16(AppColors.lightText),
                        ),
                      ),
                    ],
                  ),
                ],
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
                      "6",
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                    ),
                    8.verticalSpace,
                    Row(
                      children: [
                        SvgPicture.asset(
                          ImagePath.homeBottomIcon,
                          height: 16,
                          width: 16,
                          colorFilter: const ColorFilter.mode(
                            Color(0xFF99A1AF),
                            BlendMode.srcIn,
                          ),
                        ),
                        4.horizontalSpace,
                        Padding(
                          padding: const EdgeInsets.only(top: 3.0),
                          child: Text(
                            "Properties",
                            style: AppTextStyleSU.regular16(
                              AppColors.lightText,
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

  // ------------------------------------------------------------
  // INTRODUCTION TAB
  // ------------------------------------------------------------
  Widget _buildIntroductionTab() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.fieldBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Introduction",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          24.verticalSpace,
          // Image Card
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(bottom: 24),
              child: Column(
                children: [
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
                    "I'm 27 years old and work full-time as a bank teller with a steady 9-to-5 schedule. Since my weekdays are usually structured, I really appreciate coming home to a space that feels calm, clean, and welcoming. I'm looking for a long-term living arrangement (12+ months) with a roommate who values mutual respect and a comfortable home environment.",
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                      textHeight: 1.4,
                    ),
                  ),
                  16.verticalSpace,
                  Text(
                    "I'd describe myself as more on the introverted side, but I enjoy occasional conversations, shared meals, or movie nights. I also value personal space and quiet time, so I'm respectful of boundaries. On weekends, I usually like to relax, catch up on reading, or explore new cafés around the city.",
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                      textHeight: 1.4,
                    ),
                  ),
                  16.verticalSpace,
                  Text(
                    "My ideal roommate would be someone who is considerate, responsible, and easygoing—someone who understands the importance of keeping common areas tidy and who communicates openly. I believe a good roommate relationship is built on trust, respect, and the little things that make daily life smoother for both people.",
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                      textHeight: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // REVIEWS TAB
  // ------------------------------------------------------------
  Widget _buildReviewsTab() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.fieldBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                "Reviews",
                style: AppTextStyleSU.semiBold18(AppColors.primaryText),
              ),
              Spacer(),
              Icon(Icons.star, color: AppColors.primaryText),
              Icon(Icons.star, color: AppColors.primaryText),
              Icon(Icons.star, color: AppColors.primaryText),
              Icon(Icons.star, color: AppColors.primaryText),
              Icon(Icons.star_half, color: AppColors.primaryText),
            ],
          ),

          16.verticalSpace,
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(bottom: 24),
              child: Column(
                children: [
                  _reviewItem(
                    name: "James C",
                    avatar: ImagePath.ownerTempImage2,
                    text:
                        "“John took great care of the property and was easy to communicate with. Very reliable and low-maintenance tenant.”",
                  ),

                  _reviewItem(
                    name: "Olivia B",
                    avatar: ImagePath.ownerTempImage3,
                    text:
                        "“John was a responsible tenant who paid rent on time. He kept the unit clean and followed all house rules.”",
                  ),

                  _reviewItem(
                    name: "James C",
                    avatar: ImagePath.profileImage1,
                    text: "John took great care of the property...",
                  ),

                  _reviewItem(
                    name: "Olivia B",
                    avatar: ImagePath.ownerTempImage2,
                    text:
                        "“John was a responsible tenant who paid rent on time. He kept the unit clean and followed all house rules.”",
                  ),
                  _reviewItem(
                    name: "James C",
                    avatar: ImagePath.ownerTempImage3,
                    text:
                        "“John was a responsible tenant who paid rent on time. He kept the unit clean and followed all house rules.”",
                  ),
                  if (showMore)
                    _reviewItem(
                      name: "James C",
                      avatar: ImagePath.ownerTempImage2,
                      text: "John took great care of the property...",
                    ),
                  if (showMore)
                    _reviewItem(
                      name: "Olivia B",
                      avatar: ImagePath.ownerTempImage3,
                      text:
                          "“John was a responsible tenant who paid rent on time. He kept the unit clean and followed all house rules.”",
                    ),
                  if (showMore)
                    _reviewItem(
                      name: "James C",
                      avatar: ImagePath.profileImage1,
                      text:
                          "“John was a responsible tenant who paid rent on time. He kept the unit clean and followed all house rules.”",
                    ),
                  AppCommonTextButton(
                    width: double.infinity,
                    fontStyle: AppTextStyleSU.semiBold16(AppColors.primaryText),
                    text: showMore ? "Show Less" : "Show More",
                    onPressed: () {
                      setState(() {
                        showMore = !showMore;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool showMore = false;

  Widget _reviewItem({
    required String name,
    required String avatar,
    required String text,
  }) {
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (context) => ReviewDialogWidget(avatar: avatar),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                // CircleAvatar(
                //   backgroundImage: AssetImage(ImagePath.profileImage1),
                //   radius: 60,
                // ),
                Container(
                  height: 100.h,
                  width: 100.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: AssetImage(avatar),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 5,
                  right: 4,
                  child: SvgIcon(
                    assetPath: ImagePath.verifiedBlueIcon,
                    height: 24.h,
                    width: 24.w,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                    ),
                    16.horizontalSpace,
                    Text(
                      text,
                      style: AppTextStyleSU.regular14(
                        AppColors.subTextColor,
                        textHeight: 1.29,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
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

  void _showProfileMenu(BuildContext context) {
    showGeneralDialog(
      barrierLabel: "Menu",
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
                    _menuItem("Calls", ImagePath.callIcon),
                    _menuItem("Events", ImagePath.ownerCalenderIcon),
                    _menuItem("Payments", ImagePath.paymentsIcon),
                    _menuItem(
                      "Documents & media",
                      ImagePath.documentAndMediaIcon,
                    ),
                    _menuItem("Mute", ImagePath.muteIcon),
                    _menuItem("Share profile", ImagePath.shareIcon),
                    Container(
                      height: 3.h,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6), // background: #F3F4F6
                        boxShadow: const [
                          BoxShadow(
                            offset: Offset(3, 6),
                            blurRadius: 14,
                            spreadRadius: 0,
                            color: Color(0x1A505050), // #5050501A
                          ),
                          BoxShadow(
                            offset: Offset(11, 23),
                            blurRadius: 25,
                            spreadRadius: 0,
                            color: Color(0x17505050), // #50505017
                          ),
                          BoxShadow(
                            offset: Offset(25, 51),
                            blurRadius: 34,
                            spreadRadius: 0,
                            color: Color(0x0D505050), // #5050500D
                          ),
                          BoxShadow(
                            offset: Offset(45, 91),
                            blurRadius: 41,
                            spreadRadius: 0,
                            color: Color(0x03505050), // #50505003
                          ),
                          BoxShadow(
                            offset: Offset(71, 142),
                            blurRadius: 45,
                            spreadRadius: 0,
                            color: Color(0x00505050), // #50505000 (transparent)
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
                              "Report",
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
                                "Unblock",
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

  Widget _menuItem(String title, String iconPath) {
    return InkWell(
      onTap: () {
        NavigationService.goBack;
        print("Tapped → $title");
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            SvgPicture.asset(
              iconPath,
              width: 20,
              height: 20,
              // colorFilter: ColorFilter.mode(Color(0xFF0A2342), BlendMode.srcIn),
            ),
            8.horizontalSpace,
            Text(title, style: AppTextStyleSU.regular16(AppColors.primaryText)),
          ],
        ),
      ),
    );
  }
}
