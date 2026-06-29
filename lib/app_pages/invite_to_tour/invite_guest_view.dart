import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/invite_to_tour/add_new_user_view.dart';
import 'package:revun/app_pages/invite_to_tour/choose_from_contacts_view.dart';
import 'package:revun/app_pages/invite_to_tour/find_existing_user_view.dart';
import 'package:revun/app_pages/invite_to_tour/widgets/invite_option_tile.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/services/chottu_link_service.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:share_plus/share_plus.dart';

class InviteGuestView extends StatefulWidget {
  final String? tourId;

  const InviteGuestView({super.key, this.tourId});

  @override
  State<InviteGuestView> createState() => _InviteGuestViewState();
}

class _InviteGuestViewState extends State<InviteGuestView> {
  int _selectedIndex = -1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).inviteToTourInviteGuest,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            _buildHeroImage(),
            24.verticalSpace,
            _buildOptionsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 32, 16, 12),
      child: RichText(
        text: TextSpan(
          style: AppTextStyleSU.bold24(AppColors.primaryColor),
          children: [
            TextSpan(
              text: AppLocalizations.of(context).inviteToTourInviteAPrefix,
            ),
            TextSpan(
              text: AppLocalizations.of(context).inviteToTourGuestHighlight,
              style: AppTextStyleSU.bold24(AppColors.newPrimaryColor),
            ),
            TextSpan(
              text: AppLocalizations.of(context).inviteToTourToTheEventSuffix,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroImage() {
    return SizedBox(
      height: 200.h,
      width: double.infinity,
      child: Image.asset(
        'assets/images/invite_guest_to_event.png',
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildOptionsSection() {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).inviteToTourChooseHowToInvite,
            style: AppTextStyleSU.regular16(AppColors.textSecondary),
          ),
          24.verticalSpace,
          _buildOptions(),
        ],
      ),
    );
  }

  /// Generates a Chottu deep link for this tour and opens the native share
  /// sheet (share_plus). When no [tourId] is available, the service falls back
  /// to the generic app link so the share never fails.
  Future<void> _shareInviteLink() async {
    final tourId = widget.tourId;
    final link = await ChottuLinkService.generateLink(
      path: (tourId != null && tourId.isNotEmpty) ? 'tour/$tourId' : '',
      socialTitle: AppLocalizations.of(context).inviteToTourInviteGuest,
    );
    if (!mounted) return;
    // RenderBox anchors the iOS/iPad share popover (required by share_plus).
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        text: link,
        sharePositionOrigin:
            box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      ),
    );
  }

  Widget _buildOptions() {
    return Column(
      children: [
        InviteOptionTile(
          svgIcon: _addNewUserSvg,
          label: AppLocalizations.of(context).inviteToTourAddNewUser,
          isSelected: _selectedIndex == 0,
          onTap: () {
            setState(() => _selectedIndex = 0);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddNewUserView(tourId: widget.tourId),
              ),
            );
          },
        ),
        16.verticalSpace,
        InviteOptionTile(
          svgIcon: _findExistingUserSvg,
          label: AppLocalizations.of(context).inviteToTourFindExistingUser,
          isSelected: _selectedIndex == 1,
          onTap: () {
            setState(() => _selectedIndex = 1);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FindExistingUserView(tourId: widget.tourId),
              ),
            );
          },
        ),
        16.verticalSpace,
        InviteOptionTile(
          svgIcon: _chooseFromContactsSvg,
          label: AppLocalizations.of(context).inviteToTourChooseFromContacts,
          isSelected: _selectedIndex == 2,
          onTap: () {
            setState(() => _selectedIndex = 2);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChooseFromContactsView(tourId: widget.tourId),
              ),
            );
          },
        ),
        16.verticalSpace,
        InviteOptionTile(
          svgIcon: _shareLinkSvg,
          label: AppLocalizations.of(context).inviteToTourShareInviteLink,
          isSelected: _selectedIndex == 3,
          onTap: () async {
            setState(() => _selectedIndex = 3);
            await _shareInviteLink();
          },
        ),
      ],
    );
  }

  static const _addNewUserSvg =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15.5 10.5C15.5 10.0404 15.4095 9.58525 15.2336 9.16061C15.0577 8.73597 14.7999 8.35013 14.4749 8.02513C14.1499 7.70012 13.764 7.44231 13.3394 7.26642C12.9148 7.09053 12.4596 7 12 7C11.5404 7 11.0852 7.09053 10.6606 7.26642C10.236 7.44231 9.85013 7.70012 9.52513 8.02513C9.20012 8.35013 8.94231 8.73597 8.76642 9.16061C8.59053 9.58525 8.5 10.0404 8.5 10.5C8.5 11.4283 8.86875 12.3185 9.52513 12.9749C10.1815 13.6313 11.0717 14 12 14C12.9283 14 13.8185 13.6313 14.4749 12.9749C15.1313 12.3185 15.5 11.4283 15.5 10.5Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M22 12C22 6.477 17.523 2 12 2C6.477 2 2 6.477 2 12C2 17.523 6.477 22 12 22C17.523 22 22 17.523 22 12Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M18 20C18 18.4087 17.3679 16.8826 16.2426 15.7574C15.1174 14.6321 13.5913 14 12 14C10.4087 14 8.88258 14.6321 7.75736 15.7574C6.63214 16.8826 6 18.4087 6 20" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  static const _findExistingUserSvg =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M11.4678 1.48145C11.7708 1.21072 12.2292 1.21072 12.5322 1.48145L14.7246 3.44043C15.1127 3.78704 15.6074 3.9913 16.127 4.02051L19.0615 4.18555C19.4672 4.20835 19.7916 4.53281 19.8145 4.93848L19.9795 7.87305C20.0087 8.3926 20.213 8.88727 20.5596 9.27539L22.5186 11.4678C22.7893 11.7708 22.7893 12.2292 22.5186 12.5322L20.5596 14.7246C20.213 15.1127 20.0087 15.6074 19.9795 16.127L19.8145 19.0615C19.7916 19.4672 19.4672 19.7916 19.0615 19.8145L16.127 19.9795C15.6074 20.0087 15.1127 20.213 14.7246 20.5596L12.5322 22.5186C12.2292 22.7893 11.7708 22.7893 11.4678 22.5186L9.27539 20.5596C8.88727 20.213 8.3926 20.0087 7.87305 19.9795L4.93848 19.8145C4.53281 19.7916 4.20835 19.4672 4.18555 19.0615L4.02051 16.127C3.9913 15.6074 3.78704 15.1127 3.44043 14.7246L1.48145 12.5322C1.21072 12.2292 1.21072 11.7708 1.48145 11.4678L3.44043 9.27539C3.78704 8.88727 3.9913 8.3926 4.02051 7.87305L4.18555 4.93848C4.20835 4.53281 4.53281 4.20835 4.93848 4.18555L7.87305 4.02051C8.3926 3.9913 8.88727 3.78704 9.27539 3.44043L11.4678 1.48145Z" stroke="#001D3D" stroke-width="1.5"/>
