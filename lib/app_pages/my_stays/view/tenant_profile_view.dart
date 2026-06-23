import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/photos_and_videos/photo_details_view.dart';
import 'package:revun/app_pages/profile/widgets/privacy_security_sheet.dart';
import 'package:revun/app_pages/property_details/video_details_view.dart';
import 'package:revun/app_pages/property_details/widgets/review_dialog_widget.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/common_widget/app_common_text_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

class TenantProfileScreen extends StatefulWidget {
  final String profileName;
  final bool signed;
  final String? image;

  /// Document whose pending signers the "Send Reminder" button reminds, and the
  /// id of the tenant shown on this profile. Both must be set for the button to
  /// call `POST /my-stays/documents/{documentId}/notify-signature`.
  final String? documentId;
  final String? tenantId;

  const TenantProfileScreen({
    super.key,
    required this.profileName,
    this.signed = true,
    this.image,
    this.documentId,
    this.tenantId,
  });

  @override
  State<TenantProfileScreen> createState() => _TenantProfileScreenState();
}

class _TenantProfileScreenState extends State<TenantProfileScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();

  bool isShowVideo = false;
  final ValueNotifier<bool> _showIntroBanner = ValueNotifier(true);
  bool isExpanded = false;
  bool _isSendingReminder = false;

  @override
  void initState() {
    super.initState();
  }

  /// Remind this tenant to sign via
  /// `POST /my-stays/documents/{documentId}/notify-signature`.
  Future<void> _sendReminder() async {
    final documentId = widget.documentId;
    if (_isSendingReminder) return;
    if (documentId == null || documentId.isEmpty) {
      ShowAppMessage.showToast(
        "No document is ready for reminders yet.",
        type: ToastType.error,
      );
      return;
    }

    setState(() => _isSendingReminder = true);
    final response = await MyStaysService.notifyPendingSigners(
      documentId,
      tenantId: widget.tenantId,
    );
    if (!mounted) return;
    setState(() => _isSendingReminder = false);

    final success = response != null &&
        (response['success'] == true || response['status'] == true);
    ShowAppMessage.showToast(
      response?['message']?.toString() ??
          (success
              ? "Reminder sent to ${widget.profileName}."
              : "Failed to send reminder."),
      type: success ? ToastType.success : ToastType.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).tenantProfileTitle,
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

      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
          16.w,
          widget.signed ? 16.h : 26.h,
          16.w,
          0,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(8.r)),
          boxShadow: [
            BoxShadow(
              offset: Offset(0, -4),
              blurRadius: 8,
              color: AppColors.primaryText.withValues(alpha: 0.08),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              if (!widget.signed)
                Expanded(
                  child: GestureDetector(
                    onTap: () => _showRemoveTenantDialog(context),
                    child: SizedBox(
                      height: 50.h,
                      child: Center(
                        child: Text(
                          AppLocalizations.of(context).tenantProfileRemove,
                          style: AppTextStyleSU.regular16(
                            AppColors.errorTextColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: GestureDetector(
                  onTap: _isSendingReminder ? null : _sendReminder,
                  child: Container(
                    height: 50.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: AppColors.newPrimaryColor,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.string(
                          '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.79389 17.4974C8.3815 18.016 9.15337 18.3307 9.99874 18.3307C10.8441 18.3307 11.616 18.016 12.2036 17.4974M1.91032 4.84731C1.89836 3.63785 2.55043 2.50843 3.60383 1.91406M18.0839 4.84731C18.0958 3.63785 17.4437 2.50844 16.3903 1.91407M14.9987 6.66406C14.9987 5.33798 14.472 4.06621 13.5343 3.12853C12.5966 2.19085 11.3248 1.66406 9.99874 1.66406C8.67266 1.66406 7.40089 2.19085 6.46321 3.12853C5.52553 4.06621 4.99874 5.33798 4.99874 6.66406C4.99874 9.23922 4.34913 11.0024 3.62346 12.1686C3.01135 13.1523 2.70529 13.6442 2.71651 13.7814C2.72894 13.9333 2.76113 13.9912 2.88356 14.082C2.99413 14.1641 3.49257 14.1641 4.48945 14.1641H15.508C16.5049 14.1641 17.0034 14.1641 17.1139 14.082C17.2364 13.9912 17.2685 13.9333 17.281 13.7814C17.2922 13.6442 16.9861 13.1523 16.374 12.1686C15.6484 11.0024 14.9987 9.23922 14.9987 6.66406Z" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                          height: 20.h,
                          width: 20.w,
                        ),
                        12.horizontalSpace,
                        Text(
                          AppLocalizations.of(context).tenantProfileSendReminder,
                          style: AppTextStyleSU.semiBold16(
                            AppColors.newPrimaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          children: [
            24.verticalSpace,
            _buildHeader(),
            24.verticalSpace,
            ValueListenableBuilder<bool>(
              valueListenable: _showIntroBanner,
              builder: (context, show, _) {
                if (!show) return const SizedBox.shrink();
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Stack(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.dividerColor,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(color: AppColors.fieldBorderColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(right: 24.w),
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).tenantProfileKeepCommunicationNotice,
                                style: AppTextStyleSU.regular14(
                                  AppColors.secondaryText,
                                ).copyWith(height: 19.6 / 14),
                              ),
                            ),
                            10.verticalSpace,
                            GestureDetector(
                              onTap: () => PrivacySecurityPage.show(context),
                              child: Text(
                                AppLocalizations.of(context).tenantProfileLearnMore,
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.newPrimaryColor,
                                ).copyWith(letterSpacing: 0.32),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => _showIntroBanner.value = false,
                          child: SizedBox(
                            height: 32.h,
                            width: 32.w,
                            child: Center(
                              child: SvgPicture.string(
                                '''<svg width="14" height="14" viewBox="0 0 14 14" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M13 1L1 13M1 1L13 13" stroke="#6A7282" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                                height: 14.h,
                                width: 14.w,
                                colorFilter: ColorFilter.mode(
                                  AppColors.disableButtonColor,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            28.verticalSpace,
            _statItem(),
            36.verticalSpace,
            _buildIntroductionTab(),
            40.verticalSpace,
            _buildReviewsTab(),
            24.verticalSpace,
          ],
        ),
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
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.profileName,
                style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
              ),
              8.verticalSpace,
              SvgPicture.string(
                '''<svg width="97" height="44" viewBox="0 0 97 44" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect width="97" height="44" rx="22" fill="#F6F7F8"/>
<path d="M14.0147 32.1234C13.9935 32.2297 13.9962 32.3394 14.0224 32.4445C14.0487 32.5497 14.098 32.6477 14.1668 32.7316C14.2355 32.8154 14.322 32.883 14.4199 32.9294C14.5179 32.9758 14.6249 32.9999 14.7333 33C14.7815 33.0001 14.8295 32.9952 14.8766 32.9853L20.2463 31.9111C21.7276 32.6303 23.3533 33.0027 25 33C27.1756 33 29.3023 32.3548 31.1113 31.1462C32.9202 29.9375 34.3301 28.2195 35.1627 26.2095C35.9952 24.1995 36.2131 21.9878 35.7886 19.854C35.3642 17.7202 34.3166 15.7602 32.7782 14.2218C31.2398 12.6835 29.2798 11.6358 27.146 11.2114C25.0122 10.7869 22.8005 11.0048 20.7905 11.8373C18.7805 12.6699 17.0625 14.0798 15.8538 15.8887C14.6452 17.6977 14 19.8244 14 22C13.9972 23.6467 14.3695 25.2724 15.0886 26.7538L14.0147 32.1234ZM25 12.4667C27.5284 12.4667 29.9532 13.4711 31.7411 15.2589C33.5289 17.0468 34.5333 19.4716 34.5333 22C34.5333 24.5284 33.5289 26.9532 31.7411 28.7411C29.9532 30.5289 27.5284 31.5333 25 31.5333C23.498 31.535 22.0174 31.1775 20.6817 30.4907C20.5783 30.4381 20.4639 30.4106 20.3479 30.4104C20.2998 30.4103 20.2518 30.4152 20.2047 30.4251L15.6686 31.3318L16.5753 26.796C16.6076 26.6341 16.5844 26.4661 16.5093 26.319C15.8224 24.9831 15.4649 23.5022 15.4667 22C15.4696 19.4725 16.4749 17.0493 18.2621 15.2621C20.0494 13.4749 22.4725 12.4696 25 12.4667Z" fill="#001D3D"/>
<path d="M20.6005 20.5292H29.4005C29.595 20.5292 29.7815 20.4519 29.9191 20.3144C30.0566 20.1769 30.1338 19.9903 30.1338 19.7958C30.1338 19.6013 30.0566 19.4148 29.9191 19.2773C29.7815 19.1398 29.595 19.0625 29.4005 19.0625H20.6005C20.406 19.0625 20.2195 19.1398 20.082 19.2773C19.9444 19.4148 19.8672 19.6013 19.8672 19.7958C19.8672 19.9903 19.9444 20.1769 20.082 20.3144C20.2195 20.4519 20.406 20.5292 20.6005 20.5292Z" fill="#001D3D"/>
<path d="M20.6005 24.9354H29.4005C29.595 24.9354 29.7815 24.8582 29.9191 24.7206C30.0566 24.5831 30.1338 24.3966 30.1338 24.2021C30.1338 24.0076 30.0566 23.8211 29.9191 23.6835C29.7815 23.546 29.595 23.4688 29.4005 23.4688H20.6005C20.406 23.4688 20.2195 23.546 20.082 23.6835C19.9444 23.8211 19.8672 24.0076 19.8672 24.2021C19.8672 24.3966 19.9444 24.5831 20.082 24.7206C20.2195 24.8582 20.406 24.9354 20.6005 24.9354Z" fill="#001D3D"/>
<path d="M53.0547 16.2109C54.5078 16.2109 55.6354 16.5938 56.4375 17.3594C57.2396 18.125 57.6849 18.9948 57.7734 19.9688H56.2578C56.0859 19.2292 55.7422 18.6432 55.2266 18.2109C54.7161 17.7786 53.9974 17.5625 53.0703 17.5625C51.9401 17.5625 51.026 17.9609 50.3281 18.7578C49.6354 19.5495 49.2891 20.7656 49.2891 22.4062C49.2891 23.75 49.6016 24.8411 50.2266 25.6797C50.8568 26.513 51.7943 26.9297 53.0391 26.9297C54.1849 26.9297 55.0573 26.4896 55.6562 25.6094C55.974 25.1458 56.2109 24.5365 56.3672 23.7812H57.8828C57.7474 24.9896 57.2995 26.0026 56.5391 26.8203C55.6276 27.8047 54.3984 28.2969 52.8516 28.2969C51.5182 28.2969 50.3984 27.8932 49.4922 27.0859C48.2995 26.0182 47.7031 24.3698 47.7031 22.1406C47.7031 20.4479 48.151 19.0599 49.0469 17.9766C50.0156 16.7995 51.3516 16.2109 53.0547 16.2109ZM59.5938 16.4844H61V20.7656C61.3333 20.3438 61.6328 20.0469 61.8984 19.875C62.3516 19.5781 62.9167 19.4297 63.5938 19.4297C64.8073 19.4297 65.6302 19.8542 66.0625 20.7031C66.2969 21.1667 66.4141 21.8099 66.4141 22.6328V28H64.9688V22.7266C64.9688 22.112 64.8906 21.6615 64.7344 21.375C64.4792 20.9167 64 20.6875 63.2969 20.6875C62.7135 20.6875 62.1849 20.888 61.7109 21.2891C61.237 21.6901 61 22.4479 61 23.5625V28H59.5938V16.4844ZM69.5781 25.7734C69.5781 26.1797 69.7266 26.5 70.0234 26.7344C70.3203 26.9688 70.6719 27.0859 71.0781 27.0859C71.5729 27.0859 72.0521 26.9714 72.5156 26.7422C73.2969 26.362 73.6875 25.7396 73.6875 24.875V23.7422C73.5156 23.8516 73.2943 23.9427 73.0234 24.0156C72.7526 24.0885 72.487 24.1406 72.2266 24.1719L71.375 24.2812C70.8646 24.349 70.4818 24.4557 70.2266 24.6016C69.7943 24.8464 69.5781 25.237 69.5781 25.7734ZM72.9844 22.9297C73.3073 22.888 73.5234 22.7526 73.6328 22.5234C73.6953 22.3984 73.7266 22.2188 73.7266 21.9844C73.7266 21.5052 73.5547 21.1589 73.2109 20.9453C72.8724 20.7266 72.3854 20.6172 71.75 20.6172C71.0156 20.6172 70.4948 20.8151 70.1875 21.2109C70.0156 21.4297 69.9036 21.7552 69.8516 22.1875H68.5391C68.5651 21.1562 68.8984 20.4401 69.5391 20.0391C70.1849 19.6328 70.9323 19.4297 71.7812 19.4297C72.7656 19.4297 73.5651 19.6172 74.1797 19.9922C74.7891 20.3672 75.0938 20.9505 75.0938 21.7422V26.5625C75.0938 26.7083 75.1224 26.8255 75.1797 26.9141C75.2422 27.0026 75.3698 27.0469 75.5625 27.0469C75.625 27.0469 75.6953 27.0443 75.7734 27.0391C75.8516 27.0286 75.9349 27.0156 76.0234 27V28.0391C75.8047 28.1016 75.638 28.1406 75.5234 28.1562C75.4089 28.1719 75.2526 28.1797 75.0547 28.1797C74.5703 28.1797 74.2188 28.0078 74 27.6641C73.8854 27.4818 73.8047 27.224 73.7578 26.8906C73.4714 27.2656 73.0599 27.5911 72.5234 27.8672C71.987 28.1432 71.3958 28.2812 70.75 28.2812C69.974 28.2812 69.3385 28.0469 68.8438 27.5781C68.3542 27.1042 68.1094 26.513 68.1094 25.8047C68.1094 25.0286 68.3516 24.4271 68.8359 24C69.3203 23.5729 69.9557 23.3099 70.7422 23.2109L72.9844 22.9297ZM77.6875 17.2969H79.1094V19.6328H80.4453V20.7812H79.1094V26.2422C79.1094 26.5339 79.2083 26.7292 79.4062 26.8281C79.5156 26.8854 79.6979 26.9141 79.9531 26.9141C80.0208 26.9141 80.0938 26.9141 80.1719 26.9141C80.25 26.9089 80.3411 26.901 80.4453 26.8906V28C80.2839 28.0469 80.1146 28.0807 79.9375 28.1016C79.7656 28.1224 79.5781 28.1328 79.375 28.1328C78.7188 28.1328 78.2734 27.9661 78.0391 27.6328C77.8047 27.2943 77.6875 26.8568 77.6875 26.3203V20.7812H76.5547V19.6328H77.6875V17.2969Z" fill="#001D3D"/>
</svg>
''',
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
                            AppLocalizations.of(context).tenantProfileRating,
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
                          AppLocalizations.of(context).tenantProfilePoints,
                          style: AppTextStyleSU.regular16(AppColors.lightText),
                        ),
                      ),
                    ],
                  ),
                ],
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).tenantProfileIntroduction,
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
                    widget.image ?? ImagePath.ownerVideoImage,
                    height: 297,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

          const SizedBox(height: 16),

          Text(
            AppLocalizations.of(context).tenantProfileIntroductionBody,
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
                  ? AppLocalizations.of(context).tenantProfileReadLess
                  : AppLocalizations.of(context).tenantProfileReadMore,
              style: AppTextStyleSU.semiBold16(AppColors.secondaryText),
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
                  AppLocalizations.of(context).tenantProfileReviews,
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
            child: Row(
              children: [
                _reviewItem(
                  name: "James C",
                  title: AppLocalizations.of(context).tenantProfileRoleLandlord,
                  avatar: ImagePath.ownerTempImage2,
                  text:
                      AppLocalizations.of(context).tenantProfileReviewGreatCare,
                ),

                _reviewItem(
                  name: "Olivia B",
                  title: AppLocalizations.of(context).tenantProfileRolePlumber,
                  avatar: ImagePath.ownerTempImage3,
                  text:
                      AppLocalizations.of(
                        context,
                      ).tenantProfileReviewResponsible,
                ),

                _reviewItem(
                  name: "James C",
                  title: AppLocalizations.of(context).tenantProfileRoleManager,
                  avatar: ImagePath.profileImage1,
                  text:
                      AppLocalizations.of(
                        context,
                      ).tenantProfileReviewGreatCareShort,
                ),

                _reviewItem(
                  name: "Olivia B",
                  title: AppLocalizations.of(context).tenantProfileRoleTenant,
                  avatar: ImagePath.ownerTempImage2,
                  text:
                      AppLocalizations.of(
                        context,
                      ).tenantProfileReviewResponsible,
                ),
                _reviewItem(
                  name: "James C",
                  title: AppLocalizations.of(context).tenantProfileRoleAgent,
                  avatar: ImagePath.ownerTempImage3,
                  text:
                      AppLocalizations.of(
                        context,
                      ).tenantProfileReviewResponsible,
                ),
                if (showMore)
                  _reviewItem(
                    name: "James C",
                    title: AppLocalizations.of(context).tenantProfileRoleServer,
                    avatar: ImagePath.ownerTempImage2,
                    text:
                        AppLocalizations.of(
                          context,
                        ).tenantProfileReviewGreatCareShort,
                  ),
                if (showMore)
                  _reviewItem(
                    name: "Olivia B",
                    title: AppLocalizations.of(context).tenantProfileRoleDriver,
                    avatar: ImagePath.ownerTempImage3,
                    text:
                        AppLocalizations.of(
                          context,
                        ).tenantProfileReviewResponsible,
                  ),
                if (showMore)
                  _reviewItem(
                    name: "James C",
                    title:
                        AppLocalizations.of(context).tenantProfileRoleGardener,
                    avatar: ImagePath.profileImage1,
                    text:
                        AppLocalizations.of(
                          context,
                        ).tenantProfileReviewResponsible,
                  ),
                AppCommonTextButton(
                  width: 180,
                  fontStyle: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  text:
                      showMore
                          ? AppLocalizations.of(context).tenantProfileShowLess
                          : AppLocalizations.of(context).tenantProfileShowMore,
                  onPressed: () {
                    setState(() {
                      showMore = !showMore;
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool showMore = false;

  Widget _reviewItem({
    required String name,
    required String title,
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
                    Container(
                      height: 42.h,
                      width: 42.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        image: DecorationImage(
                          image: AssetImage(avatar),
                          fit: BoxFit.cover,
                        ),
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
                      AppLocalizations.of(context).tenantProfileThreeDaysAgo,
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
      barrierLabel: "Menu",
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.2),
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
                      AppLocalizations.of(context).tenantProfileMenuCalls,
                      ImagePath.callIcon,
                    ),
                    _menuItem(
                      AppLocalizations.of(context).tenantProfileMenuEvents,
                      ImagePath.ownerCalenderIcon,
                    ),
                    _menuItem(
                      AppLocalizations.of(context).tenantProfileMenuPayments,
                      ImagePath.paymentsIcon,
                    ),
                    _menuItem(
                      AppLocalizations.of(
                        context,
                      ).tenantProfileMenuDocumentsMedia,
                      ImagePath.documentAndMediaIcon,
                    ),
                    _menuItem(
                      AppLocalizations.of(context).tenantProfileMenuMute,
                      ImagePath.muteIcon,
                    ),
                    _menuItem(
                      AppLocalizations.of(context).tenantProfileMenuShareProfile,
                      ImagePath.shareIcon,
                    ),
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
                      onTap: () {
                        NavigationService.goBack;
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
                              // colorFilter: ColorFilter.mode(Color(0xFF0A2342), BlendMode.srcIn),
                            ),
                            8.horizontalSpace,
                            Text(
                              AppLocalizations.of(context).tenantProfileReport,
                              style: AppTextStyleSU.regular16(
                                AppColors.errorColor,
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

  void _showRemoveTenantDialog(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Remove Tenant",
      barrierColor: AppColors.primaryColor.withValues(alpha: 0.3),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 355.w,
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24.r),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppLocalizations.of(context).tenantProfileRemoveTenant,
                      style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                      textAlign: TextAlign.center,
                    ),
                    24.verticalSpace,
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: AppTextStyleSU.regular16(
                          AppColors.primaryText,
                        ).copyWith(height: 20 / 16),
                        children: [
                          TextSpan(
                            text:
                                AppLocalizations.of(
                                  context,
                                ).tenantProfileRemoveDialogPrefix,
                          ),
                          TextSpan(
                            text:
                                AppLocalizations.of(
                                  context,
                                ).tenantProfileOfferToLease,
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                            ).copyWith(height: 20 / 16),
                          ),
                          TextSpan(
                            text:
                                AppLocalizations.of(
                                  context,
                                ).tenantProfileRemoveDialogSuffix,
                          ),
                        ],
                      ),
                    ),
                    16.verticalSpace,
                    Text(
                      AppLocalizations.of(
                        context,
                      ).tenantProfileRemoveDialogOwnerNote,
                      style: AppTextStyleSU.regular16(
                        AppColors.subTextColor,
                      ).copyWith(height: 20 / 16),
                      textAlign: TextAlign.center,
                    ),
                    24.verticalSpace,
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: SizedBox(
                              height: 50.h,
                              child: Center(
                                child: Text(
                                  AppLocalizations.of(context).cancel,
                                  style: AppTextStyleSU.regular18(
                                    AppColors.primaryText,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        15.horizontalSpace,
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.pop(context);
                            },
                            child: SizedBox(
                              height: 50.h,
                              child: Center(
                                child: Text(
                                  AppLocalizations.of(context).tenantProfileRemove,
                                  style: AppTextStyleSU.semiBold18(
                                    AppColors.errorTextColor,
                                  ),
                                ),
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
          ),
        );
      },
      transitionBuilder: (context, anim, _, child) {
        return FadeTransition(opacity: anim, child: child);
      },
    );
  }

  Widget _menuItem(String title, String iconPath) {
    return InkWell(
      onTap: () {
        NavigationService.goBack;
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
