import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:revun/common_widget/app_cache_image.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class PetInfoDetailView extends StatelessWidget {
  final String name;
  final String type;
  final String breed;
  final String weight;
  final String gender;
  final String neutered;
  final String? imageUrl;

  const PetInfoDetailView({
    super.key,
    required this.name,
    required this.type,
    this.breed = "",
    this.weight = "",
    this.gender = "",
    this.neutered = "",
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final infoRows = <Map<String, String>>[
      {"label": l10n.petInfoName, "value": name},
      {"label": l10n.petInfoType, "value": type},
      if (breed.isNotEmpty) {"label": l10n.petInfoBreed, "value": breed},
      if (weight.isNotEmpty) {"label": l10n.petInfoWeight, "value": weight},
      if (gender.isNotEmpty) {"label": l10n.petInfoGender, "value": gender},
      if (neutered.isNotEmpty)
        {"label": l10n.petInfoNeutered, "value": neutered},
    ];

    return Scaffold(
      appBar: CommonAppbar(title: "$name - $type"),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            32.verticalSpace,
            Text(
              l10n.petInfoPetsInfo,
              style: AppTextStyleSU.semiBold20(AppColors.primaryText),
            ),
            24.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Column(
                children: List.generate(infoRows.length, (index) {
                  final row = infoRows[index];
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index < infoRows.length - 1 ? 24.h : 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          row["label"]!,
                          style: AppTextStyleSU.regular18(
                            AppColors.subTextColor,
                          ),
                        ),
                        Text(
                          row["value"]!,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryText,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
            32.verticalSpace,
            ClipRRect(
              borderRadius: BorderRadius.circular(14.r),
              child: imageUrl != null && imageUrl!.isNotEmpty
                  ? AppCacheImage(
                      url: imageUrl!,
                      width: double.infinity,
                      height: 280.h,
                    )
                  : Container(
                      width: double.infinity,
                      height: 280.h,
                      color: const Color(0xFFF6F7F8),
                      alignment: Alignment.center,
                      child: SvgPicture.asset(ImagePath.pets, height: 96.h),
                    ),
            ),
            32.verticalSpace,
          ],
        ),
      ),
    );
  }
}
