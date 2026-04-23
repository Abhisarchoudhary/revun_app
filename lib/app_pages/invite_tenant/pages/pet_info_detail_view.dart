import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class PetInfoDetailView extends StatelessWidget {
  final String name;
  final String type;
  final String breed;
  final String weight;
  final String gender;
  final String neutered;
  final String? imagePath;

  const PetInfoDetailView({
    super.key,
    required this.name,
    required this.type,
    this.breed = "",
    this.weight = "",
    this.gender = "",
    this.neutered = "",
    this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    final infoRows = <Map<String, String>>[
      {"label": "Name", "value": name},
      {"label": "Type", "value": type},
      if (breed.isNotEmpty) {"label": "Breed", "value": breed},
      if (weight.isNotEmpty) {"label": "Weight", "value": weight},
      if (gender.isNotEmpty) {"label": "Gender", "value": gender},
      if (neutered.isNotEmpty) {"label": "Neutered", "value": neutered},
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
              "Pets Info",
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
            if (imagePath != null) ...[
              32.verticalSpace,
              ClipRRect(
                borderRadius: BorderRadius.circular(14.r),
                child: Image.asset(
                  imagePath!,
                  width: double.infinity,
                  height: 280.h,
                  fit: BoxFit.cover,
                ),
              ),
            ],
            32.verticalSpace,
          ],
        ),
      ),
    );
  }
}
