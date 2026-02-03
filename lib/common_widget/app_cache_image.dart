import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:rypm_app/utils/image_path.dart';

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
      placeholder:
          (context, url) => const Center(child: CircularProgressIndicator()),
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
