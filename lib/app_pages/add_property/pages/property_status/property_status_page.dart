import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/app_pages/add_property/pages/occupant_info/occupant_info_page.dart';

class PropertyStatusPage extends StatefulWidget {
  const PropertyStatusPage({super.key});

  @override
  State<PropertyStatusPage> createState() => _PropertyStatusPageState();
}

class _PropertyStatusPageState extends State<PropertyStatusPage> {
  @override
  void initState() {
    context.read<AddPropertyCubit>().initPropertyStatus();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyStatusTitle,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: BlocBuilder<AddPropertyCubit, AddPropertyState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                8.verticalSpace,
                RichText(
                  text: TextSpan(
                    style: AppTextStyleSU.semiBold24(
                      AppColors.primaryColor,
                      textHeight: 32 / 24,
                    ),
                    children: [
                      TextSpan(
                        text: AppLocalizations.of(
                          context,
                        ).addPropertyStatusQuestionPrefix,
                      ),
                      TextSpan(
                        text: AppLocalizations.of(
                          context,
                        ).addPropertyStatusQuestionHighlight,
                        style: AppTextStyleSU.semiBold24(
                          const Color(0xFF2972F5),
                          textHeight: 32 / 24,
                        ),
                      ),
                      TextSpan(
                        text: AppLocalizations.of(
                          context,
                        ).addPropertyStatusQuestionSuffix,
                      ),
                    ],
                  ),
                ),
                16.verticalSpace,
                Text(
                  AppLocalizations.of(context).addPropertyStatusSubtitle,
                  style: AppTextStyleSU.regular16(
                    const Color(0xFF99A1AF),
                    textHeight: 16 / 16,
                  ),
                ),
                16.verticalSpace,
                RadioTile(
                  isSelected:
                      state.propertyStatusData?.selectedPropertyStatus ==
                      PropertyStatus.occupied,
                  title: AppLocalizations.of(context).addPropertyStatusOccupiedTitle,
                  subTitle:
                      AppLocalizations.of(context).addPropertyStatusOccupiedSubtitle,
                  onTap: () {
                    context.read<AddPropertyCubit>().propertyStatusChanged(
                      PropertyStatus.occupied,
                    );
                  },
                ),
                16.verticalSpace,
                RadioTile(
                  isSelected:
                      state.propertyStatusData?.selectedPropertyStatus ==
                      PropertyStatus.vacant,
                  title: AppLocalizations.of(context).addPropertyStatusVacantTitle,
                  subTitle:
                      AppLocalizations.of(context).addPropertyStatusVacantSubtitle,
                  onTap: () {
                    context.read<AddPropertyCubit>().propertyStatusChanged(
                      PropertyStatus.vacant,
                    );
                  },
                ),
                Spacer(),
                AppCommonButtonContainer(
                  text: AppLocalizations.of(context).save,
                  isDisabled:
                      state.propertyStatusData?.selectedPropertyStatus == null,
                  onPressed: () {
                    final status = state.propertyStatusData?.selectedPropertyStatus;
                    if (status == PropertyStatus.occupied) {
                      // Navigate to OccupantInfoPage for occupied properties
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const OccupantInfoPage(),
                        ),
                      );
                    } else {
                      context
                          .read<AddPropertyCubit>()
                          .propertyStatusSaveClicked();
                    }
                  },
                  borderRadius: BorderRadius.circular(16.r),
                ),
                16.verticalSpace,
                PercentageStepIndicator(
                  totalSteps: 6,
                  currentStep: 2,
                  percentageCompleted: 50,
                ),
                24.verticalSpace,
              ],
            );
          },
        ),
      ),
    );
  }
}

class RadioTile extends StatelessWidget {
  final bool isSelected;
  final String title;
  final String subTitle;
  final VoidCallback? onTap;

  const RadioTile({
    super.key,
    required this.isSelected,
    required this.title,
    required this.subTitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        height: 56.h,
        width: double.infinity,
        padding: EdgeInsets.all(16.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color:
                isSelected
                    ? AppColors.primaryColor
                    : AppColors.backButtonBorderColor,
            width: 1.5.w,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              height: 20.h,
              width: 20.w,
              child: Center(
                child: Container(
                  height: 17.5.h,
                  width: 17.5.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.lightText,
                      width: 1.5.w,
                    ),
                  ),
                  child: Center(
                    child: Container(
                      height: 10.h,
                      width: 10.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            isSelected
                                ? AppColors.primaryColor
                                : Colors.transparent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            8.horizontalSpace,
            RichText(
              text: TextSpan(
                text: title,
                style:
                    isSelected
                        ? AppTextStyleSU.semiBold16(AppColors.primaryText)
                        : AppTextStyleSU.regular16(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: subTitle,
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
