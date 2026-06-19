import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/reels/reels_view.dart';
import 'package:revun/models/reels/reel.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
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
      child: SizedBox(
        width: 281.w,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 200.h,
              margin: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  (thumb != null && thumb.isNotEmpty)
                      ? ClipRRect(
                        borderRadius: BorderRadius.circular(4.r),
                        child: CachedNetworkImage(
                          imageUrl: thumb,
                          fit: BoxFit.cover,
                        ),
                      )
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
                              style: AppTextStyleSU.regular20(
                                AppColors.primaryText,
                              ),
                            ),
                            TextSpan(
                              text: "/month",
                              style: AppTextStyleSU.regular16(
                                AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    const Spacer(),
                  _stat(
                    '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M5.83496 10.8374H18.0039C18.7327 10.8376 19.3516 11.4733 19.3516 12.2856V18.4097C19.3516 18.4722 19.3067 18.4966 19.2842 18.4966C19.2615 18.4964 19.2178 18.472 19.2178 18.4097V17.1353H4.62109V18.4097C4.62109 18.4722 4.57725 18.4965 4.55469 18.4966C4.53212 18.4966 4.4873 18.4722 4.4873 18.4097V12.2856C4.4873 11.4733 5.10629 10.8377 5.83496 10.8374ZM4.62109 16.9624H18.9639V16.7085H19.2178V15.0942H4.62109V16.9624Z" fill="#001D3D" stroke="#001D3D" stroke-width="0.506757"/>
<path d="M6.83398 5.9541H17.0059C17.4327 5.95417 17.8078 6.06454 18.0684 6.22852C18.3326 6.39489 18.4473 6.59287 18.4473 6.76855V9.27344C18.4281 9.28096 18.3992 9.29004 18.3613 9.29004H16.1973C16.1929 9.18359 16.1713 9.07851 16.1309 8.97754H16.1318L15.793 8.12402L15.792 8.12305C15.6664 7.80842 15.3928 7.56725 15.0674 7.40723C14.7387 7.2457 14.3359 7.1553 13.9121 7.15527H9.92676C9.50252 7.15527 9.09922 7.24561 8.77051 7.40723C8.44498 7.56737 8.17099 7.80926 8.0459 8.12402L7.70703 8.97754C7.66679 9.07851 7.646 9.18366 7.6416 9.29004H5.47754C5.43939 9.29002 5.41076 9.28102 5.3916 9.27344V6.76855C5.3916 6.59261 5.50636 6.39489 5.77051 6.22852C6.03118 6.06434 6.40684 5.9541 6.83398 5.9541Z" fill="#001D3D" stroke="#001D3D" stroke-width="0.506757"/>
</svg>
''',
                    beds,
                  ),
                  16.horizontalSpace,
                  _stat(
                    '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.27734 8.86328C7.38659 8.86328 7.47556 8.95228 7.47559 9.06152C7.47559 9.17079 7.38661 9.25977 7.27734 9.25977C7.1681 9.25974 7.0791 9.17077 7.0791 9.06152C7.07912 8.9523 7.16812 8.8633 7.27734 8.86328Z" fill="#001D3D" stroke="#001D3D" stroke-width="0.506757"/>
<path d="M7.29492 4.35107C7.90137 4.35107 8.39544 4.84523 8.39551 5.45166C8.39551 6.05815 7.90141 6.55225 7.29492 6.55225C6.68849 6.55218 6.19434 6.05811 6.19434 5.45166C6.19441 4.84527 6.68853 4.35114 7.29492 4.35107Z" fill="#001D3D" stroke="#001D3D" stroke-width="0.506757"/>
<path d="M10.4316 7.05518C11.2871 7.05518 11.9833 7.75154 11.9834 8.60693C11.9834 9.46241 11.2871 10.1587 10.4316 10.1587C9.57625 10.1586 8.87988 9.46235 8.87988 8.60693C8.87998 7.7516 9.5763 7.05527 10.4316 7.05518Z" fill="#001D3D" stroke="#001D3D" stroke-width="0.506757"/>
<path d="M11.0693 11.6001V15.4077C11.0693 15.5172 10.9806 15.606 10.8711 15.606H8.16406C8.05462 15.6059 7.96582 15.5172 7.96582 15.4077V11.6001H11.0693Z" fill="#001D3D" stroke="#001D3D" stroke-width="0.506757"/>
<path d="M15.8984 4.35107C16.7538 4.3511 17.4501 5.04745 17.4502 5.90283V11.6011H18.6055C18.9639 11.6011 19.2549 11.892 19.2549 12.2505C19.2547 12.6087 18.9638 12.8989 18.6055 12.8989H12.4814V11.6011H17.0547V10.1616H16.3496C16.2403 10.1616 16.1516 10.0736 16.1514 9.96436C16.1514 9.85489 16.2401 9.76612 16.3496 9.76611H17.0547V5.90283C17.0546 5.26551 16.5358 4.74758 15.8984 4.74756C15.2611 4.74756 14.7423 5.26549 14.7422 5.90283V6.354C14.7422 6.46341 14.6543 6.55216 14.5449 6.55225C14.4355 6.55225 14.3467 6.46347 14.3467 6.354V5.90283C14.3468 5.04744 15.043 4.35107 15.8984 4.35107Z" fill="#001D3D" stroke="#001D3D" stroke-width="0.506757"/>
<path d="M5 11.6001H6.55176V12.8989H5C4.64158 12.8989 4.35059 12.6079 4.35059 12.2495C4.35063 11.8911 4.64159 11.6001 5 11.6001Z" fill="#001D3D" stroke="#001D3D" stroke-width="0.506757"/>
<path d="M6.5498 14.3081V15.4087C6.5498 16.295 7.27002 17.0159 8.15625 17.0161H10.8643C11.7504 17.0159 12.4707 16.2949 12.4707 15.4087V14.3081H18.2041L17.8701 15.979C17.7203 16.7273 17.2802 17.3827 16.6904 17.8003L16.4453 17.9741L16.6582 18.186L17.3232 18.8511H18.1436C18.2529 18.8511 18.3407 18.939 18.3408 19.0483C18.3408 19.1578 18.253 19.2465 18.1436 19.2466H17.2412C17.1889 19.2466 17.1387 19.2259 17.1016 19.189V19.188L16.1699 18.2573L16.0596 18.147L15.9121 18.1948C15.6253 18.2882 15.3276 18.3442 15.0215 18.3442H8.57129C8.26515 18.3442 7.96745 18.2882 7.68066 18.1948L7.5332 18.147L7.42285 18.2573L6.49121 19.188V19.189C6.45411 19.2259 6.4039 19.2466 6.35156 19.2466H5.44922C5.33977 19.2466 5.25098 19.1578 5.25098 19.0483C5.25113 18.939 5.33987 18.8511 5.44922 18.8511H6.26953L7.14648 17.9741L6.90137 17.8003C6.31177 17.3827 5.87245 16.7272 5.72266 15.979L5.38867 14.3081H6.5498Z" fill="#001D3D" stroke="#001D3D" stroke-width="0.506757"/>
</svg>
''',
                    baths,
                  ),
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
        SvgPicture.string(icon),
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