<path d="M8.52734 12.2344L11.0273 14.7344L16.0273 9.73438" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  static const _chooseFromContactsSvg =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M22 21V19C22 17.1362 20.7252 15.5701 19 15.126M15.5 3.29076C16.9659 3.88415 18 5.32131 18 7C18 8.67869 16.9659 10.1159 15.5 10.7092M17 21C17 19.1362 17 18.2044 16.6955 17.4693C16.2895 16.4892 15.5108 15.7105 14.5307 15.3045C13.7956 15 12.8638 15 11 15H8C6.13623 15 5.20435 15 4.46927 15.3045C3.48915 15.7105 2.71046 16.4892 2.30448 17.4693C2 18.2044 2 19.1362 2 21M13.5 7C13.5 9.20914 11.7091 11 9.5 11C7.29086 11 5.5 9.20914 5.5 7C5.5 4.79086 7.29086 3 9.5 3C11.7091 3 13.5 4.79086 13.5 7Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  static const _shareLinkSvg =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M4 12V20C4 20.5304 4.21071 21.0391 4.58579 21.4142C4.96086 21.7893 5.46957 22 6 22H18C18.5304 22 19.0391 21.7893 19.4142 21.4142C19.7893 21.0391 20 20.5304 20 20V12M16 6L12 2M12 2L8 6M12 2V15" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';
}
