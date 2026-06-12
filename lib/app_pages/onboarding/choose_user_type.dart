import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

enum UserRole {
  tenant(0),
  owner(1),
  realtor(2);

  final int value;

  const UserRole(this.value);

  static UserRole fromValue(int value) {
    switch (value) {
      case 1:
        return UserRole.owner;
      case 2:
        return UserRole.realtor;
      default:
        return UserRole.tenant;
    }
  }

  static UserRole fromString(String value) {
    switch (value) {
      case 'owner':
        return UserRole.owner;
      case 'realtor':
        return UserRole.realtor;
      default:
        return UserRole.tenant;
    }
  }
}

class ChooseUserType extends StatefulWidget {
  const ChooseUserType({super.key});

  @override
  State<ChooseUserType> createState() => _ChooseUserTypeState();
}

class _ChooseUserTypeState extends State<ChooseUserType> {
  /// Role cards built from [AppLocalizations] at render time so the
  /// titles/descriptions follow the active locale. Can't be static-const
  /// (no `BuildContext` at static-init); the SVG icons stay inline.
  List<_RoleData> _roles(AppLocalizations l10n) => [
    _RoleData(
      icon:
          '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect width="48" height="48" rx="24" fill="white"/>
<mask id="mask0_304_47074" style="mask-type:luminance" maskUnits="userSpaceOnUse" x="10" y="10" width="28" height="28">
<path d="M37.9746 37.9746V10.0254H10.0254V37.9746H37.9746Z" fill="white" stroke="white" stroke-width="0.0510417"/>
</mask>
<g mask="url(#mask0_304_47074)">
<path d="M27.2813 32.2578C25.4691 32.2578 24 33.7269 24 35.5391V37.1797H30.5625V35.5391C30.5625 33.7269 29.0934 32.2578 27.2813 32.2578Z" stroke="#0047B3" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M29.1914 30.3438C29.1914 31.4009 28.3345 32.2578 27.2773 32.2578C26.2202 32.2578 25.3633 31.4009 25.3633 30.3438C25.3633 29.2866 26.2202 28.4297 27.2773 28.4297C28.3345 28.4297 29.1914 29.2866 29.1914 30.3438Z" stroke="#0047B3" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M20.7188 32.2578C22.5309 32.2578 24 33.7269 24 35.5391V37.1797H17.4375V35.5391C17.4375 33.7269 18.9066 32.2578 20.7188 32.2578Z" stroke="#0047B3" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M18.8008 30.3438C18.8008 31.4009 19.6577 32.2578 20.7148 32.2578C21.772 32.2578 22.6289 31.4009 22.6289 30.3438C22.6289 29.2866 21.772 28.4297 20.7148 28.4297C19.6577 28.4297 18.8008 29.2866 18.8008 30.3438Z" stroke="#0047B3" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M37.1758 37.1797H10.8164" stroke="#0047B3" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M13.6016 21.5155V37.1797H34.3828V21.5155" stroke="#0047B3" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M33.2891 17.0781V10.82H30.0078V15.1641" stroke="#0047B3" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M24.8267 12.131C24.3158 11.833 23.6841 11.833 23.1733 12.131L11.6891 18.83C11.185 19.1241 10.875 19.6638 10.875 20.2474C10.875 21.5137 12.2487 22.3028 13.3426 21.6646L24 15.4475L34.6574 21.6646C35.7513 22.3028 37.125 21.5137 37.125 20.2474C37.125 19.6638 36.815 19.1241 36.3109 18.83L24.8267 12.131Z" stroke="#0047B3" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M24 20.8955C23.2494 20.1449 22.0324 20.1449 21.2817 20.8955C20.5311 21.6461 20.5311 22.8631 21.2817 23.6138L24 26.332L26.7183 23.6138C27.469 22.8631 27.469 21.6461 26.7183 20.8955C25.9676 20.1449 24.7507 20.1449 24 20.8955Z" stroke="#0047B3" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
</g>
</svg>
''',
      title: l10n.chooseRoleTenantTitle,
      description: l10n.chooseRoleTenantDesc,
    ),
    _RoleData(
      icon:
          '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect width="48" height="48" rx="24" fill="white"/>
<path d="M12.2227 35.4535H36.3347M20.276 12.5469H27.2933C28.2525 12.5472 29.1722 12.9285 29.8503 13.6068C30.5284 14.2852 30.9093 15.2051 30.9093 16.1642V35.4535H16.6587V16.1642C16.6587 15.2048 17.0398 14.2847 17.7181 13.6064C18.3965 12.928 19.3166 12.5469 20.276 12.5469Z" stroke="#0047B3" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M21.18 17.3672H26.388M21.18 22.1899H26.388M30.9093 20.3805H31.8253C32.7847 20.3805 33.7048 20.7616 34.3831 21.44C35.0615 22.1184 35.4426 23.0385 35.4426 23.9979V35.4512M13.476 35.4512V26.4085M13.476 26.4085C13.2385 26.4085 13.0039 26.3624 12.7845 26.2715C12.5651 26.1806 12.3657 26.0474 12.1977 25.8794C12.0298 25.7115 11.8965 25.5121 11.8056 25.2927C11.7148 25.0732 11.668 24.838 11.668 24.6005V22.7925C11.668 22.555 11.7148 22.3198 11.8056 22.1004C11.8965 21.8809 12.0298 21.6816 12.1977 21.5136C12.3657 21.3456 12.5651 21.2124 12.7845 21.1215C13.0039 21.0306 13.2391 20.9839 13.4766 20.9839C13.7142 20.9839 13.9493 21.0306 14.1688 21.1215C14.3882 21.2124 14.5876 21.3456 14.7556 21.5136C14.9235 21.6816 15.0567 21.8809 15.1476 22.1004C15.2385 22.3198 15.2853 22.555 15.2853 22.7925V24.6005C15.2853 24.838 15.2385 25.0732 15.1476 25.2927C15.0567 25.5121 14.9235 25.7115 14.7556 25.8794C14.5876 26.0474 14.3882 26.1806 14.1688 26.2715C13.9493 26.3624 13.7135 26.4085 13.476 26.4085ZM23.592 27.0112H24.0253C24.2628 27.0112 24.4981 27.058 24.7175 27.1489C24.9369 27.2399 25.1363 27.3732 25.3042 27.5412C25.4721 27.7092 25.6053 27.9087 25.6961 28.1282C25.7868 28.3477 25.8335 28.583 25.8333 28.8205V35.4512H21.7826V28.8205C21.7825 28.5829 21.8291 28.3475 21.92 28.1279C22.0109 27.9083 22.1441 27.7088 22.3122 27.5407C22.4802 27.3727 22.6798 27.2394 22.8994 27.1486C23.119 27.0577 23.3543 27.011 23.592 27.0112Z" stroke="#0047B3" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
      title: l10n.chooseRoleOwnerTitle,
      description: l10n.chooseRoleOwnerDesc,
    ),
    _RoleData(
      icon:
          '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
    <rect width="48" height="48" rx="24" fill="white"/>
    <path d="M22.2613 16.0013L19.1119 30.7826C18.8613 31.9586 18.9986 32.3986 19.8626 33.244L23.3559 36.6586C23.8173 37.1093 24.0466 37.3346 24.3333 37.3346C24.6199 37.3346 24.8493 37.1093 25.3106 36.6586L28.8039 33.244C29.6679 32.3986 29.8053 31.9586 29.5546 30.7826L26.4053 16.0013M20.4093 12.1666C20.3186 11.468 20.2746 11.1186 20.4786 10.8933C20.6839 10.668 21.0466 10.668 21.7719 10.668H26.8959C27.6199 10.668 27.9826 10.668 28.1879 10.8946C28.3919 11.1186 28.3479 11.468 28.2573 12.1666L28.1906 12.6933C27.9999 14.1706 27.9053 14.9093 27.4306 15.388C27.3524 15.4671 27.2688 15.5386 27.1799 15.6026C26.6319 16.0013 25.8653 16.0013 24.3333 16.0013C22.7999 16.0013 22.0346 16.0013 21.4866 15.6026C21.3978 15.5385 21.3144 15.4671 21.2373 15.3893C20.7613 14.9093 20.6666 14.1706 20.4773 12.6933L20.4093 12.1666Z" stroke="#0047B3" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
    <path d="M19.667 28C18.8563 28.924 18.1697 29.3333 17.667 29.3333C17.0203 29.3333 15.8577 27.7067 15.3417 26.5267C15.1003 25.9747 14.979 25.6973 15.003 25.348C15.027 24.9973 15.1857 24.7427 15.503 24.2307C17.2963 21.3373 20.3523 18.6933 22.3337 16" stroke="#0047B3" stroke-width="2" stroke-linejoin="round"/>
    </svg>
    ''',
      title: l10n.chooseRoleRealtorTitle,
      description: l10n.chooseRoleRealtorDesc,
    ),
  ];

