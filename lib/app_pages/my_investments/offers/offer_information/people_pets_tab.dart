import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class PeoplePetsTab extends StatefulWidget {
  const PeoplePetsTab({super.key});

  @override
  State<PeoplePetsTab> createState() => _PeoplePetsTabState();
}

class _PeoplePetsTabState extends State<PeoplePetsTab> {
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            children: [
              _tenantsWidget(),
              32.verticalSpace,
              _occupantsWidget(),
              40.verticalSpace,
              _petsWidget(),
              140.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }

  Widget _tenantsWidget() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      RichText(
        text: TextSpan(
          text: "${AppLocalizations.of(context).peoplePetsTenantsTitle}  ",
          style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
        ),
      ),
      16.verticalSpace,
      Text(
        AppLocalizations.of(context).peoplePetsTenantsDescription,
        style: AppTextStyleSU.regular16(AppColors.subTextColor),
      ),
      24.verticalSpace,
      Column(
        children: [
          Row(
            children: [
              Stack(
                children: [
                  Container(
                    height: 88.h,
                    width: 88.w,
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
              12.horizontalSpace,
              Text(
                "Tony S",
                style: AppTextStyleSU.regular18(AppColors.primaryColor),
              ),
              const Spacer(),
              SvgPicture.string(
                '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10 17L15 12L10 7" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              ),
            ],
          ),
          26.verticalSpace,
          Row(
            children: [
              Stack(
                children: [
                  Container(
                    height: 88.h,
                    width: 88.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: AssetImage(ImagePath.profileImage2),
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
              12.horizontalSpace,
              Text(
                "Alex M",
                style: AppTextStyleSU.regular18(AppColors.primaryColor),
              ),
              const Spacer(),
              SvgPicture.string(
                '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10 17L15 12L10 7" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              ),
            ],
          ),
        ],
      ),
    ],
  );

  Widget _occupantsWidget() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      RichText(
        text: TextSpan(
          text: "${AppLocalizations.of(context).peoplePetsOccupantsTitle}  ",
          style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
        ),
      ),
      16.verticalSpace,
      Text(
        AppLocalizations.of(context).peoplePetsOccupantsDescription,
        style: AppTextStyleSU.regular16(AppColors.subTextColor),
      ),
      24.verticalSpace,
      Column(
        children: [
          Row(
            children: [
              SvgPicture.string(
                '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect width="48" height="48" rx="24" fill="#F6F7F8"/>
<path d="M31 21C31 20.0807 30.8189 19.1705 30.4672 18.3212C30.1154 17.4719 29.5998 16.7003 28.9497 16.0503C28.2997 15.4002 27.5281 14.8846 26.6788 14.5328C25.8295 14.1811 24.9193 14 24 14C23.0807 14 22.1705 14.1811 21.3212 14.5328C20.4719 14.8846 19.7003 15.4002 19.0503 16.0503C18.4002 16.7003 17.8846 17.4719 17.5328 18.3212C17.1811 19.1705 17 20.0807 17 21C17 22.8565 17.7375 24.637 19.0503 25.9497C20.363 27.2625 22.1435 28 24 28C25.8565 28 27.637 27.2625 28.9497 25.9497C30.2625 24.637 31 22.8565 31 21Z" stroke="#99A1AF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M44 24C44 12.954 35.046 4 24 4C12.954 4 4 12.954 4 24C4 35.046 12.954 44 24 44C35.046 44 44 35.046 44 24Z" stroke="#99A1AF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M36 40C36 36.8174 34.7357 33.7652 32.4853 31.5147C30.2348 29.2643 27.1826 28 24 28C20.8174 28 17.7652 29.2643 15.5147 31.5147C13.2643 33.7652 12 36.8174 12 40" stroke="#99A1AF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              ),
              10.horizontalSpace,
              Text(
                "Tony S",
                style: AppTextStyleSU.regular18(AppColors.primaryColor),
              ),
              const Spacer(),
              SvgPicture.string(
                '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10 17L15 12L10 7" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              ),
            ],
          ),
          16.verticalSpace,
          Row(
            children: [
              SvgPicture.string(
                '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect width="48" height="48" rx="24" fill="#F6F7F8"/>
<path d="M31 21C31 20.0807 30.8189 19.1705 30.4672 18.3212C30.1154 17.4719 29.5998 16.7003 28.9497 16.0503C28.2997 15.4002 27.5281 14.8846 26.6788 14.5328C25.8295 14.1811 24.9193 14 24 14C23.0807 14 22.1705 14.1811 21.3212 14.5328C20.4719 14.8846 19.7003 15.4002 19.0503 16.0503C18.4002 16.7003 17.8846 17.4719 17.5328 18.3212C17.1811 19.1705 17 20.0807 17 21C17 22.8565 17.7375 24.637 19.0503 25.9497C20.363 27.2625 22.1435 28 24 28C25.8565 28 27.637 27.2625 28.9497 25.9497C30.2625 24.637 31 22.8565 31 21Z" stroke="#99A1AF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M44 24C44 12.954 35.046 4 24 4C12.954 4 4 12.954 4 24C4 35.046 12.954 44 24 44C35.046 44 44 35.046 44 24Z" stroke="#99A1AF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M36 40C36 36.8174 34.7357 33.7652 32.4853 31.5147C30.2348 29.2643 27.1826 28 24 28C20.8174 28 17.7652 29.2643 15.5147 31.5147C13.2643 33.7652 12 36.8174 12 40" stroke="#99A1AF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              ),
              10.horizontalSpace,
              Text(
                "Alex M",
                style: AppTextStyleSU.regular18(AppColors.primaryColor),
              ),
              const Spacer(),
              SvgPicture.string(
                '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10 17L15 12L10 7" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              ),
            ],
          ),
        ],
      ),
    ],
  );

  Widget _petsWidget() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      RichText(
        text: TextSpan(
          text: "${AppLocalizations.of(context).peoplePetsPetsTitle}  ",
          style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
        ),
      ),
      16.verticalSpace,
      Text(
        AppLocalizations.of(context).peoplePetsPetsDescription,
        style: AppTextStyleSU.regular16(AppColors.subTextColor),
      ),
      24.verticalSpace,
      Column(
        children: [
          Row(
            children: [
              Image.asset("assets/images/maxy_cat.png", width: 48, height: 48,),
              10.horizontalSpace,
              Text(
                "maxy - cat",
                style: AppTextStyleSU.regular18(AppColors.primaryColor),
              ),
              const Spacer(),
              SvgPicture.string(
                '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10 17L15 12L10 7" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
