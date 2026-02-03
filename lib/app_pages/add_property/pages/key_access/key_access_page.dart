import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/add_property/add_property_cubit.dart';
import 'package:rypm_app/app_pages/add_property/add_property_state.dart';
import 'package:rypm_app/app_pages/add_property/pages/property_status/property_status_page.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class KeyAccessPage extends StatefulWidget {
  const KeyAccessPage({super.key});

  @override
  State<KeyAccessPage> createState() => _KeyAccessPageState();
}

class _KeyAccessPageState extends State<KeyAccessPage> {
  @override
  void initState() {
    context.read<AddPropertyCubit>().initKeyAccess();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Keys Access"),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: BlocBuilder<AddPropertyCubit, AddPropertyState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                8.verticalSpace,
                Text(
                  "Please tell us the key\nlocation",
                  style: AppTextStyleSU.semiBold24(
                    AppColors.primaryColor,
                    textHeight: 32 / 24,
                  ),
                ),
                16.verticalSpace,
                Text(
                  "Select the location of the key provided to the tenant",
                  style: AppTextStyleSU.regular14(AppColors.lightText),
                ),
                8.verticalSpace,
                RadioTile(
                  isSelected:
                      state.keyAccessState?.ownerAvailableOrNot ==
                      OwnerAvailableOrNot.no,
                  title: "Lockbox & Front desk",
                  subTitle: "",
                  onTap: () {
                    context.read<AddPropertyCubit>().keyAccessChanged(
                      OwnerAvailableOrNot.no,
                    );
                  },
                ),
                24.verticalSpace,
                RadioTile(
                  isSelected:
                      state.keyAccessState?.ownerAvailableOrNot ==
                      OwnerAvailableOrNot.yes,
                  title: "Owner",
                  subTitle: "",
                  onTap: () {
                    context.read<AddPropertyCubit>().keyAccessChanged(
                      OwnerAvailableOrNot.yes,
                    );
                  },
                ),
                Spacer(),
                Container(
                  padding: EdgeInsets.all(16.w),
                  height: 168.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.backButtonBorderColor),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Don’t have a lockbox yet, Get yours Now!",
                        style: AppTextStyleSU.semiBold16(
                          AppColors.primaryColor,
                        ),
                      ),
                      Spacer(),
                      Row(
                        children: [
                          Image.asset(
                            ImagePath.lockbox,
                            height: 108.h,
                            width: 108.w,
                          ),
                          12.horizontalSpace,
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  "Order a lockbox now and have it shipped right to your home or rental unit!",
                                  style: AppTextStyleSU.regular14(
                                    AppColors.primaryColor,
                                    textHeight: 20 / 14,
                                  ),
                                ),
                                8.verticalSpace,
                                AppCommonButtonContainer(
                                  height: 40.h,
                                  text: "Order Now",
                                  onPressed: () {},
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                32.verticalSpace,
                AppCommonButtonContainer(
                  text: "Save",
                  isDisabled: state.keyAccessState?.ownerAvailableOrNot == null,
                  onPressed: () {
                    context.read<AddPropertyCubit>().onTapSaveKeyAccess();
                  },
                  borderRadius: BorderRadius.circular(16.r),
                ),
                16.verticalSpace,
                PercentageStepIndicator(
                  totalSteps: 6,
                  currentStep: 5,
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
