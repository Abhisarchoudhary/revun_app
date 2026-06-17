import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/safety/widgets/emergency_dialog.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class SafetyToolsView extends StatefulWidget {
  final String? tourId;
  final String? agentId;

  const SafetyToolsView({super.key, this.tourId, this.agentId});

  @override
  State<SafetyToolsView> createState() => _SafetyToolsViewState();
}

class _SafetyToolsViewState extends State<SafetyToolsView> {
  bool _audioRecordingEnabled = true;
  bool _verifyWithCodesEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: SizedBox(
            height: 40.h,
            width: 40.w,
            child: const Icon(
              Icons.arrow_back_ios_new,
              size: 16,
              color: AppColors.primaryColor,
            ),
          ),
        ),
        centerTitle: true,
        title: Text(
          AppLocalizations.of(context).safetyToolsTitle,
          style: AppTextStyleSU.bold18(AppColors.primaryText),
        ),
        actions: [SizedBox(width: 48.w)],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context).safetyToolsSubtitle,
              style: AppTextStyleSU.regular16(AppColors.subTextColor),
            ),
            SizedBox(height: 16.h),
            _buildToolCards(),
            SizedBox(height: 16.h),
            _buildCall911Card(),
            SizedBox(height: 20.h),
            Divider(height: 2.h, color: AppColors.fieldBorderColor),
            SizedBox(height: 20.h),
            Text(
              AppLocalizations.of(context).safetyMeetWithConfidence,
              style: AppTextStyleSU.bold24(AppColors.primaryText),
            ),
            SizedBox(height: 12.h),
            Text(
              AppLocalizations.of(context).safetyPriorityMessage,
              style: AppTextStyleSU.regular16(
                AppColors.subTextColor,
                textHeight: 1.5,
              ),
            ),
            SizedBox(height: 20.h),
            Divider(height: 2.h, color: AppColors.fieldBorderColor),
            SizedBox(height: 20.h),
            _buildToggleRow(
              icon:
                  '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_29917_221155)">
<path d="M22.6663 12.0007C22.6663 17.8917 17.8907 22.6673 11.9997 22.6673C10.5808 22.6673 9.2267 22.3903 7.9884 21.8874C7.75141 21.7911 7.63291 21.743 7.53712 21.7215C7.44342 21.7005 7.37408 21.6929 7.27805 21.6929C7.17989 21.6928 7.07296 21.7107 6.85911 21.7463L2.64235 22.4491C2.20078 22.5227 1.97999 22.5595 1.82034 22.491C1.6806 22.4311 1.56925 22.3197 1.50932 22.18C1.44084 22.0203 1.47764 21.7995 1.55123 21.358L2.25403 17.1412C2.28967 16.9274 2.30749 16.8204 2.30748 16.7223C2.30746 16.6262 2.29978 16.5569 2.27878 16.4632C2.25731 16.3674 2.20918 16.2489 2.11293 16.0119C1.61003 14.7736 1.33301 13.4195 1.33301 12.0007C1.33301 6.10961 6.10864 1.33398 11.9997 1.33398C17.8907 1.33398 22.6663 6.10961 22.6663 12.0007Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M7.99967 14.6673C7.29243 14.6673 6.61415 14.3864 6.11406 13.8863C5.61396 13.3862 5.33301 12.7079 5.33301 12.0007C5.33301 11.2934 5.61396 10.6151 6.11406 10.115C6.61415 9.61494 7.29243 9.33398 7.99967 9.33398C8.70692 9.33398 9.3852 9.61494 9.88529 10.115C10.3854 10.6151 10.6663 11.2934 10.6663 12.0007C10.6663 12.7079 10.3854 13.3862 9.88529 13.8863C9.3852 14.3864 8.70692 14.6673 7.99967 14.6673ZM7.99967 14.6673H15.9997M15.9997 14.6673C15.2924 14.6673 14.6142 14.3864 14.1141 13.8863C13.614 13.3862 13.333 12.7079 13.333 12.0007C13.333 11.2934 13.614 10.6151 14.1141 10.115C14.6142 9.61494 15.2924 9.33398 15.9997 9.33398C16.7069 9.33398 17.3852 9.61494 17.8853 10.115C18.3854 10.6151 18.6663 11.2934 18.6663 12.0007C18.6663 12.7079 18.3854 13.3862 17.8853 13.8863C17.3852 14.3864 16.7069 14.6673 15.9997 14.6673Z" stroke="#001D3D" stroke-width="1.5"/>
</g>
<defs>
<clipPath id="clip0_29917_221155">
<rect width="24" height="24" fill="white"/>
</clipPath>
</defs>
</svg>
''',
              label: AppLocalizations.of(context).safetyMeetAudioRecording,
              value: _audioRecordingEnabled,
              onChanged: (val) {
                setState(() => _audioRecordingEnabled = val);
              },
            ),
            SizedBox(height: 24.h),
            _buildToggleRow(
              icon:
                  '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_29917_221164)">
<path d="M21.416 11C21.466 10.188 21.5 9.196 21.5 8C21.5 6.049 21.409 4.64 21.307 3.6715C21.191 2.575 20.348 1.794 19.2485 1.7125C17.836 1.6075 15.427 1.5 11.5 1.5C7.573 1.5 5.164 1.608 3.7515 1.7125C2.652 1.794 1.809 2.575 1.693 3.6715C1.591 4.6395 1.5 6.049 1.5 8C1.5 9.951 1.591 11.36 1.693 12.3285C1.809 13.425 2.652 14.206 3.7515 14.2875C5.164 14.3925 7.573 14.5 11.5 14.5C12.2153 14.5 12.882 14.4967 13.5 14.49M18.25 19V20M14.032 18.115C14.078 17.241 14.6935 16.636 15.5665 16.5755C16.1785 16.5335 17.0435 16.5 18.25 16.5C19.5265 16.5 20.416 16.5375 21.0265 16.583C21.825 16.643 22.398 17.1845 22.454 17.983C22.481 18.368 22.5 18.864 22.5 19.5C22.5021 20.0059 22.4868 20.5117 22.454 21.0165C22.398 21.8155 21.825 22.357 21.0265 22.4165C20.4165 22.4625 19.5265 22.5 18.25 22.5C16.9735 22.5 16.084 22.4625 15.4735 22.417C14.675 22.357 14.102 21.8155 14.046 21.017C14.0132 20.512 13.9979 20.006 14 19.5C14 18.934 14.013 18.479 14.032 18.115Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M20.5 16.5L20.409 14.56C20.3823 14.0054 20.1432 13.4823 19.7412 13.0992C19.3392 12.7161 18.8053 12.5024 18.25 12.5024C17.6947 12.5024 17.1608 12.7161 16.7588 13.0992C16.3568 13.4823 16.1177 14.0054 16.091 14.56L16 16.5M4.5 8C4.5 8.39782 4.65804 8.77936 4.93934 9.06066C5.22064 9.34196 5.60218 9.5 6 9.5C6.39782 9.5 6.77936 9.34196 7.06066 9.06066C7.34196 8.77936 7.5 8.39782 7.5 8C7.5 7.60218 7.34196 7.22064 7.06066 6.93934C6.77936 6.65804 6.39782 6.5 6 6.5C5.60218 6.5 5.22064 6.65804 4.93934 6.93934C4.65804 7.22064 4.5 7.60218 4.5 8ZM10 8C10 8.39782 10.158 8.77936 10.4393 9.06066C10.7206 9.34196 11.1022 9.5 11.5 9.5C11.8978 9.5 12.2794 9.34196 12.5607 9.06066C12.842 8.77936 13 8.39782 13 8C13 7.60218 12.842 7.22064 12.5607 6.93934C12.2794 6.65804 11.8978 6.5 11.5 6.5C11.1022 6.5 10.7206 6.65804 10.4393 6.93934C10.158 7.22064 10 7.60218 10 8ZM15.5 8C15.5 8.39782 15.658 8.77936 15.9393 9.06066C16.2206 9.34196 16.6022 9.5 17 9.5C17.3978 9.5 17.7794 9.34196 18.0607 9.06066C18.342 8.77936 18.5 8.39782 18.5 8C18.5 7.60218 18.342 7.22064 18.0607 6.93934C17.7794 6.65804 17.3978 6.5 17 6.5C16.6022 6.5 16.2206 6.65804 15.9393 6.93934C15.658 7.22064 15.5 7.60218 15.5 8Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_29917_221164">
<rect width="24" height="24" fill="white"/>
</clipPath>
</defs>
</svg>
''',
              label: AppLocalizations.of(context).safetyVerifyMeetWithCodes,
              value: _verifyWithCodesEnabled,
              onChanged: (val) {
                setState(() => _verifyWithCodesEnabled = val);
              },
            ),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  Widget _buildToolCards() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildToolCard(
          icon:
              '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<mask id="mask0_28546_205446" style="mask-type:luminance" maskUnits="userSpaceOnUse" x="0" y="0" width="40" height="40">
<path d="M0 0H40V40H0V0Z" fill="white"/>
</mask>
<g mask="url(#mask0_28546_205446)">
<path d="M20 24.6953C17.4112 24.6953 15.3125 22.5966 15.3125 20.0078V8.28906C15.3125 5.70023 17.4112 3.60156 20 3.60156C22.5888 3.60156 24.6875 5.70023 24.6875 8.28906V20.0078C24.6875 22.5966 22.5888 24.6953 20 24.6953Z" stroke="#001D3D" stroke-width="2.34375" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M29.375 15.3203V20.0078C29.375 25.1855 25.1777 29.3828 20 29.3828C14.8223 29.3828 10.625 25.1855 10.625 20.0078V15.3203" stroke="#001D3D" stroke-width="2.34375" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M20 29.3828V36.4141" stroke="#001D3D" stroke-width="2.34375" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M15.3125 17.6641H24.6875" stroke="#001D3D" stroke-width="2.34375" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M15.3125 12.9766H17.6563" stroke="#001D3D" stroke-width="2.34375" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M15.3125 8.28906H17.6563" stroke="#001D3D" stroke-width="2.34375" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M27.0313 36.4141H12.9688" stroke="#001D3D" stroke-width="2.34375" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M22.3438 12.9766H24.6875" stroke="#001D3D" stroke-width="2.34375" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M22.3438 8.28906H24.6875" stroke="#001D3D" stroke-width="2.34375" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M5.9375 12.9766V17.6641" stroke="#001D3D" stroke-width="2.34375" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M1.17188 8.28906V22.3516" stroke="#001D3D" stroke-width="2.34375" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M34.0625 12.9766V17.6641" stroke="#001D3D" stroke-width="2.34375" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M38.8281 8.28906V22.3516" stroke="#001D3D" stroke-width="2.34375" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
</g>
</svg>
''',
          label: AppLocalizations.of(context).safetyRecordAudio,
          onTap: () {
            // TODO: Implement record audio
          },
        ),
        SizedBox(width: 16.w),
        _buildToolCard(
          icon:
              '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M11.667 25.0007H17.382M11.667 18.334H25.0003M22.5003 3.33398H14.167C13.8387 3.33398 13.5136 3.39865 13.2103 3.52429C12.907 3.64992 12.6314 3.83407 12.3992 4.06622C12.1671 4.29836 11.9829 4.57396 11.8573 4.87728C11.7317 5.18059 11.667 5.50568 11.667 5.83398C11.667 6.16229 11.7317 6.48738 11.8573 6.79069C11.9829 7.09401 12.1671 7.36961 12.3992 7.60175C12.6314 7.8339 12.907 8.01805 13.2103 8.14368C13.5136 8.26932 13.8387 8.33398 14.167 8.33398H22.5003C23.1634 8.33398 23.7993 8.07059 24.2681 7.60175C24.7369 7.13291 25.0003 6.49703 25.0003 5.83398C25.0003 5.17094 24.7369 4.53506 24.2681 4.06622C23.7993 3.59738 23.1634 3.33398 22.5003 3.33398Z" stroke="#001D3D" stroke-width="2.34" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M31.6667 20.0004V15.8054C31.6667 11.0904 31.6667 8.7337 30.2017 7.2687C29.1333 6.20203 27.59 5.91203 25 5.8337M18.3333 36.667H15C10.2867 36.667 7.92833 36.667 6.465 35.2004C5 33.7387 5 31.382 5 26.667V15.8037C5 11.0887 5 8.73203 6.465 7.26703C7.53333 6.20036 9.07833 5.91036 11.665 5.83203M26.2283 36.0887L23.3333 36.667L23.9117 33.772C24.0283 33.1854 24.3183 32.6454 24.7433 32.222L31.5183 25.4454C31.6592 25.3043 31.8265 25.1923 32.0107 25.1159C32.1949 25.0396 32.3923 25.0003 32.5917 25.0003C32.791 25.0003 32.9885 25.0396 33.1726 25.1159C33.3568 25.1923 33.5241 25.3043 33.665 25.4454L34.555 26.3354C34.6961 26.4762 34.808 26.6435 34.8844 26.8277C34.9608 27.0119 35.0001 27.2093 35.0001 27.4087C35.0001 27.6081 34.9608 27.8055 34.8844 27.9897C34.808 28.1739 34.6961 28.3412 34.555 28.482L27.78 35.257C27.3576 35.6832 26.8171 35.9729 26.2283 36.0887Z" stroke="#001D3D" stroke-width="2.34" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
          label: AppLocalizations.of(context).safetyReportSafetyIssue,
          onTap: () {
            NavigationService.navigateTo(
              AppRoutes.reportSafetyIssueView,
              arguments: {'tourId': widget.tourId, 'agentId': widget.agentId},
            );
          },
        ),
      ],
    );
  }

  Widget _buildToolCard({
    required String icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: getScreenWidth() / 2 - 32,
            height: 108.h,
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
            ),
            child: Center(child: SvgPicture.string(icon)),
          ),
          SizedBox(height: 8.h),
          Text(
            label,
            style: AppTextStyleSU.regular16(AppColors.primaryText),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCall911Card() {
    return GestureDetector(
      onTap: () => EmergencyDialog.showEmergencyDialog(context),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 25.h),
        decoration: BoxDecoration(
          color: const Color(0x0AE7000B),
          borderRadius: BorderRadius.circular(13.r),
          border: Border.all(color: const Color(0x33E7000B)),
        ),
        child: Row(
          children: [
            SvgPicture.string(
              '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9.12797 35.3516H30.8677C31.6933 35.3516 32.4851 35.6787 33.0688 36.2609C33.6526 36.8431 33.9805 37.6328 33.9805 38.4562V39.9999H6.01562V38.4558C6.01575 37.6325 6.3437 36.843 6.92735 36.2609C7.511 35.6788 8.30256 35.3517 9.12797 35.3516Z" fill="#37474F"/>
<path d="M20 10.5586C22.8842 10.5586 25.6503 11.7014 27.6898 13.7355C29.7293 15.7696 30.875 18.5285 30.875 21.4051V35.3521H9.125V21.4061C9.12488 19.9816 9.40608 18.5711 9.95254 17.255C10.499 15.9389 11.3 14.7431 12.3099 13.7358C13.3197 12.7285 14.5186 11.9295 15.8381 11.3843C17.1576 10.8392 18.5718 10.5586 20 10.5586Z" fill="#E53935"/>
<path d="M20.0005 5.57862C19.8768 5.57862 19.7582 5.52961 19.6708 5.44239C19.5833 5.35516 19.5342 5.23686 19.5342 5.1135V0.465117C19.5342 0.341761 19.5833 0.223456 19.6708 0.13623C19.7582 0.0490033 19.8768 0 20.0005 0C20.1242 0 20.2428 0.0490033 20.3303 0.13623C20.4177 0.223456 20.4669 0.341761 20.4669 0.465117V5.1135C20.4669 5.23686 20.4177 5.35516 20.3303 5.44239C20.2428 5.52961 20.1242 5.57862 20.0005 5.57862Z" fill="#FF9100"/>
<path d="M11.0548 7.96924C10.9728 7.96932 10.8923 7.94787 10.8213 7.90704C10.7504 7.86622 10.6914 7.80746 10.6504 7.73668L8.31876 3.71063C8.25789 3.60386 8.24184 3.47741 8.27411 3.35888C8.30637 3.24035 8.38433 3.13936 8.49098 3.07794C8.59762 3.01653 8.72429 2.99968 8.84335 3.03108C8.9624 3.06247 9.06417 3.13956 9.12645 3.24551L11.4581 7.27157C11.4991 7.34224 11.5206 7.4224 11.5206 7.50401C11.5206 7.58561 11.4991 7.66579 11.4583 7.73648C11.4174 7.80717 11.3586 7.86589 11.2878 7.90675C11.2169 7.94761 11.1366 7.96916 11.0548 7.96924Z" fill="#FF9100"/>
<path d="M4.50518 14.4996C4.42332 14.4995 4.3429 14.4781 4.27201 14.4372L0.235848 12.1116C0.182385 12.0813 0.135462 12.0408 0.0977807 11.9923C0.0600998 11.9438 0.0324051 11.8884 0.0162914 11.8292C0.000177655 11.77 -0.00403705 11.7082 0.00389005 11.6474C0.0118172 11.5865 0.0317295 11.5279 0.0624805 11.4747C0.0932315 11.4216 0.134214 11.3751 0.183068 11.3378C0.231923 11.3006 0.287684 11.2733 0.347142 11.2576C0.4066 11.242 0.468579 11.2382 0.529513 11.2465C0.590447 11.2548 0.649131 11.275 0.702186 11.3061L4.73834 13.6316C4.82724 13.6828 4.89672 13.7619 4.936 13.8565C4.97528 13.951 4.98217 14.0559 4.9556 14.1548C4.92903 14.2537 4.87049 14.3411 4.78905 14.4034C4.70761 14.4658 4.60783 14.4995 4.50518 14.4996Z" fill="#FF9100"/>
<path d="M35.4966 14.4996C35.3939 14.4995 35.2942 14.4658 35.2127 14.4034C35.1313 14.3411 35.0727 14.2537 35.0462 14.1548C35.0196 14.0559 35.0265 13.951 35.0658 13.8565C35.105 13.7619 35.1745 13.6828 35.2634 13.6316L39.2996 11.3061C39.3526 11.275 39.4113 11.2548 39.4723 11.2465C39.5332 11.2382 39.5952 11.242 39.6546 11.2576C39.7141 11.2733 39.7698 11.3006 39.8187 11.3378C39.8676 11.3751 39.9085 11.4216 39.9393 11.4747C39.97 11.5279 39.9899 11.5865 39.9979 11.6474C40.0058 11.7082 40.0016 11.77 39.9855 11.8292C39.9694 11.8884 39.9417 11.9438 39.904 11.9923C39.8663 12.0408 39.8194 12.0813 39.7659 12.1116L35.7298 14.4372C35.6589 14.4782 35.5785 14.4997 35.4966 14.4996Z" fill="#FF9100"/>
<path d="M28.9454 7.96924C28.8635 7.96916 28.7832 7.94761 28.7124 7.90675C28.6415 7.86589 28.5827 7.80717 28.5419 7.73648C28.501 7.66579 28.4795 7.58561 28.4795 7.50401C28.4795 7.4224 28.5011 7.34224 28.542 7.27157L30.8737 3.24551C30.9359 3.13956 31.0377 3.06247 31.1568 3.03108C31.2758 2.99968 31.4025 3.01653 31.5091 3.07794C31.6158 3.13936 31.6937 3.24035 31.726 3.35888C31.7583 3.47741 31.7422 3.60386 31.6814 3.71063L29.3497 7.73668C29.3087 7.80746 29.2498 7.86622 29.1788 7.90704C29.1078 7.94787 29.0273 7.96932 28.9454 7.96924Z" fill="#FF9100"/>
<path d="M20.4617 35.3529V24.3962C20.7402 24.8446 21.129 25.2147 21.5912 25.4712C22.0534 25.7277 22.5736 25.8621 23.1026 25.8618H23.7261V19.6641H23.1026C22.3256 19.6641 21.5768 19.9544 21.0039 20.4778C20.4309 21.0011 20.0752 21.7196 20.007 22.4915C20.0072 22.4954 20.0072 22.4993 20.007 22.5031L20.0042 22.5413C20.0042 22.5622 20.0014 22.5827 20.0005 22.6036C19.9996 22.6245 20.0005 22.6413 20.0005 22.6599C20.0005 22.6785 20.0005 22.6831 20.0005 22.6948V22.7631C20.0005 22.7403 20.0005 22.7166 20.0005 22.6948C20.0005 22.6831 20.0005 22.6715 20.0005 22.6599C20.0005 22.6483 20.0005 22.6222 20.0005 22.6036C20.0005 22.585 19.9982 22.5622 19.9968 22.5413L19.994 22.5031C19.9937 22.4993 19.9937 22.4954 19.994 22.4915C19.9258 21.7196 19.5701 21.0011 18.9971 20.4778C18.4241 19.9544 17.6754 19.6641 16.8984 19.6641H16.2646V25.8618H16.8863C17.4155 25.8624 17.9361 25.7281 18.3987 25.4716C18.8612 25.2151 19.2503 24.8449 19.529 24.3962V35.3529H20.4617Z" fill="#FFD740"/>
</svg>
''',
            ),
            SizedBox(width: 20.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).safetyCall911,
                    style: AppTextStyleSU.bold16(AppColors.errorColor),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    AppLocalizations.of(
                      context,
                    ).safetyEmergencyServicesOutsideApp,
                    style: AppTextStyleSU.regular14(AppColors.subTextColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleRow({
    required String icon,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Container(
          width: 40.w,
          height: 40.h,
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Color(0xFFEDF2FA),
            shape: BoxShape.circle,
          ),
          child: SvgPicture.string(icon),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            label,
            style: AppTextStyleSU.regular18(AppColors.primaryText),
          ),
        ),
        _buildCustomToggle(value: value, onChanged: onChanged),
      ],
    );
  }

  Widget _buildCustomToggle({
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 52.w,
        height: 30.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15.r),
          color: value ? Color(0xFFD6E5FB) : AppColors.disableButtonColor,
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: EdgeInsets.all(3.w),
            width: 24.w,
            height: 24.h,
            decoration: BoxDecoration(
              color: value ? AppColors.newPrimaryColor : Colors.white,
              shape: BoxShape.circle,
            ),
            child:
                value
                    ? Icon(
                      Icons.check,
                      size: 14,
                      color: AppColors.textWhiteColor,
                    )
                    : null,
          ),
        ),
      ),
    );
  }
}
