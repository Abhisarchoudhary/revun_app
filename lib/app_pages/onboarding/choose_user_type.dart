import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/config/preferences_manager.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';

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
  static final List<_RoleData> _roles = [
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
      title: "I'm Looking for a Home",
      description:
          'Browse listings, book showings, chat, apply, pay rent, and access secure documents.',
    ),
    _RoleData(
      icon:
          '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect width="48" height="48" rx="24" fill="white"/>
<path d="M12.2227 35.4535H36.3347M20.276 12.5469H27.2933C28.2525 12.5472 29.1722 12.9285 29.8503 13.6068C30.5284 14.2852 30.9093 15.2051 30.9093 16.1642V35.4535H16.6587V16.1642C16.6587 15.2048 17.0398 14.2847 17.7181 13.6064C18.3965 12.928 19.3166 12.5469 20.276 12.5469Z" stroke="#0047B3" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M21.18 17.3672H26.388M21.18 22.1899H26.388M30.9093 20.3805H31.8253C32.7847 20.3805 33.7048 20.7616 34.3831 21.44C35.0615 22.1184 35.4426 23.0385 35.4426 23.9979V35.4512M13.476 35.4512V26.4085M13.476 26.4085C13.2385 26.4085 13.0039 26.3624 12.7845 26.2715C12.5651 26.1806 12.3657 26.0474 12.1977 25.8794C12.0298 25.7115 11.8965 25.5121 11.8056 25.2927C11.7148 25.0732 11.668 24.838 11.668 24.6005V22.7925C11.668 22.555 11.7148 22.3198 11.8056 22.1004C11.8965 21.8809 12.0298 21.6816 12.1977 21.5136C12.3657 21.3456 12.5651 21.2124 12.7845 21.1215C13.0039 21.0306 13.2391 20.9839 13.4766 20.9839C13.7142 20.9839 13.9493 21.0306 14.1688 21.1215C14.3882 21.2124 14.5876 21.3456 14.7556 21.5136C14.9235 21.6816 15.0567 21.8809 15.1476 22.1004C15.2385 22.3198 15.2853 22.555 15.2853 22.7925V24.6005C15.2853 24.838 15.2385 25.0732 15.1476 25.2927C15.0567 25.5121 14.9235 25.7115 14.7556 25.8794C14.5876 26.0474 14.3882 26.1806 14.1688 26.2715C13.9493 26.3624 13.7135 26.4085 13.476 26.4085ZM23.592 27.0112H24.0253C24.2628 27.0112 24.4981 27.058 24.7175 27.1489C24.9369 27.2399 25.1363 27.3732 25.3042 27.5412C25.4721 27.7092 25.6053 27.9087 25.6961 28.1282C25.7868 28.3477 25.8335 28.583 25.8333 28.8205V35.4512H21.7826V28.8205C21.7825 28.5829 21.8291 28.3475 21.92 28.1279C22.0109 27.9083 22.1441 27.7088 22.3122 27.5407C22.4802 27.3727 22.6798 27.2394 22.8994 27.1486C23.119 27.0577 23.3543 27.011 23.592 27.0112Z" stroke="#0047B3" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
      title: 'I Own or Manage Property',
      description:
          'Find tenants, manage rentals, track maintenance, and collect payments.',
    ),
    _RoleData(
      icon:
          '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
    <rect width="48" height="48" rx="24" fill="white"/>
    <path d="M22.2613 16.0013L19.1119 30.7826C18.8613 31.9586 18.9986 32.3986 19.8626 33.244L23.3559 36.6586C23.8173 37.1093 24.0466 37.3346 24.3333 37.3346C24.6199 37.3346 24.8493 37.1093 25.3106 36.6586L28.8039 33.244C29.6679 32.3986 29.8053 31.9586 29.5546 30.7826L26.4053 16.0013M20.4093 12.1666C20.3186 11.468 20.2746 11.1186 20.4786 10.8933C20.6839 10.668 21.0466 10.668 21.7719 10.668H26.8959C27.6199 10.668 27.9826 10.668 28.1879 10.8946C28.3919 11.1186 28.3479 11.468 28.2573 12.1666L28.1906 12.6933C27.9999 14.1706 27.9053 14.9093 27.4306 15.388C27.3524 15.4671 27.2688 15.5386 27.1799 15.6026C26.6319 16.0013 25.8653 16.0013 24.3333 16.0013C22.7999 16.0013 22.0346 16.0013 21.4866 15.6026C21.3978 15.5385 21.3144 15.4671 21.2373 15.3893C20.7613 14.9093 20.6666 14.1706 20.4773 12.6933L20.4093 12.1666Z" stroke="#0047B3" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
    <path d="M19.667 28C18.8563 28.924 18.1697 29.3333 17.667 29.3333C17.0203 29.3333 15.8577 27.7067 15.3417 26.5267C15.1003 25.9747 14.979 25.6973 15.003 25.348C15.027 24.9973 15.1857 24.7427 15.503 24.2307C17.2963 21.3373 20.3523 18.6933 22.3337 16" stroke="#0047B3" stroke-width="2" stroke-linejoin="round"/>
    </svg>
    ''',
      title: "I'm a Realtor",
      description:
          'Manage leads while Revun handles paperwork, CRM and communication.',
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
              SvgPicture.string(
                '''<svg width="154" height="56" viewBox="0 0 154 56" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M28.6734 30.8316C25.1267 34.642 12.1606 42.027 16.4002 49.0666C17.9216 51.5913 22.3082 51.3346 25.3416 51.3346H30.6569C38.6252 51.3346 42.6082 51.3346 45.3336 49.069C48.0589 46.801 48.6422 43.0023 49.8112 35.4026L50.5112 30.8316C51.3372 25.472 51.7479 22.7933 50.7352 20.4156C49.7226 18.0403 47.4732 16.414 42.9769 13.1636L39.6192 10.7346C34.0262 6.69097 31.2286 4.66797 28.0016 4.66797C24.7746 4.66797 21.9769 6.69097 16.3839 10.7346L13.0239 13.1636C8.52757 16.414 6.28057 18.0403 5.26557 20.4156C4.2529 22.7933 4.66357 25.472 5.48724 30.8316L6.18957 35.405C7.02024 40.809 7.5569 44.2926 8.77724 46.668M22.0234 36.3126C20.3481 36.3017 18.0412 35.8926 16.2321 34.0835C13.009 30.8604 14.227 26.0615 14.227 26.0615C14.227 26.0615 16.7392 25.4237 19.3494 26.2933C19.2952 25.8844 19.2682 25.4723 19.2685 25.0597C19.2685 19.4504 24.2525 16.3346 24.2525 16.3346C24.2525 16.3346 27.3683 18.2822 28.6734 21.8677C33.018 18.8297 38.2898 20.0462 38.2898 20.0462C38.2898 20.0462 39.5062 25.3195 36.4682 29.6626C40.0538 30.9677 42.0013 34.0835 42.0013 34.0835C42.0013 34.0835 38.8855 39.0675 33.2762 39.0675C32.8637 39.0678 32.4516 39.0408 32.0427 38.9866C32.9107 41.5969 32.2745 44.1091 32.2745 44.1091C32.2745 44.1091 27.4756 45.3271 24.2525 42.1024" stroke="#176FEB" stroke-width="2.8" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M65.8879 46.9922V26.7242H74.1319C75.9079 26.7242 77.4319 26.9282 78.7039 27.3362C79.9759 27.7442 80.9599 28.3922 81.6559 29.2802C82.3519 30.1682 82.6999 31.3562 82.6999 32.8442C82.6999 34.0682 82.5199 35.1122 82.1599 35.9762C81.7999 36.8162 81.2839 37.4642 80.6119 37.9202C79.9399 38.3762 79.1479 38.6042 78.2359 38.6042C78.8119 38.6042 79.2559 38.7242 79.5679 38.9642C79.9039 39.1802 80.1559 39.4802 80.3239 39.8642C80.5159 40.2242 80.6599 40.6082 80.7559 41.0162C80.8519 41.4242 80.9479 41.8202 81.0439 42.2042C81.1399 42.5882 81.2719 42.9122 81.4399 43.1762C81.6319 43.4402 81.9079 43.5962 82.2679 43.6442C82.6279 43.6922 83.1079 43.5962 83.7079 43.3562V46.0922C83.0359 46.6682 82.2919 47.0402 81.4759 47.2082C80.6599 47.4002 79.8799 47.3522 79.1359 47.0642C78.4159 46.8002 77.8159 46.2842 77.3359 45.5162C76.8559 44.7242 76.6159 43.6562 76.6159 42.3122C76.6159 41.8562 76.5919 41.4362 76.5439 41.0522C76.4959 40.6442 76.3759 40.2962 76.1839 40.0082C75.9919 39.6962 75.6919 39.4442 75.2839 39.2522C74.8759 39.0602 74.3239 38.9402 73.6279 38.8922C72.9319 38.8442 72.0319 38.8682 70.9279 38.9642V46.9922H65.8879ZM70.9279 35.4362H73.4479C74.5519 35.4362 75.4519 35.4242 76.1479 35.4002C76.8439 35.3762 77.3599 35.2202 77.6959 34.9322C78.0559 34.6202 78.2359 34.0682 78.2359 33.2762C78.2359 32.3882 78.0199 31.7762 77.5879 31.4402C77.1799 31.0802 76.5679 30.8762 75.7519 30.8282C74.9599 30.7802 73.9759 30.7562 72.7999 30.7562H70.9279V35.4362ZM93.3604 47.3522C91.5604 47.3522 90.1084 46.9922 89.0044 46.2722C87.9004 45.5522 87.0844 44.6282 86.5564 43.5002C86.0524 42.3482 85.7764 41.1482 85.7284 39.9002C85.6804 38.2682 85.9684 36.8642 86.5924 35.6882C87.2164 34.4882 88.0924 33.5762 89.2204 32.9522C90.3724 32.3042 91.6924 31.9802 93.1804 31.9802C94.5964 31.9802 95.8564 32.2802 96.9604 32.8802C98.0884 33.4562 98.9644 34.2842 99.5884 35.3642C100.236 36.4442 100.56 37.7402 100.56 39.2522C100.56 39.2522 100.56 39.3842 100.56 39.6482C100.56 39.8882 100.56 40.0682 100.56 40.1882H90.4804C90.4804 41.2442 90.7324 42.0122 91.2364 42.4922C91.7644 42.9722 92.4364 43.2122 93.2524 43.2122C93.9484 43.2122 94.5004 43.0562 94.9084 42.7442C95.3404 42.4082 95.5924 41.9882 95.6644 41.4842H100.524C100.452 42.5402 100.14 43.5242 99.5884 44.4362C99.0364 45.3242 98.2444 46.0322 97.2124 46.5602C96.1804 47.0882 94.8964 47.3522 93.3604 47.3522ZM90.5524 38.1722H95.5204C95.5204 38.1722 95.5084 38.0642 95.4844 37.8482C95.4844 37.6322 95.4124 37.3802 95.2684 37.0922C95.1244 36.8042 94.8844 36.5522 94.5484 36.3362C94.2124 36.1202 93.7204 36.0122 93.0724 36.0122C92.4244 36.0122 91.9204 36.1202 91.5604 36.3362C91.2004 36.5522 90.9484 36.8042 90.8044 37.0922C90.6844 37.3802 90.6124 37.6322 90.5884 37.8482C90.5644 38.0642 90.5524 38.1722 90.5524 38.1722ZM113.255 32.0882H118.151V32.7722L113.543 46.9922H106.595L101.951 32.8082V32.0882H106.775L110.087 42.8162H110.159L113.255 32.0882ZM125.403 47.3522C124.323 47.3522 123.447 47.1602 122.775 46.7762C122.127 46.3922 121.623 45.9002 121.263 45.3002C120.927 44.6762 120.699 44.0162 120.579 43.3202C120.459 42.6002 120.387 41.9162 120.363 41.2682C120.363 40.5962 120.363 40.0322 120.363 39.5762V32.0882H125.259V39.6122C125.259 40.1162 125.295 40.6322 125.367 41.1602C125.463 41.6642 125.679 42.0962 126.015 42.4562C126.375 42.7922 126.951 42.9602 127.743 42.9602C128.535 42.9602 129.099 42.7922 129.435 42.4562C129.771 42.0962 129.975 41.6642 130.047 41.1602C130.119 40.6322 130.155 40.1162 130.155 39.6122V32.0882H135.339V46.9922H130.983L130.155 44.6162H130.083C130.083 44.6162 130.011 44.7602 129.867 45.0482C129.747 45.3122 129.519 45.6242 129.183 45.9842C128.847 46.3442 128.367 46.6682 127.743 46.9562C127.143 47.2202 126.363 47.3522 125.403 47.3522ZM137.664 46.9922V32.0882H142.02L142.848 34.8242H142.92C142.92 34.8242 142.98 34.6922 143.1 34.4282C143.244 34.1402 143.484 33.8162 143.82 33.4562C144.156 33.0962 144.624 32.7842 145.224 32.5202C145.848 32.2322 146.64 32.0882 147.6 32.0882C148.68 32.0882 149.544 32.2802 150.192 32.6642C150.864 33.0482 151.368 33.5522 151.704 34.1762C152.064 34.7762 152.304 35.4362 152.424 36.1562C152.544 36.8522 152.604 37.5362 152.604 38.2082C152.628 38.8562 152.64 39.4082 152.64 39.8642V46.9922H147.744V39.8282C147.744 39.3002 147.696 38.7842 147.6 38.2802C147.528 37.7762 147.324 37.3562 146.988 37.0202C146.652 36.6602 146.076 36.4802 145.26 36.4802C144.468 36.4802 143.904 36.6602 143.568 37.0202C143.232 37.3562 143.028 37.7762 142.956 38.2802C142.884 38.7842 142.848 39.3002 142.848 39.8282V46.9922H137.664Z" fill="#176FEB"/>
</svg>
''',
              ),
              SizedBox(height: 16.h),
              _buildTitle(),
              SizedBox(height: 20.h),
              Text(
                "We'll personalize your experience based on what you want to do in Revun.",
                style: AppTextStyleSU.regular16(
                  AppColors.primaryColor,
                  textHeight: 1.375,
                ),
              ),
              SizedBox(height: 32.h),
              ListView.separated(
                shrinkWrap: true,
                primary: false,
                itemCount: _roles.length,
                separatorBuilder: (_, __) => SizedBox(height: 16.h),
                itemBuilder: (context, index) {
                  return _RoleCard(
                    data: _roles[index],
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
    return Row(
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
              Icon(Icons.translate, size: 20.w, color: AppColors.primaryColor),
            ],
          ),
        ),
      ],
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
        'Choose your role to get started',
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
            const TextSpan(text: 'By continuing, you agree to our '),
            TextSpan(
              text: 'Terms of Service',
              style: AppTextStyleSU.regular12(AppColors.newPrimaryColor),
              recognizer:
                  TapGestureRecognizer()
                    ..onTap = () {
                      // TODO: Open Terms of Service
                    },
            ),
            const TextSpan(text: ' and\n'),
            TextSpan(
              text: 'Privacy Policy',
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
