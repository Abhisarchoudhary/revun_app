part of '../current_residence_view3.dart';

class OwnedMortgageFreeWidget extends StatefulWidget {
  const OwnedMortgageFreeWidget({super.key});

  @override
  State<OwnedMortgageFreeWidget> createState() =>
      _OwnedMortgageFreeWidgetState();
}

class _OwnedMortgageFreeWidgetState extends State<OwnedMortgageFreeWidget> {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Text(
        //   "Living here since",
        //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
        // ),
        12.verticalSpace,
        BlocBuilder<CurrentResidenceCubit, CurrentResidenceState>(
          builder: (context, state) {
            return MyAccountTextField(
              readOnly: true,
              showCalendarIcon: false,
              suffixIcon: Padding(
                padding: EdgeInsets.only(left: 16.w, right: 20.w),
                child: GestureDetector(
                  onTap: () {
                    context.read<CurrentResidenceCubit>().selectLivingSinceDate(
                      context,
                    );
                  },
                  child: SvgPicture.asset(
                    "assets/svg_icons/rented_calender.svg",
                    fit: BoxFit.scaleDown,
                    height: 20.h,
                    width: 20.w,
                  ),
                ),
              ),
              hintText: AppLocalizations.of(context).currentResidenceChooseDate,
              labelText:
                  AppLocalizations.of(context).currentResidenceLivingHereSince,
              labelTextSize: 16.sp,
              initialValue:
                  state.livingSinceDate != null
                      ? DateFormat('dd/MM/yyyy').format(state.livingSinceDate!)
                      : null,
              onTap: () {
                context.read<CurrentResidenceCubit>().selectLivingSinceDate(
                  context,
                );
              },
            );
          },
        ),
      ],
    );
  }
}
