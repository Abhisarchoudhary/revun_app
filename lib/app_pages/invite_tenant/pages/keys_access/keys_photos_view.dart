import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class KeysPhotosView extends StatelessWidget {
  const KeysPhotosView({super.key});

  static const Color _primary = Color(0xFF001D3D);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          AppLocalizations.of(context).keysPhotosTitle,
          style: AppTextStyleSU.semiBold16(_primary),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heroVideo(),
            32.verticalSpace,
            Text(
              AppLocalizations.of(context).keysPhotosLockbox,
              style: AppTextStyleSU.semiBold20(_primary),
            ),
            16.verticalSpace,
            _largeImage(ImagePath.propertyTempImage3),
            8.verticalSpace,
            Row(
              children: [
                Expanded(child: _square(ImagePath.propertyTempImage4)),
                8.horizontalSpace,
                Expanded(child: _square(ImagePath.propertyTempImage5)),
              ],
            ),
            32.verticalSpace,
            Text(
              AppLocalizations.of(context).keysPhotosKeys,
              style: AppTextStyleSU.semiBold20(_primary),
            ),
            16.verticalSpace,
            _largeImage(ImagePath.propertyTempImage2),
            8.verticalSpace,
            Row(
              children: [
                Expanded(child: _square(ImagePath.propertyTempImage3)),
                8.horizontalSpace,
                Expanded(child: _square(ImagePath.propertyTempImage4)),
              ],
            ),
            8.verticalSpace,
            _largeImage(ImagePath.propertyTempImage5),
          ],
        ),
      ),
    );
  }

  Widget _heroVideo() {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF6F7F8),
          borderRadius: BorderRadius.circular(8.r),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(ImagePath.propertyTempImage2, fit: BoxFit.cover),
            Center(
              child: Container(
                width: 50.w,
                height: 50.w,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.play_arrow,
                  size: 28.w,
                  color: _primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _largeImage(String asset) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8.r),
      child: Image.asset(
        asset,
        height: 280.h,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _square(String asset) {
    return AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: Image.asset(asset, fit: BoxFit.cover),
      ),
    );
  }
}
