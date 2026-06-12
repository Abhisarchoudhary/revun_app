import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/keys_photos_view.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class LockboxDetailView extends StatelessWidget {
  const LockboxDetailView({super.key});

  static const Color _blue = Color(0xFF176FEB);
  static const Color _subtext = Color(0xFF6A7282);
  static const Color _primary = Color(0xFF001D3D);
  static const Color _border = Color(0xFFF3F4F6);
  static const List<String> _code = ['4', '9', '2', '1'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          AppLocalizations.of(context).lockboxDetailTitle,
          style: AppTextStyleSU.semiBold16(_primary),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).lockboxDetailCode,
                    style: AppTextStyleSU.semiBold20(_primary),
                  ),
                  10.verticalSpace,
                  Text(
                    AppLocalizations.of(context).lockboxDetailNumber,
                    style: AppTextStyleSU.regular16(_subtext),
                  ),
                  16.verticalSpace,
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      border: Border.all(color: _border, width: 1.5),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children:
                              _code
                                  .map(
                                    (d) => Container(
                                      width: 64.w,
                                      height: 72.h,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: _blue.withValues(alpha: 0.04),
                                        border: Border.all(
                                          color: _blue,
                                          width: 1.6,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          14.r,
                                        ),
                                      ),
                                      child: Text(
                                        d,
                                        style: TextStyle(
                                          fontFamily: 'Helvetica',
                                          fontWeight: FontWeight.w700,
                                          fontSize: 32.sp,
                                          color: _blue,
                                          letterSpacing: -0.32,
                                          height: 1,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                        ),
                        16.verticalSpace,
                        Text(
                          AppLocalizations.of(context).lockboxDetailCodeNotice,
                          textAlign: TextAlign.center,
                          style: AppTextStyleSU.regular14(
                            _subtext,
                          ).copyWith(height: 19.6 / 14),
                        ),
                      ],
                    ),
                  ),
                  24.verticalSpace,
                  Text(
                    AppLocalizations.of(context).lockboxDetailLocation,
                    style: AppTextStyleSU.semiBold20(_primary),
                  ),
                  16.verticalSpace,
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 2.h),
                        child: Icon(
                          Icons.location_on_outlined,
                          size: 20.w,
                          color: _primary,
                        ),
                      ),
                      8.horizontalSpace,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(
                                context,
                              ).lockboxDetailLocationPlace,
                              style: AppTextStyleSU.regular16(_primary),
                            ),
                            4.verticalSpace,
                            Text(
                              AppLocalizations.of(
                                context,
                              ).lockboxDetailLocationAddress,
                              style: AppTextStyleSU.regular16(_subtext),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  24.verticalSpace,
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const KeysPhotosView(),
                        ),
                      );
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: EdgeInsets.only(right: 4.w, bottom: 12.h),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context).lockboxDetailPhotos,
                              style: AppTextStyleSU.semiBold20(_primary),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            size: 24.w,
                            color: _primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 112.w,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: 4,
                      separatorBuilder: (_, __) => 8.horizontalSpace,
                      itemBuilder: (_, i) {
                        const assets = [
                          ImagePath.propertyTempImage2,
                          ImagePath.propertyTempImage3,
                          ImagePath.propertyTempImage4,
                          ImagePath.propertyTempImage5,
                        ];
                        return Container(
                          width: 112.w,
                          height: 112.w,
                          decoration: BoxDecoration(
                            color: _border,
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(assets[i], fit: BoxFit.cover),
                              if (i == 0)
                                Center(
                                  child: Container(
                                    width: 24.w,
                                    height: 24.w,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.85,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.play_arrow,
                                      size: 16.w,
                                      color: _primary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  SizedBox(
                    width: 120.w,
                    height: 42.h,
                    child: GestureDetector(
                      onTap: () {},
                      behavior: HitTestBehavior.opaque,
                      child: Center(
                        child: Text(
                          AppLocalizations.of(context).lockboxDetailLearnMore,
                          style: AppTextStyleSU.semiBold16(_blue),
                        ),
                      ),
                    ),
                  ),
                  10.horizontalSpace,
                  Expanded(
                    child: GestureDetector(
                      onTap: () {},
                      child: Container(
                        height: 42.h,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _blue,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          AppLocalizations.of(context).lockboxDetailOrderNew,
                          style: AppTextStyleSU.semiBold16(Colors.white),
                        ),
                      ),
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
}
