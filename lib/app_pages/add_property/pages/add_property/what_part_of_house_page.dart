import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';
import 'package:revun/app_pages/add_property/pages/add_property/what_kind_of_property_page.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class WhatPartOfHousePage extends StatefulWidget {
  const WhatPartOfHousePage({super.key});

  @override
  State<WhatPartOfHousePage> createState() => _WhatPartOfHousePageState();
}

class _WhatPartOfHousePageState extends State<WhatPartOfHousePage> {
  @override
  void initState() {
    super.initState();
    context.read<AddPropertyCubit>().initWhatPartOfHouse();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyTitle,
      ),
      body: BlocBuilder<AddPropertyCubit, AddPropertyState>(
        builder: (context, state) {
          return Column(
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      8.verticalSpace,
                      Padding(
                        padding: EdgeInsets.only(right: 30),
                        child: Text(
                          AppLocalizations.of(context).addPropertyWhatPartOfHouse,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.primaryColor,
                            textHeight: 32 / 24,
                          ),
                        ),
                      ),
                      24.verticalSpace,
                      Expanded(
                        child: ListView.separated(
                          separatorBuilder:
                              (context, index) => 16.verticalSpace,
                          itemCount: PartOfHouse.values.length,
                          itemBuilder: (context, index) {
                            final isSelected =
                                state.selectedPartOfHouse ==
                                PartOfHouse.values[index];
                            return PropertyTileWithImage(
                              isSelected: isSelected,
                              height: 164.h,
                              onTap: () {
                                context
                                    .read<AddPropertyCubit>()
                                    .selectPartOfHouse(
                                      selectedPartOfHouse:
                                          PartOfHouse.values[index],
                                    );
                              },
                              imagePath: PartOfHouse.values[index].imagePath,
                              title: PartOfHouse.values[index].displayName,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppCommonButtonContainer(
                      text: AppLocalizations.of(context).save,
                      onPressed: () {
                        context
                            .read<AddPropertyCubit>()
                            .whatPartOfHouseSaveButtonPressed();
                      },
                      height: 50.h,
                      isDisabled: state.selectedPartOfHouse == null,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    16.verticalSpace,
                    PercentageStepIndicator(
                      currentStep: 1,
                      totalSteps: 6,
                      percentageCompleted: 7,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
