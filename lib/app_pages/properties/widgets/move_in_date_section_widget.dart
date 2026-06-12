import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart' as intl;
import 'package:revun/app_pages/properties/cubit/rental_preferences_cubit.dart';
import 'package:revun/app_pages/properties/cubit/rental_preferences_state.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';

class MoveInDateSectionWidget extends StatefulWidget {
  const MoveInDateSectionWidget({super.key});

  @override
  State<MoveInDateSectionWidget> createState() =>
      _MoveInDateSectionWidgetState();
}

class _MoveInDateSectionWidgetState extends State<MoveInDateSectionWidget> {
  final TextEditingController moveInDateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Seed move-in date from the value saved in preferences (Schedule Tour)
    // when the filter cubit doesn't already have one.
    final cubit = context.read<RentalPreferencesCubit>();
    if (cubit.state.data?.moveInDate == null) {
      final String? savedMoveIn = PreferencesManager.getString(
        PreferencesKeys.preferredMoveInDate,
      );
      final DateTime? savedMoveInDate =
          savedMoveIn != null ? DateTime.tryParse(savedMoveIn) : null;
      if (savedMoveInDate != null) {
        cubit.updateMoveInDate(savedMoveInDate);
      }
    }
  }

  @override
  void dispose() {
    moveInDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RentalPreferencesCubit, RentalPreferencesState>(
      builder: (context, state) {
        // Update controller text when state changes
        if (state.data?.moveInDate != null) {
          moveInDateController.text = intl.DateFormat(
            'dd/MM/yyyy',
          ).format(DateTime.parse(state.data!.moveInDate!));
        }

        return Row(
          children: [
            Text(
              AppLocalizations.of(context).propertyFilterMoveInDate,
              style: AppTextStyleSU.regular18(AppColors.primaryText),
            ),
            Spacer(),
            Container(
              height: 50.h,
              width: 180.w,
              child: TextField(
                readOnly: true,
                controller: moveInDateController,
                // hintStyle: AppTextStyleSU.regular14(AppColors.lightText),
                style: AppTextStyleSU.regular16(AppColors.primaryText),
                onTap: () async {
                  final picked = await showCustomDatePicker(
                    context: context,
                    // initialDate: state.data?.moveInDate != null
                    //     ? DateTime.parse(state.data!.moveInDate!)
                    //     : DateTime.now(),
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked !=
                      null /*&& picked != DateTime.parse(state.data?.moveInDate?)*/ ) {
                    context.read<RentalPreferencesCubit>().updateMoveInDate(
                      picked,
                    );
                    moveInDateController.text = intl.DateFormat(
                      'dd/MM/yyyy',
                    ).format(picked);
                  }
                },
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(
                      color: AppColors.backButtonBorderColor,
                      width: 1.5,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(
                      color: AppColors.backButtonBorderColor,
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(
                      color: AppColors.backButtonBorderColor,
                      width: 1.5,
                    ),
                  ),
                  suffixIcon: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16,vertical: 13), // Increased right padding
                    child: SvgPicture.asset(
                      // ImagePath.calenderIcon,
                      "assets/svg_icons/rented_calender.svg",
                      fit: BoxFit.contain,
                      height: 24,
                      width: 24,
                    ),
                  ),
                  hintText: AppLocalizations.of(context).propertyFilterDateHint,
                  hintStyle: AppTextStyleSU.regular16(AppColors.lightText),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
