import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/properties/cubit/rental_preferences_cubit.dart';
import 'package:revun/app_pages/properties/cubit/rental_preferences_state.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class FurnishedSectionWidget extends StatelessWidget {
  const FurnishedSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RentalPreferencesCubit, RentalPreferencesState>(
      builder: (context, state) {
        return Row(
          children: [
            Text(
              AppLocalizations.of(context).furnishedLabel,
              style: AppTextStyleSU.regular18(AppColors.primaryText),
            ),
            Spacer(),
            Center(
              child: GestureDetector(
                onTap:
                    () => context
                        .read<RentalPreferencesCubit>()
                        .updateFurnishedStatus(!state.data!.furnished!),
                child: Container(
                  width: 50.w,
                  height: 30.h,
                  decoration: BoxDecoration(
                    color:
                        state.data?.furnished == true
                            ? Color(0xFFD6E5FB)
                            : AppColors.disableButtonColor,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Stack(
                    children: [
                      AnimatedPositioned(
                        duration: Duration(milliseconds: 200),
                        left: state.data?.furnished == true ? 14.w : -5.w,
                        top: 3.h,
                        child: Container(
                          width: 40.w,
                          height: 24.h,
                          decoration: BoxDecoration(
                            color: state.data?.furnished == true ? AppColors.blueSegment : Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: state.data?.furnished == true ? Center(
                            child: Icon(
                              Icons.check,
                              color: AppColors.textWhiteColor,
                              size: 16,
                            ),
                          ) : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
