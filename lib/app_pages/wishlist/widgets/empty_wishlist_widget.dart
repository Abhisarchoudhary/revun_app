import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class EmptyWishlistWidget extends StatelessWidget {
  final String wishlistName;
  final String wishListId;

  /// Empty-state heading. Defaults to the "No Saved Properties" copy; pass a
  /// reel variant for the Reels tab.
  final String? title;

  const EmptyWishlistWidget({
    super.key,
    required this.wishlistName,
    required this.wishListId,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          55.verticalSpace,
          Image.asset(
            "assets/images/add_property/no_saved_properties.png",
            width: 350,
            height: 350,
            fit: BoxFit.fitHeight,
          ),
          Padding(
            padding: const EdgeInsets.only(top: 12.0),
            child: Text(
              title ?? AppLocalizations.of(context).wishlistNoSavedProperties,
              style: AppTextStyleSU.semiBold20(AppColors.activeBorderColor),
            ),
          ),
        ],
      ),
    );
  }
}
