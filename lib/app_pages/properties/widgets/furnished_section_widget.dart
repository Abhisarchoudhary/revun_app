import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/properties/cubit/rental_preferences_cubit.dart';
import 'package:rypm_app/app_pages/properties/cubit/rental_preferences_state.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class FurnishedSectionWidget extends StatelessWidget {
  const FurnishedSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RentalPreferencesCubit, RentalPreferencesState>(
      builder: (context, state) {
        return Row(
          children: [
            Text(
              "Furnished",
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
                            ? AppColors.newPrimaryColor
                            : AppColors.lightText,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Stack(
                    children: [
                      AnimatedPositioned(
                        duration: Duration(milliseconds: 200),
                        left: state.data?.furnished == true ? 17.w : -5.w,
                        top: 3.h,
                        child: Container(
                          width: 40.w,
                          height: 24.h,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: state.data?.furnished == true ? Center(
                            child: Icon(
                              Icons.check,
                              color:
                              state.data?.furnished == true
                                      ? AppColors.newPrimaryColor
                                      : Colors.grey[600],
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
