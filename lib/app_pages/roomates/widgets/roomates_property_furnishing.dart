import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_cubit.dart';
import 'package:revun/app_pages/roomates/cubit/roommate_profile_state.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class RoomatesPropertyFurnishing extends StatelessWidget {
  const RoomatesPropertyFurnishing({super.key});

  @override
  Widget build(BuildContext context) {
    final furnishingOptions = [
      'Fully Furnished',
      'Semi-Furnished',
      'Unfurnished',
      'Flexible',
    ];

    return BlocBuilder<RoommateProfileCubit, RoommateProfileState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context).roommatePropertyFurnishing,
              style: AppTextStyleSU.semiBold18(AppColors.primaryText),
            ),
            16.verticalSpace,
            GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: furnishingOptions.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10.h,
                crossAxisSpacing: 18.w,
                childAspectRatio: 3.4,
              ),
              itemBuilder: (context, index) {
                final option = furnishingOptions[index];
                final isSelected = state.furnishedType == option;

                return GestureDetector(
                  onTap: () {
                    context.read<RoommateProfileCubit>().updateFurnishedType(
                      option,
                    );
                  },
                  child: Container(
                    height: 48.h,
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(48.r),
                      border: Border.all(
                        color:
                            isSelected
                                ? AppColors.primaryColor
                                : Colors.grey[300]!,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            option,
                            textAlign: TextAlign.center,
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                            ).copyWith(height: 18 / 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
