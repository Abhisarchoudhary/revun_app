import 'package:blur/blur.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

part '../widgets/property_tile_with_image.dart';

class WhatKindOfPropertyPage extends StatefulWidget {
  const WhatKindOfPropertyPage({super.key});

  @override
  State<WhatKindOfPropertyPage> createState() => _WhatKindOfPropertyPageState();
}

class _WhatKindOfPropertyPageState extends State<WhatKindOfPropertyPage> {
  @override
  void initState() {
    super.initState();
    context.read<AddPropertyCubit>().initWhatKindOfProperty();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).addPropertyTitle),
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
                          AppLocalizations.of(
                            context,
                          ).addPropertyWhatKindOfPropertyTitle,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.primaryColor,
                            textHeight: 32 / 24,
                          ),
                        ),
                      ),
                      24.verticalSpace,
                      Expanded(
                        child: GridView.builder(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 1.0,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                              ),
                          itemCount: PropertyType.values.length,
                          itemBuilder: (context, index) {
                            final isSelected =
                                state.selectedPropertyType ==
                                PropertyType.values[index];
                            return PropertyTileWithImage(
                              isSelected: isSelected,
                              height: double.infinity,
                              onTap: () {
                                context
                                    .read<AddPropertyCubit>()
                                    .selectPropertyType(
                                      selectedPropertyType:
                                          PropertyType.values[index],
                                    );
                              },
                              imagePath: PropertyType.values[index].imagePath,
                              title: PropertyType.values[index].displayName,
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
                            .whatKindOfPropertySaveButtonPressed();
                      },
                      height: 50.h,
                      isDisabled: state.selectedPropertyType == null,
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
