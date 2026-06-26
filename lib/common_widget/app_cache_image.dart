import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/image_path.dart';

class AppCacheImage extends StatelessWidget {
  final String url;
  final double? height;
  final double? width;
  final BoxFit? fit;
  final bool setHeightWidth;
  final bool isStoreInCache;

  const AppCacheImage({
    super.key,
    required this.url,
    this.height,
    this.width,
    this.fit,
    this.setHeightWidth = true,
    this.isStoreInCache = false,
  });

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      height: height,
      width: width,
      // Show a loader (with download progress) in the image area until the
      // image is ready — matches the loader used for the other profile images.
      progressIndicatorBuilder: (context, url, downloadProgress) => Center(
        child: SizedBox(
          height: 24.h,
          width: 24.w,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.newPrimaryColor,
            value: downloadProgress.progress,
          ),
        ),
      ),
      errorWidget:
          (context, url, error) => Image.asset(
            ImagePath.propertyTempImage,
            height: height,
            width: width,
            fit: BoxFit.cover,
          ) /*Container(
        width: width,
        height: height,
        alignment: Alignment.center,
        padding: EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(100),
        ),
        child: Icon(Icons.error),
      )*/,
    );
  }
}
