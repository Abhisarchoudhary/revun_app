import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_cubit.dart';
import 'package:revun/app_pages/wishlist/widgets/select_from_liked_bottomsheet.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class EmptyWishlistWidget extends StatelessWidget {
  final String wishlistName;
  final String wishListId;
  const EmptyWishlistWidget({
    super.key,
    required this.wishlistName,
    required this.wishListId,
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
              AppLocalizations.of(context).wishlistNoSavedProperties,
              style: AppTextStyleSU.semiBold20(AppColors.activeBorderColor),
            ),
          ),
        ],
      ),
    );
  }
}
