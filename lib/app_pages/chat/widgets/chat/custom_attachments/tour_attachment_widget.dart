import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/reels/reels_view.dart';
import 'package:revun/models/reels/reel.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

/// Chat bubble for a shared reel/tour (Figma 1325-18555): video thumbnail with
/// a play overlay + a price / bed / bath footer. Tapping opens the reel.
class TourAttachmentWidget extends StatelessWidget {
  final Attachment attachment;

  const TourAttachmentWidget({super.key, required this.attachment});

  @override
  Widget build(BuildContext context) {
    final data = attachment.extraData;
    final thumb = data['thumbnail_url'] as String?;
    final price = data['price'] as num?;
    final currency = (data['currency'] as String?) ?? '';
    final beds = data['bedrooms']?.toString() ?? '0';
    final baths = _trimNumber(data['bathrooms'] as num?);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openReel(context),
      child: Container(
        width: 280.w,
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.lightGrayBorderColor),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 11,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  (thumb != null && thumb.isNotEmpty)
                      ? CachedNetworkImage(imageUrl: thumb, fit: BoxFit.cover)
                      : Container(color: AppColors.lightGrayBorderColor),
                  Center(
                    child: Container(
                      width: 44.w,
                      height: 44.w,
                      decoration: BoxDecoration(
                        color: AppColors.textWhiteColor.withValues(alpha: 0.85),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.play_arrow_rounded,
                        color: AppColors.primaryColor,
                        size: 28.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              child: Row(
                children: [
                  if (price != null)
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: _formatPrice(price, currency),
                              style: AppTextStyleSU.semiBold18(
                                AppColors.primaryText,
                              ),
                            ),
                            TextSpan(
                              text: "/month",
                              style: AppTextStyleSU.regular14(
                                AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    const Spacer(),
                  _stat(ImagePath.bedProp, beds),
                  12.horizontalSpace,
                  _stat(ImagePath.bathTub, baths),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          icon,
          width: 20.w,
          height: 20.w,
          colorFilter: ColorFilter.mode(
            AppColors.primaryText,
            BlendMode.srcIn,
          ),
        ),
        4.horizontalSpace,
        Text(value, style: AppTextStyleSU.regular16(AppColors.primaryText)),
      ],
    );
  }

  void _openReel(BuildContext context) {
    final data = attachment.extraData;
    final reelId = data['reel_id'] as String?;
    final reel = Reel(
      id: reelId,
      url: data['url'] as String?,
      thumbnailUrl: data['thumbnail_url'] as String?,
      property: ReelProperty(
        id: data['property_id'] as String?,
        address: data['address'] as String?,
        bedrooms: data['bedrooms']?.toString(),
        bathrooms: data['bathrooms'] as num?,
        price: data['price'] as num?,
        currency: data['currency'] as String?,
      ),
    );
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ReelsView(initialReels: [reel])),
    );
  }

  String _formatPrice(num price, String currency) {
    final value = price == price.toInt() ? price.toInt().toString() : '$price';
    return currency.isNotEmpty ? "\$$value" : "\$$value";
  }

  String _trimNumber(num? value) {
    if (value == null) return '0';
    if (value == value.toInt()) return value.toInt().toString();
    return value.toString();
  }
}
