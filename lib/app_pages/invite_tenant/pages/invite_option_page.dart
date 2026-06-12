import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class InviteOptionPage extends StatefulWidget {
  /// The reserve the new occupant will be linked to (sent as `tenant_stay_id`
  /// by every downstream add-occupant flow).
  final String? tenantStayId;

  const InviteOptionPage({super.key, this.tenantStayId});

  @override
  State<InviteOptionPage> createState() => _InviteOptionPageState();
}

class _InviteOptionPageState extends State<InviteOptionPage> {
  int? selectedOption;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).inviteTenantAddOccupantTitle,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: RichText(
                text: TextSpan(
                  text: AppLocalizations.of(context).inviteTenantAddAnPrefix,
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  children: [
                    TextSpan(
                      text: AppLocalizations.of(context).inviteTenantOccupant,
                      style: AppTextStyleSU.semiBold24(
                        AppColors.newPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            24.verticalSpace,
            Image.asset(
              "assets/images/add_occupant.png",
              height: 200,
              width: double.infinity,
            ),
            24.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                AppLocalizations.of(context).inviteTenantChooseOptionSubtitle,
                style: AppTextStyleSU.regular16(
                  AppColors.secondaryText,
                  textHeight: 22 / 16,
                ).copyWith(letterSpacing: -.2),
              ),
            ),
            24.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: _buildOptionTile(
                index: 0,
                icon: SvgPicture.string(
                  '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15.5 10.5C15.5 10.0404 15.4095 9.58525 15.2336 9.16061C15.0577 8.73597 14.7999 8.35013 14.4749 8.02513C14.1499 7.70012 13.764 7.44231 13.3394 7.26642C12.9148 7.09053 12.4596 7 12 7C11.5404 7 11.0852 7.09053 10.6606 7.26642C10.236 7.44231 9.85013 7.70012 9.52513 8.02513C9.20012 8.35013 8.94231 8.73597 8.76642 9.16061C8.59053 9.58525 8.5 10.0404 8.5 10.5C8.5 11.4283 8.86875 12.3185 9.52513 12.9749C10.1815 13.6313 11.0717 14 12 14C12.9283 14 13.8185 13.6313 14.4749 12.9749C15.1313 12.3185 15.5 11.4283 15.5 10.5Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M22 12C22 6.477 17.523 2 12 2C6.477 2 2 6.477 2 12C2 17.523 6.477 22 12 22C17.523 22 22 17.523 22 12Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M18 20C18 18.4087 17.3679 16.8826 16.2426 15.7574C15.1174 14.6321 13.5913 14 12 14C10.4087 14 8.88258 14.6321 7.75736 15.7574C6.63214 16.8826 6 18.4087 6 20" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                ),
                label: AppLocalizations.of(context).inviteTenantInviteToRevun,
              ),
            ),
            16.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: _buildOptionTile(
                index: 1,
                icon: SvgPicture.string(
                  '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M11.4678 1.48145C11.7708 1.21072 12.2292 1.21072 12.5322 1.48145L14.7246 3.44043C15.1127 3.78704 15.6074 3.9913 16.127 4.02051L19.0615 4.18555C19.4672 4.20835 19.7916 4.53281 19.8145 4.93848L19.9795 7.87305C20.0087 8.3926 20.213 8.88727 20.5596 9.27539L22.5186 11.4678C22.7893 11.7708 22.7893 12.2292 22.5186 12.5322L20.5596 14.7246C20.213 15.1127 20.0087 15.6074 19.9795 16.127L19.8145 19.0615C19.7916 19.4672 19.4672 19.7916 19.0615 19.8145L16.127 19.9795C15.6074 20.0087 15.1127 20.213 14.7246 20.5596L12.5322 22.5186C12.2292 22.7893 11.7708 22.7893 11.4678 22.5186L9.27539 20.5596C8.88727 20.213 8.3926 20.0087 7.87305 19.9795L4.93848 19.8145C4.53281 19.7916 4.20835 19.4672 4.18555 19.0615L4.02051 16.127C3.9913 15.6074 3.78704 15.1127 3.44043 14.7246L1.48145 12.5322C1.21072 12.2292 1.21072 11.7708 1.48145 11.4678L3.44043 9.27539C3.78704 8.88727 3.9913 8.3926 4.02051 7.87305L4.18555 4.93848C4.20835 4.53281 4.53281 4.20835 4.93848 4.18555L7.87305 4.02051C8.3926 3.9913 8.88727 3.78704 9.27539 3.44043L11.4678 1.48145Z" stroke="#001D3D" stroke-width="1.5"/>
<path d="M8.52734 12.2344L11.0273 14.7344L16.0273 9.73438" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                ),
                label: AppLocalizations.of(context).inviteTenantFindExistingUser,
              ),
            ),
            16.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: _buildOptionTile(
                index: 2,
                icon: SvgPicture.string(
                  '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M22 21V19C22 17.1362 20.7252 15.5701 19 15.126M15.5 3.29076C16.9659 3.88415 18 5.32131 18 7C18 8.67869 16.9659 10.1159 15.5 10.7092M17 21C17 19.1362 17 18.2044 16.6955 17.4693C16.2895 16.4892 15.5108 15.7105 14.5307 15.3045C13.7956 15 12.8638 15 11 15H8C6.13623 15 5.20435 15 4.46927 15.3045C3.48915 15.7105 2.71046 16.4892 2.30448 17.4693C2 18.2044 2 19.1362 2 21M13.5 7C13.5 9.20914 11.7091 11 9.5 11C7.29086 11 5.5 9.20914 5.5 7C5.5 4.79086 7.29086 3 9.5 3C11.7091 3 13.5 4.79086 13.5 7Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                ),
                label: AppLocalizations.of(context).inviteTenantChooseFromContacts,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
        child: AppCommonButton(
          isDisabled: selectedOption == null,
          text: AppLocalizations.of(context).continueButton,
          onPressed: () async {
            dynamic result;
            final args = {'tenantStayId': widget.tenantStayId};
            switch (selectedOption) {
              case 0:
                result = await NavigationService.navigateTo(
                  AppRoutes.inviteOccupantInfoView,
                  arguments: args,
                );
                break;
              case 1:
                result = await NavigationService.navigateTo(
                  AppRoutes.addExistingView,
                  arguments: args,
                );
                break;
              case 2:
                result = await NavigationService.navigateTo(
                  AppRoutes.contactsListView,
                  arguments: args,
                );
                break;
            }
            if (result is Map<String, dynamic> && mounted) {
              // Record how this occupant was added so the reserve API can
              // report it via `how_you_add_occupants`.
              result['howYouAddOccupants'] = switch (selectedOption) {
                0 => 'invite',
                1 => 'existing',
                2 => 'contacts',
                _ => 'manual',
              };
              Navigator.pop(context, result);
            }
          },
          backgroundColor: AppColors.newPrimaryColor,
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required int index,
    required Widget icon,
    required String label,
  }) {
    final isSelected = selectedOption == index;
    return InkWell(
      borderRadius: BorderRadius.circular(8.r),
      onTap: () {
        setState(() {
          selectedOption = index;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 13.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          color:
              isSelected
                  ? AppColors.newPrimaryColor.withValues(alpha: 0.04)
                  : null,
          border: Border.all(
            color:
                isSelected
                    ? AppColors.newPrimaryColor
                    : AppColors.fieldBorderColor,
            width: isSelected ? 2 : 1.5,
          ),
        ),
        child: Row(
          children: [
            icon,
            12.horizontalSpace,
            Text(
              label,
              style:
                  isSelected
                      ? AppTextStyleSU.semiBold16(AppColors.primaryText)
                      : AppTextStyleSU.regular16(AppColors.primaryText),
            ),
          ],
        ),
      ),
    );
  }
}