  void _onRoleSelected(int index) async {
    await PreferencesManager.setString(
      "userRole",
      UserRole.fromValue(index).name,
    );
    NavigationService.navigateToReplacement(AppRoutes.loginView);
  }

  @override
  Widget build(BuildContext context) {
    final roles = _roles(AppLocalizations.of(context));
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16.h),
              _buildLanguageRow(),
              SizedBox(height: 16.h),
              SvgPicture.asset(ImagePath.logoIcon, width: 50),
              SizedBox(height: 16.h),
              _buildTitle(),
              SizedBox(height: 20.h),
              Text(
                AppLocalizations.of(context).chooseUserTypeSubtitle,
                style: AppTextStyleSU.regular16(
                  AppColors.primaryColor,
                  textHeight: 1.375,
                ),
              ),
              SizedBox(height: 32.h),
              ListView.separated(
                shrinkWrap: true,
                primary: false,
                itemCount: roles.length,
                separatorBuilder: (_, __) => SizedBox(height: 16.h),
                itemBuilder: (context, index) {
                  return _RoleCard(
                    data: roles[index],
                    onTap: () => _onRoleSelected(index),
                  );
                },
              ),
              20.verticalSpace,
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageRow() {
    return GestureDetector(
      onTap: () {
        NavigationService.navigateTo(AppRoutes.chooseLanguageView);
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: AppColors.searchFieldBGColor,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  ImagePath.englishLanguageIcon,
                  width: 24.w,
                  height: 24.h,
                ),
                SizedBox(width: 8.w),
                Icon(
                  Icons.translate,
                  size: 20.w,
                  color: AppColors.primaryColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return ShaderMask(
      shaderCallback:
          (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primaryColor, AppColors.newPrimaryColor],
          ).createShader(bounds),
      child: Text(
        AppLocalizations.of(context).chooseUserTypeTitle,
        style: AppTextStyleSU.bold32(Colors.white, textHeight: 1.375),
      ),
    );
  }

  Widget _buildFooter() {
    return Center(
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: AppTextStyleSU.regular14(AppColors.secondaryText),
          children: [
            TextSpan(
              text: AppLocalizations.of(context).chooseUserTypeAgreementPrefix,
            ),
            TextSpan(
              text: AppLocalizations.of(context).chooseUserTypeTermsOfService,
              style: AppTextStyleSU.regular12(AppColors.newPrimaryColor),
              recognizer:
                  TapGestureRecognizer()
                    ..onTap = () {
                      // TODO: Open Terms of Service
                    },
            ),
            TextSpan(
              text: AppLocalizations.of(context).chooseUserTypeAgreementAnd,
            ),
            TextSpan(
              text: AppLocalizations.of(context).chooseUserTypePrivacyPolicy,
              style: AppTextStyleSU.regular12(AppColors.newPrimaryColor),
              recognizer:
                  TapGestureRecognizer()
                    ..onTap = () {
                      // TODO: Open Privacy Policy
                    },
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final _RoleData data;
  final VoidCallback onTap;

  const _RoleCard({required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.86),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Color(0x14005CE6),
              blurRadius: 2,
              offset: Offset(-2, 2),
              spreadRadius: 0,
            ),
          ],
        ),
        child: Row(
          children: [
            SvgPicture.string(data.icon),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: AppTextStyleSU.regular18(AppColors.primaryColor),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    data.description,
                    style: AppTextStyleSU.regular14(AppColors.secondaryText),
                  ),
                ],
              ),
            ),
            SizedBox(width: 2.w),
            SvgPicture.string(
              '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10 17L15 12L10 7" stroke="#003580" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleData {
  final String icon;
  final String title;
  final String description;

  const _RoleData({
    required this.icon,
    required this.title,
    required this.description,
  });
}
